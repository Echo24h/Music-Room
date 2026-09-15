package playlist

import (
	"context"
	"encoding/hex"
	"encoding/json"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/media"
	"example.com/music-app/internal/music_provider"
	songservice "example.com/music-app/internal/songs"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// coverSize : un seul thumbnail carré, même choix que l'avatar
// (internal/user/service.go) -- rien dans le sujet ne demande plusieurs tailles.
const coverSize = 512

type Service struct {
	pb.UnimplementedPlaylistServiceServer
	pool   *pgxpool.Pool
	deezer *music_provider.DeezerClient
	images *media.Client
	covers *media.Store
}

func NewService(pool *pgxpool.Pool, deezer *music_provider.DeezerClient, images *media.Client, covers *media.Store) *Service {
	return &Service{pool: pool, deezer: deezer, images: images, covers: covers}
}

// beginTx démarre une transaction et retourne un Queries qui y est lié.
// L'appelant doit faire `defer tx.Rollback(ctx)` puis appeler commitTx en cas de succès.
func (s *Service) beginTx(ctx context.Context) (pgx.Tx, *db.Queries, error) {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, nil, status.Error(codes.Internal, "could not start transaction")
	}
	return tx, db.New(tx), nil
}

func commitTx(ctx context.Context, tx pgx.Tx, failureMsg string) error {
	if err := tx.Commit(ctx); err != nil {
		return status.Error(codes.Internal, failureMsg)
	}
	return nil
}

func (s *Service) CreatePlaylist(ctx context.Context, req *pb.CreatePlaylistRequest) (*pb.CreatePlaylistResponse, error) {
	if req.GetOwnerId() <= 0 || req.GetName() == "" {
		return nil, status.Error(codes.InvalidArgument, "owner_id and name are required")
	}
	visibility, err := validVisibility(req.GetVisibility())
	if err != nil {
		return nil, err
	}
	editLicense, err := validEditLicense(req.GetEditLicense())
	if err != nil {
		return nil, err
	}

	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	ownerExists, err := queries.UserExists(ctx, req.GetOwnerId())
	if err != nil {
		return nil, databaseError(err)
	}
	if !ownerExists {
		return nil, status.Error(codes.NotFound, "owner not found")
	}

	created, err := queries.CreatePlaylist(ctx, db.CreatePlaylistParams{
		OwnerID: req.GetOwnerId(), Name: req.GetName(),
		Visibility: db.ResourceVisibility(visibility), EditLicense: db.EditLicense(editLicense),
	})
	if err != nil {
		return nil, databaseError(err)
	}
	if err := queries.AddPlaylistOwner(ctx, db.AddPlaylistOwnerParams{
		PlaylistID: created.ID, UserID: req.GetOwnerId(),
	}); err != nil {
		return nil, databaseError(err)
	}
	if err := commitTx(ctx, tx, "could not save playlist"); err != nil {
		return nil, err
	}
	return &pb.CreatePlaylistResponse{Playlist: playlistDTO(ctx, db.New(s.pool), created)}, nil
}

func (s *Service) SetPlaylistVisibility(ctx context.Context, req *pb.SetPlaylistVisibilityRequest) (*pb.SetPlaylistVisibilityResponse, error) {
	if req.GetPlaylistId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id is required")
	}
	visibility, err := validVisibility(req.GetVisibility())
	if err != nil {
		return nil, err
	}
	queries := db.New(s.pool)
	updated, err := queries.SetPlaylistVisibility(ctx, db.SetPlaylistVisibilityParams{
		ID: req.GetPlaylistId(), Visibility: db.ResourceVisibility(visibility),
	})
	if err != nil {
		return nil, databaseError(err)
	}
	return &pb.SetPlaylistVisibilityResponse{Playlist: playlistDTO(ctx, queries, updated)}, nil
}

