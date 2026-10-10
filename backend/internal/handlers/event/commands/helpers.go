package commands

import (
	"context"
	"errors"
	"math"
	"strconv"
	"time"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

const AutoAdvanceQueue = "event:auto_advance"

func SongDTO(song db.Song) *pb.SongDTO {
	return &pb.SongDTO{
		Id:              song.ID,
		DeezerSongId:    song.DeezerSongID,
		Title:           song.Title,
		DurationSeconds: int64(song.DurationSeconds),
		ArtistName:      song.ArtistName,
		DeezerArtistId:  song.DeezerArtistID.Int64,
		AlbumTitle:      song.AlbumTitle,
		DeezerAlbumId:   song.DeezerAlbumID.Int64,
		CoverUrl:        song.CoverUrl.String,
		PreviewUrl:      song.PreviewUrl.String,
	}
}

func EventDTO(e db.Event) *pb.MusicEventDTO {
	return &pb.MusicEventDTO{
		Id:               e.ID,
		PublicId:         e.PublicID.String(),
		HostId:           e.HostID,
		SourcePlaylistId: e.SourcePlaylistID.Int64,
		Name:             e.Name,
		Description:      e.Description.String,
		Visibility:       string(e.Visibility),
		VoteLicense:      string(e.VoteLicense),
		Status:           string(e.Status),
		Revision:         e.Revision,
		CreatedAt:        e.CreatedAt.Time.Unix(),
		UpdatedAt:        e.UpdatedAt.Time.Unix(),
		StartsAt:         UnixOrZero(e.StartsAt),
		EndsAt:           UnixOrZero(e.EndsAt),
		DeletedAt:        UnixOrZero(e.DeletedAt),
	}
}

func ValidVisibility(value string) (string, error) {
	if value == "" {
		return "public", nil
	}
	if value != "public" && value != "private" {
		return "", status.Error(codes.InvalidArgument, "visibility must be public or private")
	}
	return value, nil
}

func ValidVoteLicense(value string) (string, error) {
	if value == "" {
		return "everyone", nil
	}
	if value != "everyone" && value != "invited_only" && value != "location_time" {
		return "", status.Error(codes.InvalidArgument, "vote_license must be everyone, invited_only or location_time")
	}
	return value, nil
}

func OptionalNumeric(value float64) pgtype.Numeric {
	var n pgtype.Numeric
	if value == 0 {
		return n
	}
	_ = n.Scan(strconv.FormatFloat(value, 'f', 6, 64))
	return n
}

func ParseVoteWindowTime(value string) (pgtype.Time, error) {
	if value == "" {
		return pgtype.Time{}, nil
	}
	t, err := time.Parse("15:04", value)
	if err != nil {
		return pgtype.Time{}, status.Error(codes.InvalidArgument, `vote_window_start and vote_window_end must be "HH:MM"`)
	}
	micros := (time.Duration(t.Hour())*time.Hour + time.Duration(t.Minute())*time.Minute).Microseconds()
	return pgtype.Time{Microseconds: micros, Valid: true}, nil
}

func EventWindow(startsAt, endsAt int64, now time.Time) (pgtype.Timestamptz, pgtype.Timestamptz, error) {
	if startsAt == 0 && endsAt == 0 {
		return pgtype.Timestamptz{}, pgtype.Timestamptz{}, nil
	}
	if startsAt == 0 || endsAt == 0 {
		return pgtype.Timestamptz{}, pgtype.Timestamptz{},
			status.Error(codes.InvalidArgument, "starts_at and ends_at must be set together")
	}
	if endsAt <= startsAt {
		return pgtype.Timestamptz{}, pgtype.Timestamptz{},
			status.Error(codes.InvalidArgument, "ends_at must be after starts_at")
	}
	if endsAt <= now.Unix() {
		return pgtype.Timestamptz{}, pgtype.Timestamptz{},
			status.Error(codes.InvalidArgument, "ends_at must be in the future")
	}
	return pgtype.Timestamptz{Time: time.Unix(startsAt, 0), Valid: true},
		pgtype.Timestamptz{Time: time.Unix(endsAt, 0), Valid: true}, nil
}

func UnixOrZero(t pgtype.Timestamptz) int64 {
	if !t.Valid {
		return 0
	}
	return t.Time.Unix()
}

func PlaybackStateDTO(p db.EventPlaybackState, eventStatus db.EventStatus, song *db.Song) *pb.EventPlaybackDTO {
	dto := &pb.EventPlaybackDTO{
		EventId:             p.EventID,
		CurrentQueueEntryId: p.CurrentEntryID.Int64,
		IsPaused:            p.IsPaused || eventStatus != db.EventStatusLive,
		PositionMs:          p.PositionMs,
		ControllerUserId:    p.ControllerUserID.Int64,
		StartedAt:           UnixOrZero(p.StartedAt),
		UpdatedAt:           UnixOrZero(p.UpdatedAt),
	}
	if song != nil {
		dto.CurrentSong = SongDTO(*song)
	}
	return dto
}

func DatabaseError(err error) error {
	if errors.Is(err, pgx.ErrNoRows) {
		return status.Error(codes.NotFound, "not found")
	}
	return status.Error(codes.Internal, "database operation failed")
}

func RequireVoteResiduals(event db.Event, lat, lon float64) error {
	if event.Status != db.EventStatusScheduled && event.Status != db.EventStatusLive {
		return status.Error(codes.FailedPrecondition, "this event is not open for suggestions or votes")
	}
	if event.VoteLicense != db.VoteLicenseLocationTime {
		return nil
	}
	if !WithinVoteWindow(event) {
		return status.Error(codes.PermissionDenied, "outside this event's vote window")
	}
	if !WithinVenueRadius(event, lat, lon) {
		return status.Error(codes.PermissionDenied, "outside this event's venue radius")
	}
	return nil
}

func CanControlPlayback(ctx context.Context, queries *db.Queries, event db.Event, userID, deviceID int64) (bool, error) {
	if event.HostID == userID {
		return true, nil
	}
	if deviceID <= 0 {
		return false, nil
	}
	_, err := queries.ResolveDeviceControlLicense(ctx, db.ResolveDeviceControlLicenseParams{
		DeviceID: deviceID, GranteeUserID: userID, EventID: pgtype.Int8{Int64: event.ID, Valid: true},
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return false, nil
		}
		return false, DatabaseError(err)
	}
	return true, nil
}

func RequireVenueAndWindow(hasVenue, hasWindow bool) error {
	if !hasVenue || !hasWindow {
		return status.Error(codes.InvalidArgument,
			"vote_license location_time requires venue_latitude, venue_longitude, venue_radius_meters, "+
				"vote_window_start, vote_window_end and vote_window_timezone")
	}
	return nil
}

func WithinVoteWindow(event db.Event) bool {
	loc, err := time.LoadLocation(event.VoteWindowTimezone.String)
	if err != nil {
		return false
	}
	now := time.Now().In(loc)
	nowOfDay := time.Duration(now.Hour())*time.Hour +
		time.Duration(now.Minute())*time.Minute +
		time.Duration(now.Second())*time.Second
	start := time.Duration(event.VoteWindowStart.Microseconds) * time.Microsecond
	end := time.Duration(event.VoteWindowEnd.Microseconds) * time.Microsecond
	if start <= end {
		return nowOfDay >= start && nowOfDay <= end
	}
	return nowOfDay >= start || nowOfDay <= end
}

func WithinVenueRadius(event db.Event, lat, lon float64) bool {
	venueLat, err := event.VenueLatitude.Float64Value()
	if err != nil || !venueLat.Valid {
		return false
	}
	venueLon, err := event.VenueLongitude.Float64Value()
	if err != nil || !venueLon.Valid {
		return false
	}
	if !event.VenueRadiusMeters.Valid {
		return false
	}
	distance := HaversineMeters(venueLat.Float64, venueLon.Float64, lat, lon)
	return distance <= float64(event.VenueRadiusMeters.Int32)
}

const earthRadiusMeters = 6371000.0

func HaversineMeters(lat1, lon1, lat2, lon2 float64) float64 {
	toRad := func(deg float64) float64 { return deg * math.Pi / 180 }
	dLat := toRad(lat2 - lat1)
	dLon := toRad(lon2 - lon1)
	a := math.Sin(dLat/2)*math.Sin(dLat/2) +
		math.Cos(toRad(lat1))*math.Cos(toRad(lat2))*math.Sin(dLon/2)*math.Sin(dLon/2)
	c := 2 * math.Atan2(math.Sqrt(a), math.Sqrt(1-a))
	return earthRadiusMeters * c
}

func RemainingPlayback(positionMs int32, durationSeconds int32) time.Duration {
	remaining := time.Duration(durationSeconds)*time.Second - time.Duration(positionMs)*time.Millisecond
	if remaining < 0 {
		return 0
	}
	return remaining
}
