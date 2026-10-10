package toolbox

import (
	"context"
	"fmt"
	"strconv"

	db "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/infra/music_provider"
	"github.com/jackc/pgx/v5/pgtype"
)

// MusicManager handles track resolution and caching from external music providers (Deezer).
type MusicManager struct {
	deezer *music_provider.DeezerClient
}

// NewMusicManager constructs a new MusicManager.
func NewMusicManager(deezer *music_provider.DeezerClient) *MusicManager {
	return &MusicManager{deezer: deezer}
}

// ResolveAndCacheSong verifies if a track is cached in PostgreSQL; if not, fetches it from
// Deezer and caches it via UpsertSongFromDeezer before returning the database record.
func (m *MusicManager) ResolveAndCacheSong(ctx context.Context, q *db.Queries, trackID string) (db.Song, error) {
	parsedDeezerID, err := strconv.ParseInt(trackID, 10, 64)
	if err != nil {
		return db.Song{}, fmt.Errorf("invalid track ID format (must be numeric Deezer ID): %w", err)
	}

	// 1. Check local cache first
	if existing, err := q.GetSongByDeezerID(ctx, parsedDeezerID); err == nil {
		return existing, nil
	}

	// 2. Fetch from Deezer if not cached
	if m.deezer == nil {
		return db.Song{}, fmt.Errorf("music provider client unavailable to resolve track %s", trackID)
	}

	dto, err := m.deezer.GetTrack(ctx, trackID)
	if err != nil {
		return db.Song{}, fmt.Errorf("failed to fetch track from music provider: %w", err)
	}

	// 3. Upsert into database cache
	songRow, err := q.UpsertSongFromDeezer(ctx, db.UpsertSongFromDeezerParams{
		DeezerSongID:    dto.GetDeezerSongId(),
		Title:           dto.GetTitle(),
		DurationSeconds: int32(dto.GetDurationSeconds()),
		ArtistName:      dto.GetArtistName(),
		DeezerArtistID:  pgtype.Int8{Int64: dto.GetDeezerArtistId(), Valid: dto.GetDeezerArtistId() > 0},
		AlbumTitle:      dto.GetAlbumTitle(),
		DeezerAlbumID:   pgtype.Int8{Int64: dto.GetDeezerAlbumId(), Valid: dto.GetDeezerAlbumId() > 0},
		CoverUrl:        pgtype.Text{String: dto.GetCoverUrl(), Valid: dto.GetCoverUrl() != ""},
		PreviewUrl:      pgtype.Text{String: dto.GetPreviewUrl(), Valid: dto.GetPreviewUrl() != ""},
		Readable:        true,
	})
	if err != nil {
		return db.Song{}, fmt.Errorf("failed to cache song in database: %w", err)
	}

	return songRow, nil
}

// Deezer returns the underlying raw DeezerClient.
func (m *MusicManager) Deezer() *music_provider.DeezerClient {
	return m.deezer
}