// InviteToPlaylist ajoute invitee_user_id aux membres d'une playlist, pour
// qu'il puisse la trouver si elle est privée et l'éditer si sa licence est
// invited_only (V.2.3). Seul le propriétaire peut inviter ; pas de flux
// d'acceptation séparé, comme pour InviteToEvent.
func (s *Service) InviteToPlaylist(ctx context.Context, req *pb.InviteToPlaylistRequest) (*pb.InviteToPlaylistResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetInviterUserId() <= 0 || req.GetInviteeUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id, inviter_user_id and invitee_user_id are required")
	}
	queries := db.New(s.pool)
	playlist, err := queries.GetPlaylistByID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, databaseError(err)
	}
	if playlist.OwnerID != req.GetInviterUserId() {
		return nil, status.Error(codes.PermissionDenied, "only the owner can invite users to this playlist")
	}
	inviteeExists, err := queries.UserExists(ctx, req.GetInviteeUserId())
	if err != nil {
		return nil, databaseError(err)
	}
	if !inviteeExists {
		return nil, status.Error(codes.NotFound, "invitee not found")
	}
	if err := queries.AddPlaylistMember(ctx, db.AddPlaylistMemberParams{
		PlaylistID: req.GetPlaylistId(), UserID: req.GetInviteeUserId(),
	}); err != nil {
		return nil, databaseError(err)
	}
	return &pb.InviteToPlaylistResponse{}, nil
}

// SetPlaylistCover stocke l'original envoyé, en dérive un thumbnail carré
// via image-service, et remplace la cover existante s'il y en avait une
// (fichiers ET lignes `images` de l'ancienne supprimés) -- même séquence que
// UserService.UploadAvatar (internal/user/service.go), à qui ce commentaire
// renvoie pour le détail du raisonnement (écriture avant commit, suppression
// des anciens fichiers seulement après).
func (s *Service) SetPlaylistCover(ctx context.Context, req *pb.SetPlaylistCoverRequest) (*pb.SetPlaylistCoverResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and user_id are required")
	}
	ext, err := validCoverUpload(req.GetContentType(), req.GetImageData())
	if err != nil {
		return nil, err
	}

	queries := db.New(s.pool)
	current, err := queries.GetPlaylistByID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, databaseError(err)
	}
	if current.OwnerID != req.GetUserId() {
		return nil, status.Error(codes.PermissionDenied, "only the owner can set this playlist's cover")
	}

	thumb, err := s.images.Resize(ctx, req.GetImageData(), coverSize, coverSize)
	if err != nil {
		if errors.Is(err, media.ErrInvalidImage) {
			return nil, status.Error(codes.InvalidArgument, "invalid image data")
		}
		return nil, status.Error(codes.Internal, "could not process image")
	}

	originalKey, err := media.NewObjectKey("playlists", ext)
	if err != nil {
		return nil, status.Error(codes.Internal, "could not generate storage key")
	}
	thumbKey, err := media.NewObjectKey("playlists", "png")
	if err != nil {
		return nil, status.Error(codes.Internal, "could not generate storage key")
	}
	if err := s.covers.Save(originalKey, req.GetImageData()); err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}
	if err := s.covers.Save(thumbKey, thumb); err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}

	tx, txQueries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	original, err := txQueries.CreateImage(ctx, db.CreateImageParams{
		OwnerUserID: current.OwnerID, StorageKey: originalKey, ContentType: req.GetContentType(),
		ByteSize: pgtype.Int4{Int32: int32(len(req.GetImageData())), Valid: true}, Variant: "original",
	})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}
	thumbImage, err := txQueries.CreateImage(ctx, db.CreateImageParams{
		OwnerUserID: current.OwnerID, StorageKey: thumbKey, ContentType: "image/png",
		Width: pgtype.Int4{Int32: coverSize, Valid: true}, Height: pgtype.Int4{Int32: coverSize, Valid: true},
		ByteSize: pgtype.Int4{Int32: int32(len(thumb)), Valid: true}, Variant: "thumb",
		SourceImageID: pgtype.Int8{Int64: original.ID, Valid: true},
	})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}

	updated, err := txQueries.SetPlaylistCover(ctx, db.SetPlaylistCoverParams{
		PlaylistID: req.GetPlaylistId(), CoverImageID: pgtype.Int8{Int64: thumbImage.ID, Valid: true},
	})
	if err != nil {
		return nil, databaseError(err)
	}

	oldFiles := deletePreviousCoverImages(ctx, txQueries, current.CoverImageID)

	if err := commitTx(ctx, tx, "could not save playlist cover"); err != nil {
		return nil, err
	}
	for _, key := range oldFiles {
		s.covers.Delete(key)
	}

	return &pb.SetPlaylistCoverResponse{Playlist: playlistDTO(ctx, db.New(s.pool), updated)}, nil
}

