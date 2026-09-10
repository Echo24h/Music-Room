package event

import (
	"context"
	"errors"
	"math"
	"time"

	db "example.com/music-app/db/sqlc"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// canViewEvent implémente la règle de visibilité du sujet (V.2.1) : un
// événement public se trouve et se vote par tout le monde ; un événement
// privé seulement par son hôte ou un membre invité (event_members).
func (s *Service) canViewEvent(ctx context.Context, queries *db.Queries, event db.Event, userID int64) (bool, error) {
	if event.Visibility == db.ResourceVisibilityPublic || event.HostID == userID {
		return true, nil
	}
	member, err := queries.EventMemberExists(ctx, db.EventMemberExistsParams{EventID: event.ID, UserID: userID})
	if err != nil {
		return false, databaseError(err)
	}
	return member, nil
}

// canVoteInEvent implémente la licence de vote du sujet (V.2.1) : par
// défaut tout le monde peut voter ; avec "invited_only" seuls les invités
// (event_members) le peuvent ; avec "location_time" il faut être dans le
// rayon du lieu ET dans le créneau horaire du jour.
func (s *Service) canVoteInEvent(ctx context.Context, queries *db.Queries, event db.Event, userID int64, lat, lon float64) (bool, error) {
	switch event.VoteLicense {
	case db.VoteLicenseInvitedOnly:
		if event.HostID == userID {
			return true, nil
		}
		member, err := queries.EventMemberExists(ctx, db.EventMemberExistsParams{EventID: event.ID, UserID: userID})
		if err != nil {
			return false, databaseError(err)
		}
		return member, nil
	case db.VoteLicenseLocationTime:
		return withinVoteWindow(event) && withinVenueRadius(event, lat, lon), nil
	default: // "everyone": déjà filtré par canViewEvent, qui a dû passer avant.
		return true, nil
	}
}

// canControlPlayback implémente V.2.2 Music Control Delegation pour la
// radio d'un événement : l'hôte peut toujours piloter la lecture ; sinon il
// faut un appareil (deviceID) porteur d'une délégation active — permanente
// ou limitée à cet événement.
func (s *Service) canControlPlayback(ctx context.Context, queries *db.Queries, event db.Event, userID, deviceID int64) (bool, error) {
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
		return false, databaseError(err)
	}
	return true, nil
}

// requireVenueAndWindow vérifie, à la création d'un événement, que la
// licence "location_time" a bien tous les champs dont elle a besoin
// (contrainte events_location_time_license_check en base).
func requireVenueAndWindow(hasVenue, hasWindow bool) error {
	if !hasVenue || !hasWindow {
		return status.Error(codes.InvalidArgument,
			"vote_license location_time requires venue_latitude, venue_longitude, venue_radius_meters, "+
				"vote_window_start, vote_window_end and vote_window_timezone")
	}
	return nil
}

// withinVoteWindow reporte si l'heure actuelle, dans le fuseau horaire du
// lieu, tombe dans le créneau quotidien autorisé (ex. 16h-18h). Gère le cas
// d'un créneau qui traverse minuit.
func withinVoteWindow(event db.Event) bool {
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
	return nowOfDay >= start || nowOfDay <= end // le créneau traverse minuit.
}

// withinVenueRadius reporte si (lat, lon) se trouve à moins de
// venue_radius_meters du lieu de l'événement.
func withinVenueRadius(event db.Event, lat, lon float64) bool {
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
	distance := haversineMeters(venueLat.Float64, venueLon.Float64, lat, lon)
	return distance <= float64(event.VenueRadiusMeters.Int32)
}

const earthRadiusMeters = 6371000.0

// haversineMeters calcule la distance orthodromique entre deux points en
// mètres.
func haversineMeters(lat1, lon1, lat2, lon2 float64) float64 {
	toRad := func(deg float64) float64 { return deg * math.Pi / 180 }
	dLat := toRad(lat2 - lat1)
	dLon := toRad(lon2 - lon1)
	a := math.Sin(dLat/2)*math.Sin(dLat/2) +
		math.Cos(toRad(lat1))*math.Cos(toRad(lat2))*math.Sin(dLon/2)*math.Sin(dLon/2)
	c := 2 * math.Atan2(math.Sqrt(a), math.Sqrt(1-a))
	return earthRadiusMeters * c
}
