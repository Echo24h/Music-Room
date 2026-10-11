package commands

import (
	"context"
	"strconv"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// resolvePlaylistInternalID resolves a public UUID string into the database's internal int64 primary key.
func resolvePlaylistInternalID(ctx context.Context, q *db.Queries, publicID string) (int64, error) {
	var u pgtype.UUID
	if err := u.Scan(publicID); err != nil {
		return 0, status.Errorf(codes.InvalidArgument, "invalid playlist public UUID %q: %v", publicID, err)
	}

	id, err := q.GetPlaylistIDByPublicID(ctx, u)
	if err != nil {
		return 0, status.Errorf(codes.NotFound, "playlist %q not found", publicID)
	}

	return id, nil
}

// BuildPlaylistDTO maps a database Playlist model to a Protobuf PlaylistDTO.
func BuildPlaylistDTO(ctx context.Context, q *db.Queries, p db.Playlist) *pb.PlaylistDTO {
	coverKey := ""
	if p.CoverImageID.Valid && q != nil {
		if img, err := q.GetImageByID(ctx, p.CoverImageID.Int64); err == nil {
			coverKey = img.StorageKey
		}
	}

	return &pb.PlaylistDTO{
		Id:                   p.ID,
		PublicId:             p.PublicID.String(),
		OwnerId:              p.OwnerID,
		Name:                 p.Name,
		Visibility:           string(p.Visibility),
		EditLicense:          string(p.EditLicense),
		SongCount:            p.SongCount,
		TotalDurationSeconds: p.TotalDurationSeconds,
		Revision:             p.Revision,
		CoverStorageKey:      coverKey,
	}
}

// BuildPlaylistSongsDTO maps database playlist songs rows to Protobuf PlaylistSongDTOs.
func BuildPlaylistSongsDTO(songs []db.GetPlaylistSongsByPlaylistIDRow) []*pb.PlaylistSongDTO {
	dtos := make([]*pb.PlaylistSongDTO, len(songs))
	for i, song := range songs {
		trackID := strconv.FormatInt(song.ID, 10)
		if song.Song.DeezerSongID > 0 {
			trackID = strconv.FormatInt(song.Song.DeezerSongID, 10)
		}
		dtos[i] = &pb.PlaylistSongDTO{
			Id:            song.ID,
			PlaylistId:    song.PlaylistID,
			AddedById:     song.AddedByID.Int64,
			SongId:        song.SongID,
			Position:      int32(song.Position),
			CreatedAt:     song.CreatedAt.Time.Unix(),
			FractionalKey: song.FractionalKey,
			ClientId:      song.ClientID,
			LamportClock:  uint64(song.LamportClock),
			IsDeleted:     song.IsDeleted,
			TrackId:       trackID,
			Title:         song.Song.Title,
			Artist:        song.Song.ArtistName,
			DurationMs:    int64(song.Song.DurationSeconds) * 1000,
			Song: &pb.SongDTO{
				Id:              song.Song.ID,
				DeezerSongId:    song.Song.DeezerSongID,
				Title:           song.Song.Title,
				DurationSeconds: int64(song.Song.DurationSeconds),
				ArtistName:      song.Song.ArtistName,
				DeezerArtistId:  song.Song.DeezerArtistID.Int64,
				AlbumTitle:      song.Song.AlbumTitle,
				DeezerAlbumId:   song.Song.DeezerAlbumID.Int64,
				CoverUrl:        song.Song.CoverUrl.String,
				PreviewUrl:      song.Song.PreviewUrl.String,
			},
		}
	}
	return dtos
}