// DeletePlaylistCover retire la cover courante, s'il y en a une -- pas
// d'erreur si la playlist n'en avait pas.
func (s *Service) DeletePlaylistCover(ctx context.Context, req *pb.DeletePlaylistCoverRequest) (*pb.DeletePlaylistCoverResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and user_id are required")
	}
	queries := db.New(s.pool)
	current, err := queries.GetPlaylistByID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, databaseError(err)
	}
	if current.OwnerID != req.GetUserId() {
		return nil, status.Error(codes.PermissionDenied, "only the owner can remove this playlist's cover")
	}

	tx, txQueries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	if current.CoverImageID.Valid {
		if err := txQueries.ClearPlaylistCover(ctx, req.GetPlaylistId()); err != nil {
			return nil, databaseError(err)
		}
	}
	oldFiles := deletePreviousCoverImages(ctx, txQueries, current.CoverImageID)

	if err := commitTx(ctx, tx, "could not remove playlist cover"); err != nil {
		return nil, err
	}
	for _, key := range oldFiles {
		s.covers.Delete(key)
	}

	updated, err := db.New(s.pool).GetPlaylistByID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, databaseError(err)
	}
	return &pb.DeletePlaylistCoverResponse{Playlist: playlistDTO(ctx, db.New(s.pool), updated)}, nil
}

// deletePreviousCoverImages supprime les lignes `images` de l'ancienne
// cover (le thumbnail puis, via source_image_id, l'original qu'il pointait)
// et renvoie leurs storage_key -- à l'appelant de supprimer les fichiers
// eux-mêmes, et seulement après le commit (voir SetPlaylistCover). Ne fait
// rien si `coverImageID` n'était pas renseigné.
func deletePreviousCoverImages(ctx context.Context, queries *db.Queries, coverImageID pgtype.Int8) []string {
	if !coverImageID.Valid {
		return nil
	}
	oldThumb, err := queries.DeleteImage(ctx, coverImageID.Int64)
	if err != nil {
		return nil
	}
	files := []string{oldThumb.StorageKey}
	if oldThumb.SourceImageID.Valid {
		if oldOriginal, err := queries.DeleteImage(ctx, oldThumb.SourceImageID.Int64); err == nil {
			files = append(files, oldOriginal.StorageKey)
		}
	}
	return files
}

func (s *Service) AddSongToPlaylist(ctx context.Context, req *pb.AddSongToPlaylistRequest) (*pb.AddSongToPlaylistResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetDeezerSongId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and deezer_song_id are required")
	}
	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	playlistRow, err := queries.GetPlaylistForUser(ctx, db.GetPlaylistForUserParams{
		PlaylistID: req.GetPlaylistId(), ViewerID: req.GetUserId(),
	})
	if err != nil {
		return nil, databaseError(err)
	}
	if !canEditPlaylist(playlistRow.Playlist, playlistRow.ViewerRole, req.GetUserId()) {
		return nil, status.Error(codes.PermissionDenied, "not allowed to edit this playlist")
	}

	// Vérifie si le song existe déjà dans la base de données. Si ce n'est pas le cas, on le récupère depuis Deezer et on l'ajoute à la base.
	songService := songservice.NewService(s.deezer, tx)
	storedSong, err := songService.GetSongByDeezerID(ctx, req.GetDeezerSongId())
	if err != nil {
		// Si le song n'existe pas, on le récupère depuis Deezer et on l'ajoute à la DB.
		storedSong, err = songService.AddSongFromDeezer(ctx, req.GetDeezerSongId())
		if err != nil {
			return nil, status.Errorf(codes.Internal, "could not add song from Deezer: %v", err)
		}
	}

	// Vérifie si le song est déjà dans la playlist pour éviter les doublons.
	exists, err := queries.PlaylistSongExists(ctx, db.PlaylistSongExistsParams{
		PlaylistID: req.GetPlaylistId(), SongID: storedSong.ID,
	})
	if err != nil {
		return nil, databaseError(err)
	}
	if exists {
		return nil, status.Error(codes.AlreadyExists, "song already exists in the playlist")
	}

	// Sérialise les éditeurs concurrents de cette playlist (prend le verrou de
	// ligne) avant d'appliquer le changement, pour que revision reste sans
	// trou et totalement ordonnée -- voir le commentaire en tête de
	// db/query/playlists.sql.
	revision, err := queries.BumpPlaylistRevision(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, databaseError(err)
	}

	// Ajoute le song à la playlist.
	song, err := queries.AppendSongToPlaylist(ctx, db.AppendSongToPlaylistParams{
		PlaylistID: req.GetPlaylistId(), SongID: storedSong.ID, AddedByID: optionalInt8(req.GetUserId()),
	})
	if err != nil {
		return nil, databaseError(err)
	}
	if err := queries.IncrementPlaylistStats(ctx, db.IncrementPlaylistStatsParams{
		ID: song.PlaylistID, ID_2: song.SongID,
	}); err != nil {
		return nil, databaseError(err)
	}
	if err := appendPlaylistOp(ctx, queries, req.GetPlaylistId(), revision, req.GetUserId(),
		db.PlaylistOpTypeAddSong, map[string]any{"playlist_song_id": song.ID, "song_id": storedSong.ID}); err != nil {
		return nil, err
	}
	if err := commitTx(ctx, tx, "could not save playlist song"); err != nil {
		return nil, err
	}

	freshQueries := db.New(s.pool)
	playlist, err := freshQueries.GetPlaylistByID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, databaseError(err)
	}
	return &pb.AddSongToPlaylistResponse{
		Playlist: playlistDTO(ctx, freshQueries, playlist),
		Songs: []*pb.PlaylistSongDTO{{
			Id: song.ID, PlaylistId: song.PlaylistID, AddedById: song.AddedByID.Int64, SongId: song.SongID,
			Position: int32(song.Position), CreatedAt: song.CreatedAt.Time.Unix(), Song: songDTO(storedSong),
		}},
	}, nil
}

