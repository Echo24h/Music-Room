package ingest

import (
	"context"
	"encoding/json"
	"fmt"

	db "example.com/music-app/db/sqlc"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
)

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
		DeezerAlbumID:   143488,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/2b528b9d750cfafe052f50b86a074f76/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-5.dzcdn.net/stream/c-5fec8a215ef54c8fe228c287680bbabf-6.mp3",
		DeezerLink:      "https://www.deezer.com/track/1434890",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            920000,
	},
	{
		DeezerSongID:    65509591,
		Title:           "Get Lucky (feat. Pharrell Williams and Nile Rodgers)",
		DurationSeconds: 369,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Random Access Memories",
		DeezerAlbumID:   6575789,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/cd3b5b19d45ccaf55bc98126b91c4961/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-3.dzcdn.net/stream/c-31a87b5a83a48e71c99859f976a47a16-6.mp3",
		DeezerLink:      "https://www.deezer.com/track/65509591",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            990000,
	},
	{
		DeezerSongID:    3135553,
		Title:           "Digital Love",
		DurationSeconds: 298,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Discovery",
		DeezerAlbumID:   302127,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/2e018122cb56986277102d2041a592c8/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-2.dzcdn.net/stream/c-2d08a54133499e900a3d46a81b3ce84e-6.mp3",
		DeezerLink:      "https://www.deezer.com/track/3135553",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            910000,
	},
	{
		DeezerSongID:    1109735,
		Title:           "Something About Us",
		DurationSeconds: 231,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Discovery",
		DeezerAlbumID:   302127,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/2e018122cb56986277102d2041a592c8/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-d.dzcdn.net/stream/c-d9c9049dfb1c5c165d5ef769c026ca2b-6.mp3",
		DeezerLink:      "https://www.deezer.com/track/1109735",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            940000,
	},
	{
		DeezerSongID:    65509594,
		Title:           "Instant Crush (feat. Julian Casablancas)",
		DurationSeconds: 337,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Random Access Memories",
		DeezerAlbumID:   6575789,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/cd3b5b19d45ccaf55bc98126b91c4961/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-c.dzcdn.net/stream/c-c82701b227c26a6dbefaa281e0952ce5-6.mp3",
		DeezerLink:      "https://www.deezer.com/track/65509594",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            960000,
	},
	{
		DeezerSongID:    1434888,
		Title:           "Da Funk",
		DurationSeconds: 328,
		ArtistName:      "Daft Punk",
		DeezerArtistID:  27,
		AlbumTitle:      "Homework",
		DeezerAlbumID:   143488,
		CoverURL:        "https://e-cdns-images.dzcdn.net/images/cover/2b528b9d750cfafe052f50b86a074f76/500x500-000000-80-0-0.jpg",
		PreviewURL:      "https://cdns-preview-1.dzcdn.net/stream/c-12bfa406dbf6f4fa62529ab8a8c4309d-6.mp3",
		DeezerLink:      "https://www.deezer.com/track/1434888",
		ExplicitLyrics:  false,
		Readable:        true,
		Rank:            900000,
	},
}

var CuratedPlaylists = []IngestSeedPlaylist{
	{
		PublicID:    "e2b9c7d4-8930-4e5b-b9f1-a1d2e3f4a5b6",
		Name:        "Daft Punk Classics",
		Description: "Essential electro tracks from the legendary French duo Daft Punk.",
		Visibility:  db.ResourceVisibilityPublic,
		EditLicense: db.EditLicenseEveryone,
		SongIDs:     []int64{3135556, 1109731, 1434890, 65509591, 3135553, 1109735, 65509594, 1434888},
	},
	{
		PublicID:    "f3c0d8e5-9041-5f6c-c0a2-b2e3f4a5b6c7",
		Name:        "Discovery Highlights",
		Description: "Best selections from the landmark 2001 album Discovery.",
		Visibility:  db.ResourceVisibilityPublic,
		EditLicense: db.EditLicenseInvitedOnly,
		SongIDs:     []int64{1109731, 3135553, 3135556, 1109735},
	},
}

// runCatalogueStage ingests curated songs and playlists into PostgreSQL.
func runCatalogueStage(ctx context.Context, tx pgx.Tx, systemUserID int64) error {
	queries := db.New(tx)
	songDBMap := make(map[int64]db.Song, len(CuratedSongs))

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

	for _, pl := range CuratedPlaylists {
		var plID int64
		var plPublicID pgtype.UUID
		checkRow := tx.QueryRow(ctx, "SELECT id, public_id FROM playlists WHERE public_id = $1::uuid", pl.PublicID)
		if err := checkRow.Scan(&plID, &plPublicID); err != nil {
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

			_, _ = tx.Exec(ctx, `
				INSERT INTO playlist_members (playlist_id, user_id, role)
				VALUES ($1, $2, 'owner')
				ON CONFLICT DO NOTHING
			`, plID, systemUserID)
		}

		for idx, deezerSongID := range pl.SongIDs {
			song, ok := songDBMap[deezerSongID]
			if !ok {
				continue
			}
			fractionalKey := generateSeedFractionalKey(idx, "catalogue")
			_, _ = tx.Exec(ctx, `
				INSERT INTO playlist_songs (playlist_id, song_id, added_by_id, fractional_key, client_id, lamport_clock, is_deleted)
				VALUES ($1, $2, $3, $4, $5, 1, false)
				ON CONFLICT DO NOTHING
			`, plID, song.ID, systemUserID, fractionalKey, "catalogue")
		}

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

	// Backfill any existing playlist songs that have empty or null fractional keys.
	_, _ = tx.Exec(ctx, `
		WITH ranked AS (
			SELECT id,
			       'a' || SUBSTRING('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz' FROM (((ROW_NUMBER() OVER (PARTITION BY playlist_id ORDER BY id) - 1) % 62) + 1)::int FOR 1) || ':catalogue' as gen_key
			FROM playlist_songs
			WHERE fractional_key = '' OR fractional_key IS NULL
		)
		UPDATE playlist_songs ps
		SET fractional_key = ranked.gen_key,
		    client_id = 'catalogue',
		    lamport_clock = GREATEST(ps.lamport_clock, 1)
		FROM ranked
		WHERE ps.id = ranked.id
	`)

	return nil
}

const base62Digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"

func generateSeedFractionalKey(idx int, clientID string) string {
	if idx < 62 {
		return fmt.Sprintf("a%c:%s", base62Digits[idx], clientID)
	}
	d1 := base62Digits[(idx/62)%62]
	d2 := base62Digits[idx%62]
	return fmt.Sprintf("b%c%c:%s", d1, d2, clientID)
}
