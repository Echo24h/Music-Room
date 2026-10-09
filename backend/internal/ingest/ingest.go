package ingest

import (
	"context"
	"encoding/json"
	"fmt"
	"log"

	db "example.com/music-app/db/sqlc"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
)

type IngestionService struct {
	pool *pgxpool.Pool
}

func NewIngestionService(pool *pgxpool.Pool) *IngestionService {
	return &IngestionService{pool: pool}
}

// IngestSeedSong contains complete, authoritative metadata for a curated song.
type IngestSeedSong struct {
	DeezerSongID    int64
	Title           string
	DurationSeconds int32
	ArtistName      string
	DeezerArtistID  int64
	AlbumTitle      string
	DeezerAlbumID   int64
	CoverURL        string
	PreviewURL      string
	DeezerLink      string
	ExplicitLyrics  bool
	Readable        bool
	Rank            int32
}

// IngestSeedPlaylist represents a curated playlist to ingest.
type IngestSeedPlaylist struct {
	PublicID    string
	Name        string
	Description string
	Visibility  db.ResourceVisibility
	EditLicense db.EditLicense
	SongIDs     []int64 // Deezer song IDs to include
}

// Baseline seed data possessing complete, authoritative fields (no blank/fallback defaults).
var CuratedSongs = []IngestSeedSong{
	{
		DeezerSongID:    3135556,
		Title:           "Harder, Better, Faster, Stronger",
		DurationSeconds: 224,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Discovery",
		DeezerAlbumID:   302127,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/2e018122cb56986277102d2041a592c8/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-d.dzcdn.net/stream/c-deda7fac944b57494f0e633d964f434a-6.mp3",
		DeezerLink:      "https://www.deezer.com/track/3135556",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            950000,
	},
	{
		DeezerSongID:    1109731,
		Title:           "One More Time",
		DurationSeconds: 320,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Discovery",
		DeezerAlbumID:   302127,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/2e018122cb56986277102d2041a592c8/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-e.dzcdn.net/stream/c-e544497576a8d795aa7e800a7fa00b39-5.mp3",
		DeezerLink:      "https://www.deezer.com/track/1109731",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            980000,
	},
	{
		DeezerSongID:    1434890,
		Title:           "Around the World",
		DurationSeconds: 429,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Homework",
		DeezerAlbumID:   140552,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/4bf81ee0586e96901842fa35b3ee2e56/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-1.dzcdn.net/stream/c-14571992795ec2a0baefb6c69466c1b3-4.mp3",
		DeezerLink:      "https://www.deezer.com/track/1434890",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            910000,
	},
	{
		DeezerSongID:    65725796,
		Title:           "Get Lucky",
		DurationSeconds: 369,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Random Access Memories",
		DeezerAlbumID:   6572579,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/ceb24c87da696e1b6978eb32c4a4a584/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-5.dzcdn.net/stream/c-5cfb37c02c6114eb91ae9c7161b36e8b-6.mp3",
		DeezerLink:      "https://www.deezer.com/track/65725796",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            995000,
	},
	{
		DeezerSongID:    916424,
		Title:           "Midnight City",
		DurationSeconds: 243,
		ArtistName:      "M83",
		DeezerArtistID:  1281,
		AlbumTitle:      "Hurry Up, We're Dreaming",
		DeezerAlbumID:   126784,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/cf52194b3445dfbbdfa144b647b2ff92/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-6.dzcdn.net/stream/c-68725906efd3a0c4ae299a9a08e9a263-5.mp3",
		DeezerLink:      "https://www.deezer.com/track/916424",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            920000,
	},
}

var CuratedPlaylists = []IngestSeedPlaylist{
	{
		PublicID:    "e1000000-0000-0000-0000-000000000001",
		Name:        "Electronic Essentials",
		Description: "The definitive electronic and synthwave collection for collaborative listening.",
		Visibility:  db.ResourceVisibilityPublic,
		EditLicense: db.EditLicenseEveryone,
		SongIDs:     []int64{3135556, 1109731, 1434890, 65725796, 916424},
	},
	{
		PublicID:    "e1000000-0000-0000-0000-000000000002",
		Name:        "French Touch Classics",
		Description: "Pioneering sounds and timeless grooves curated by Music-Room.",
		Visibility:  db.ResourceVisibilityPublic,
		EditLicense: db.EditLicenseEveryone,
		SongIDs:     []int64{1109731, 3135556, 1434890},
	},
}