func (s *Service) RemoveSongFromPlaylist(ctx context.Context, req *pb.RemoveSongFromPlaylistRequest) (*pb.RemoveSongFromPlaylistResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetPlaylistSongId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and playlist_song_id are required")
	}
	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	playlistRow, err := queries.GetPlaylistForUser(ctx, db.GetPlaylistForUserParams{
		PlaylistID: req.GetPlaylistId(), ViewerID: req.GetUserId(),
	})
	if err != nil {
		return nil, databaseError(err)
	}
	if !canEditPlaylist(playlistRow.Playlist, playlistRow.ViewerRole, req.GetUserId()) {
		return nil, status.Error(codes.PermissionDenied, "not allowed to edit this playlist")
	}

	duration, err := queries.GetPlaylistSongDuration(ctx, db.GetPlaylistSongDurationParams{
		ID: req.GetPlaylistSongId(), PlaylistID: req.GetPlaylistId(),
	})
	if err != nil {
		return nil, databaseError(err)
	}

	revision, err := queries.BumpPlaylistRevision(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, databaseError(err)
	}
	if err := queries.RemovePlaylistSong(ctx, db.RemovePlaylistSongParams{
		ID: req.GetPlaylistSongId(), PlaylistID: req.GetPlaylistId(),
	}); err != nil {
		return nil, databaseError(err)
	}
	if err := queries.DecrementPlaylistStats(ctx, db.DecrementPlaylistStatsParams{
		ID: req.GetPlaylistId(), TotalDurationSeconds: duration,
	}); err != nil {
		return nil, databaseError(err)
	}
	if err := appendPlaylistOp(ctx, queries, req.GetPlaylistId(), revision, req.GetUserId(),
		db.PlaylistOpTypeRemoveSong, map[string]any{"playlist_song_id": req.GetPlaylistSongId()}); err != nil {
		return nil, err
	}
	if err := commitTx(ctx, tx, "could not remove playlist song"); err != nil {
		return nil, err
	}

	playlistDto, songsDto, err := s.fetchPlaylistWithSongs(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, err
	}
	return &pb.RemoveSongFromPlaylistResponse{
		Playlist: playlistDto,
		Songs:    songsDto,
	}, nil
}

func (s *Service) GetPlaylist(ctx context.Context, req *pb.GetPlaylistRequest) (*pb.GetPlaylistResponse, error) {
	if req.GetPlaylistId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id is required")
	}
	queries := db.New(s.pool)
	playlistRow, err := queries.GetPlaylistForUser(ctx, db.GetPlaylistForUserParams{
		PlaylistID: req.GetPlaylistId(), ViewerID: req.GetViewerId(),
	})
	if err != nil {
		return nil, databaseError(err)
	}
	if !canViewPlaylist(playlistRow.Playlist, playlistRow.ViewerRole, req.GetViewerId()) {
		return nil, status.Error(codes.NotFound, "playlist not found")
	}
	songs, err := queries.GetPlaylistSongsByPlaylistID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, databaseError(err)
	}
	return &pb.GetPlaylistResponse{Playlist: playlistDTO(ctx, queries, playlistRow.Playlist), Songs: playlistSongsDTO(songs)}, nil
}

