package services

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strconv"
	"strings"

	pb "example.com/music-app/gen/go/app/v1"
)

// DeezerClient is a thin wrapper around Deezer's public API.
// It holds the base URL and HTTP client used for every request.
type DeezerClient struct {
	baseURL string
	client  *http.Client
}

// -----------------------------------------------------------------------------
// Internal structs used only to unmarshal the raw JSON responses
// returned by the Deezer API. They are NOT exposed outside this package;
// they get converted into the protobuf DTOs (pb.SongDTO, pb.PlaylistDTO)
// via the "map..." functions below.

type deezerArtist struct {
	Name string `json:"name"`
}

type deezerAlbum struct {
	CoverMedium string `json:"cover_medium"`
	CoverBig    string `json:"cover_big"`
}

type deezerTrack struct {
	ID       int64        `json:"id"`
	Title    string       `json:"title"`
	Duration int          `json:"duration"` // duration in seconds, as returned by the API
	Artist   deezerArtist `json:"artist"`
	Album    deezerAlbum  `json:"album"`
}

type deezerPlaylist struct {
	ID            int64            `json:"id"`
	Title         string           `json:"title"`
	PictureMedium string           `json:"picture_medium"`
	PictureBig    string           `json:"picture_big"`
	NbTracks      int32            `json:"nb_tracks"`
	Tracks        deezerTracksPage `json:"tracks"` // only populated when fetching a single specific playlist
}

// deezerTracksPage mirrors the "tracks" sub-object returned when fetching
// the detail of a playlist (a paginated list of tracks).
type deezerTracksPage struct {
	Data  []deezerTrack `json:"data"`
	Total int           `json:"total"`
}

// deezerPlaylistListResponse mirrors the generic shape of endpoints that
// return a LIST of playlists (e.g. /user/{id}/playlists or /chart/0/playlists).
type deezerPlaylistListResponse struct {
	Data []deezerPlaylist `json:"data"`
}

// deezerAPIErrorResponse mirrors the error format returned by Deezer when a
// request fails at the business level (e.g. unknown user, quota exceeded...).
// Deezer often returns an HTTP 200 status even on failure, which is why
// this field is checked manually inside doGet.
type deezerAPIErrorResponse struct {
	Error struct {
		Type    string `json:"type"`
		Code    int    `json:"code"`
		Message string `json:"message"`
	} `json:"error"`
}

type deezerSearchResponse struct {
	Data []deezerTrack `json:"data"`
}

// NewDeezerClient creates a ready-to-use client pointing at Deezer's
// official public API.
func NewDeezerClient() *DeezerClient {
	baseURL := "https://api.deezer.com"
	return &DeezerClient{
		baseURL: baseURL,
		client:  &http.Client{},
	}
}

// GetTrack fetches the details of a track by its Deezer ID and converts it
// into a pb.SongDTO.
func (c *DeezerClient) GetTrack(ctx context.Context, trackID string) (*pb.SongDTO, error) {
	if strings.TrimSpace(trackID) == "" {
		return nil, fmt.Errorf("track ID cannot be empty")
	}

	var track deezerTrack
	// url.PathEscape guards against special characters in the ID.
	if err := c.doGet(ctx, fmt.Sprintf("/track/%s", url.PathEscape(trackID)), &track); err != nil {
		return nil, err
	}

	return c.mapTrack(&track), nil
}

func (c *DeezerClient) GetUserPlaylists(ctx context.Context, userID string) ([]*pb.PlaylistDTO, error) {
	if strings.TrimSpace(userID) != "" {
		if _, err := strconv.ParseInt(userID, 10, 64); err == nil {
			var resp deezerPlaylistListResponse
			if err := c.doGet(ctx, fmt.Sprintf("/user/%s/playlists", url.PathEscape(userID)), &resp); err == nil {
				return c.mapPlaylists(resp.Data, true), nil
			}
		}
	}

	// Fallback: return popular playlists if user ID is invalid or if the Deezer
	// endpoint returns an error.
	var chartResp deezerPlaylistListResponse
	if err := c.doGet(ctx, "/chart/0/playlists", &chartResp); err != nil {
		return nil, err
	}

	return c.mapPlaylists(chartResp.Data, false), nil
}

func (c *DeezerClient) GetPlaylistTracks(ctx context.Context, playlistID string) ([]*pb.SongDTO, error) {
	if strings.TrimSpace(playlistID) == "" {
		return []*pb.SongDTO{}, nil
	}

	var playlist deezerPlaylist
	if err := c.doGet(ctx, fmt.Sprintf("/playlist/%s", url.PathEscape(playlistID)), &playlist); err != nil {
		return nil, err
	}

	return c.mapTracks(playlist.Tracks.Data), nil
}