// Run executes the ingestion pipeline. It is idempotent and safe to run on boot or version launch.
func (s *IngestionService) Run(ctx context.Context) error {
	log.Println("[Ingest] Starting authoritative database ingestion...")

	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return fmt.Errorf("failed to start ingestion transaction: %w", err)
	}
	defer tx.Rollback(ctx)

	queries := db.New(tx)

	// 1. Ensure system curator user exists
	const systemEmail = "system@musicroom.internal"
	var systemUserID int64

	var existingUser db.User
	row := tx.QueryRow(ctx, "SELECT id, public_id FROM users WHERE email = $1", systemEmail)
	if err := row.Scan(&existingUser.ID, &existingUser.PublicID); err != nil {
		// Create system user with fully qualified non-empty fields
		var newID int64
		err = tx.QueryRow(ctx, `
			INSERT INTO users (email, display_name, password_hash, email_verified, role)
			VALUES ($1, $2, $3, true, 'admin')
			RETURNING id
		`, systemEmail, "Music-Room Curator", "$argon2id$v=19$m=65536,t=3,p=4$systemcurator").Scan(&newID)
		if err != nil {
			return fmt.Errorf("failed to create system curator user: %w", err)
		}
		systemUserID = newID
	} else {
		systemUserID = existingUser.ID
	}

	// 2. Ingest curated songs with complete truth
	songDBMap := make(map[int64]db.Song) // deezerID -> db.Song
	for _, songData := range CuratedSongs {
		songRow, err := queries.UpsertSongFromDeezer(ctx, db.UpsertSongFromDeezerParams{
			DeezerSongID:    songData.DeezerSongID,
			Title:           songData.Title,
			DurationSeconds: songData.DurationSeconds,
			ArtistName:      songData.ArtistName,
			DeezerArtistID:  pgtype.Int8{Int64: songData.DeezerArtistID, Valid: true},
			AlbumTitle:      songData.AlbumTitle,
			DeezerAlbumID:   pgtype.Int8{Int64: songData.DeezerAlbumID, Valid: true},
			CoverUrl:        pgtype.Text{String: songData.CoverURL, Valid: true},
			PreviewUrl:      pgtype.Text{String: songData.PreviewURL, Valid: true},
			DeezerLink:      pgtype.Text{String: songData.DeezerLink, Valid: true},
			ExplicitLyrics:  songData.ExplicitLyrics,
			Readable:        songData.Readable,
			Rank:            songData.Rank,
		})
		if err != nil {
			return fmt.Errorf("failed to ingest song %s: %w", songData.Title, err)
		}
		songDBMap[songData.DeezerSongID] = songRow

		// Emit initial creation event for song aggregate with global sequence
		payload, _ := json.Marshal(map[string]any{
			"id":               songRow.ID,
			"deezer_song_id":   songRow.DeezerSongID,
			"title":            songRow.Title,
			"artist_name":      songRow.ArtistName,
			"duration_seconds": songRow.DurationSeconds,
		})
		_, _ = queries.AppendGlobalEventLog(ctx, db.AppendGlobalEventLogParams{
			AggregateType: "Song",
			AggregateID:   fmt.Sprintf("%d", songRow.DeezerSongID),
			EventType:     "song.ingested",
			Payload:       payload,
			ClientID:      pgtype.Text{String: "system_ingest", Valid: true},
		})
	}

	// 3. Ingest curated playlists with complete truth
	for _, pl := range CuratedPlaylists {
		var plID int64
		var plPublicID pgtype.UUID
		checkRow := tx.QueryRow(ctx, "SELECT id, public_id FROM playlists WHERE public_id = $1::uuid", pl.PublicID)
		if err := checkRow.Scan(&plID, &plPublicID); err != nil {
			// Insert new playlist
			var insertedID int64
			err = tx.QueryRow(ctx, `
				INSERT INTO playlists (public_id, owner_id, name, description, visibility, edit_license)
				VALUES ($1::uuid, $2, $3, $4, $5, $6)
				RETURNING id
			`, pl.PublicID, systemUserID, pl.Name, pl.Description, pl.Visibility, pl.EditLicense).Scan(&insertedID)
			if err != nil {
				return fmt.Errorf("failed to insert playlist %s: %w", pl.Name, err)
			}
			plID = insertedID

			// Also add system owner as member
			_, _ = tx.Exec(ctx, `
				INSERT INTO playlist_members (playlist_id, user_id, role)
				VALUES ($1, $2, 'owner')
				ON CONFLICT DO NOTHING
			`, plID, systemUserID)
		}

		// Ingest playlist songs
		for idx, deezerSongID := range pl.SongIDs {
			song, ok := songDBMap[deezerSongID]
			if !ok {
				continue
			}
			position := float64((idx + 1) * 1000)
			_, _ = tx.Exec(ctx, `
				INSERT INTO playlist_songs (playlist_id, song_id, position, added_by_id)
				VALUES ($1, $2, $3, $4)
				ON CONFLICT DO NOTHING
			`, plID, song.ID, position, systemUserID)
		}

		// Update playlist aggregate statistics
		_, _ = tx.Exec(ctx, `
			UPDATE playlists p
			SET song_count = (SELECT COUNT(*) FROM playlist_songs ps WHERE ps.playlist_id = p.id),
			    total_duration_seconds = (
					SELECT COALESCE(SUM(s.duration_seconds), 0)
					FROM playlist_songs ps
					JOIN songs s ON s.id = ps.song_id
					WHERE ps.playlist_id = p.id
			    ),
			    updated_at = NOW()
			WHERE p.id = $1
		`, plID)

		// Record authoritative creation / update event into event_log with global sequence ID
		payload, _ := json.Marshal(map[string]any{
			"id":          pl.PublicID,
			"name":        pl.Name,
			"description": pl.Description,
			"visibility":  string(pl.Visibility),
			"song_count":  len(pl.SongIDs),
		})
		_, _ = queries.AppendGlobalEventLog(ctx, db.AppendGlobalEventLogParams{
			AggregateType: "Playlist",
			AggregateID:   pl.PublicID,
			EventType:     "playlist.ingested",
			Payload:       payload,
			ClientID:      pgtype.Text{String: "system_ingest", Valid: true},
		})
	}

	if err := tx.Commit(ctx); err != nil {
		return fmt.Errorf("failed to commit ingestion: %w", err)
	}

	log.Printf("[Ingest] Ingestion complete: %d curated songs, %d curated playlists.", len(CuratedSongs), len(CuratedPlaylists))
	return nil
}