// appendPlaylistOp journalise une mutation dans playlist_ops, à la revision
// que BumpPlaylistRevision vient de retourner (étape 3 du schéma décrit en
// tête de db/query/playlists.sql).
func appendPlaylistOp(ctx context.Context, queries *db.Queries, playlistID, revision, actorID int64, opType db.PlaylistOpType, payload map[string]any) error {
	encoded, err := json.Marshal(payload)
	if err != nil {
		return status.Error(codes.Internal, "could not encode playlist op payload")
	}
	if _, err := queries.AppendPlaylistOp(ctx, db.AppendPlaylistOpParams{
		PlaylistID: playlistID, Revision: revision, ActorID: optionalInt8(actorID),
		OpType: opType, Payload: encoded,
	}); err != nil {
		return databaseError(err)
	}
	return nil
}

// fetchPlaylistWithSongs charge une playlist et ses chansons, déjà converties en DTO.
func (s *Service) fetchPlaylistWithSongs(ctx context.Context, playlistID int64) (*pb.PlaylistDTO, []*pb.PlaylistSongDTO, error) {
	queries := db.New(s.pool)
	playlist, err := queries.GetPlaylistByID(ctx, playlistID)
	if err != nil {
		return nil, nil, databaseError(err)
	}
	songs, err := queries.GetPlaylistSongsByPlaylistID(ctx, playlistID)
	if err != nil {
		return nil, nil, databaseError(err)
	}
	return playlistDTO(ctx, queries, playlist), playlistSongsDTO(songs), nil
}

func playlistSongsDTO(songs []db.GetPlaylistSongsByPlaylistIDRow) []*pb.PlaylistSongDTO {
	dtos := make([]*pb.PlaylistSongDTO, len(songs))
	for i, song := range songs {
		dtos[i] = &pb.PlaylistSongDTO{
			Id: song.ID, PlaylistId: song.PlaylistID, AddedById: song.AddedByID.Int64,
			SongId: song.SongID, Position: int32(song.Position), CreatedAt: song.CreatedAt.Time.Unix(),
			Song: songDTO(song.Song),
		}
	}
	return dtos
}

func songDTO(song db.Song) *pb.SongDTO {
	return &pb.SongDTO{
		Id: song.ID, DeezerSongId: song.DeezerSongID, Title: song.Title,
		DurationSeconds: int64(song.DurationSeconds), ArtistName: song.ArtistName,
		DeezerArtistId: song.DeezerArtistID.Int64, AlbumTitle: song.AlbumTitle,
		DeezerAlbumId: song.DeezerAlbumID.Int64, CoverUrl: song.CoverUrl.String,
		PreviewUrl: song.PreviewUrl.String,
	}
}

// playlistDTO résout la clé de stockage de la cover (si `p` en a une) avant
// de construire le DTO -- même geste que buildUserDTO pour l'avatar
// (internal/user/service.go) : un échec de cette lecture annexe ne doit pas
// faire échouer la réponse entière.
func playlistDTO(ctx context.Context, queries *db.Queries, p db.Playlist) *pb.PlaylistDTO {
	coverKey := ""
	if p.CoverImageID.Valid {
		if img, err := queries.GetImageByID(ctx, p.CoverImageID.Int64); err == nil {
			coverKey = img.StorageKey
		}
	}
	return &pb.PlaylistDTO{
		Id: p.ID, PublicId: hex.EncodeToString(p.PublicID.Bytes[:]), OwnerId: p.OwnerID,
		Name: p.Name, Visibility: string(p.Visibility), EditLicense: string(p.EditLicense),
		SongCount: p.SongCount, TotalDurationSeconds: p.TotalDurationSeconds, Revision: p.Revision,
		CoverStorageKey: coverKey,
	}
}

func validVisibility(value string) (string, error) {
	if value == "" {
		return "public", nil
	}
	if value != "public" && value != "private" {
		return "", status.Error(codes.InvalidArgument, "visibility must be public or private")
	}
	return value, nil
}

// optionalInt8 convertit un id facultatif en pgtype.Int8. 0 est traité comme
// "non fourni", par cohérence avec le reste du code (added_by_id, actor_id...).
func optionalInt8(id int64) pgtype.Int8 {
	return pgtype.Int8{Int64: id, Valid: id > 0}
}

func databaseError(err error) error {
	if errors.Is(err, pgx.ErrNoRows) {
		return status.Error(codes.NotFound, "playlist or playlist song not found")
	}
	return status.Error(codes.Internal, "playlist database operation failed")
}