func (c *DeezerClient) SearchTracks(ctx context.Context, query string) ([]*pb.SongDTO, error) {
	if strings.TrimSpace(query) == "" {
		return []*pb.SongDTO{}, nil
	}

	var resp deezerSearchResponse
	if err := c.doGet(ctx, fmt.Sprintf("/search?q=%s", url.QueryEscape(query)), &resp); err != nil {
		return nil, err
	}

	return c.mapTracks(resp.Data), nil
}

// doGet is the generic method used by all calls above to:
//  1. build the full URL (baseURL + endpoint)
//  2. execute a GET request using the given context (cancellation/timeout)
//  3. read the response body
//  4. detect API-level errors (even on an HTTP 200, Deezer can return an
//     "error" object in the JSON body)
//  5. unmarshal the JSON into "target" (passed by pointer)
func (c *DeezerClient) doGet(ctx context.Context, endpoint string, target any) error {
	endpoint = strings.TrimSpace(endpoint)
	if !strings.HasPrefix(endpoint, "/") {
		endpoint = "/" + endpoint
	}

	u, err := url.JoinPath(c.baseURL, endpoint)
	if err != nil {
		return fmt.Errorf("invalid deezer URL: %w", err)
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, u, nil)
	if err != nil {
		return fmt.Errorf("failed to build deezer request: %w", err)
	}
	req.Header.Set("Accept", "application/json")

	resp, err := c.client.Do(req)
	if err != nil {
		return fmt.Errorf("deezer request failed: %w", err)
	}
	defer resp.Body.Close()

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return fmt.Errorf("failed to read deezer response: %w", err)
	}

	// Deezer can return a non-200 HTTP status on "classic" errors...
	if resp.StatusCode != http.StatusOK {
		var apiErr deezerAPIErrorResponse
		// ...but it can also return a 200 status with an "error" object in
		// the JSON body. So we try to parse it here too, to get a more
		// precise error message than just the HTTP status code.
		if json.Unmarshal(body, &apiErr) == nil && apiErr.Error.Code != 0 {
			return fmt.Errorf("deezer api error: %s", apiErr.Error.Message)
		}
		return fmt.Errorf("deezer api returned status %d", resp.StatusCode)
	}

	if err := json.Unmarshal(body, target); err != nil {
		return fmt.Errorf("failed to decode deezer json: %w", err)
	}

	return nil
}

// mapTrack converts a track from Deezer's internal format into the
// protobuf DTO pb.SongDTO used by the rest of the application.
func (c *DeezerClient) mapTrack(track *deezerTrack) *pb.SongDTO {
	return &pb.SongDTO{
		Id:          strconv.FormatInt(track.ID, 10),
		Title:       track.Title,
		Artist:      track.Artist.Name,
		Duration:    formatDuration(track.Duration), // seconds -> "MM:SS"
		AlbumArtUrl: firstNonEmpty(track.Album.CoverMedium, track.Album.CoverBig),
		IsLiked:     false, // Deezer doesn't provide this info here; default value
	}
}

// mapTracks applies mapTrack to an entire list of tracks.
func (c *DeezerClient) mapTracks(tracks []deezerTrack) []*pb.SongDTO {
	result := make([]*pb.SongDTO, 0, len(tracks))
	for _, track := range tracks {
		result = append(result, c.mapTrack(&track))
	}
	return result
}

func (c *DeezerClient) mapPlaylists(playlists []deezerPlaylist, owned bool) []*pb.PlaylistDTO {
	result := make([]*pb.PlaylistDTO, 0, len(playlists))
	for _, playlist := range playlists {
		result = append(result, &pb.PlaylistDTO{
			Id:                 strconv.FormatInt(playlist.ID, 10),
			Title:              playlist.Title,
			ImageUrl:           firstNonEmpty(playlist.PictureMedium, playlist.PictureBig),
			TrackCount:         playlist.NbTracks,
			IsMyPlaylist:       owned,
			ParticipantAvatars: []string{},
		})
	}
	return result
}

// formatDuration converts a duration in seconds (Deezer's format) into a
// "MM:SS" string (e.g. 185 -> "03:05").
func formatDuration(seconds int) string {
	minutes := seconds / 60
	remaining := seconds % 60
	return fmt.Sprintf("%02d:%02d", minutes, remaining)
}

// firstNonEmpty returns the first non-empty (after trimming) string among
// the given arguments. Useful for picking between several image sizes
// (e.g. prefer cover_medium, fall back to cover_big).
// Returns "" if all values are empty.
func firstNonEmpty(values ...string) string {
	for _, value := range values {
		if strings.TrimSpace(value) != "" {
			return value
		}
	}
	return ""
}
