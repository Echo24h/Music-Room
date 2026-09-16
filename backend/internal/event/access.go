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

// canViewEvent et canVoteInEvent vivaient ici.
//
// Elles répondaient en Go, depuis events.visibility / events.vote_license /
// event_members, à ce que le graphe répond maintenant : event#can_view et
// event#can_vote (ou can_suggest_song), posés par l'intercepteur avant le
// handler (internal/interceptor/policy.go). Elles sont supprimées plutôt que
// gardées en second avis : deux systèmes de permissions qui répondent à la
// même question finissent par diverger, et c'est alors le plus permissif qui
// gagne.
//
// Ce qui reste dans ce fichier est exactement ce que le graphe ne peut pas
// savoir, et la liste est courte : la distance au lieu (CEL n'a pas de
// fonctions géospatiales), la validation d'entrée de la licence
// location_time, et la délégation de lecture -- voir canControlPlayback.

// requireVoteResiduals vérifie ce qu'il reste à vérifier après event#can_vote,
// sous une licence location_time.
//
// Le créneau horaire est une condition CEL portée par le tuple window_vote et
// a donc déjà été évalué ; il est revérifié ici pour une raison précise : la
// condition compare l'heure au créneau, et la vérification Go compare la même
// chose à la même horloge, donc elles ne peuvent pas diverger -- mais le
// rayon, lui, n'existe que de ce côté. Un Check qui passe veut dire "dans le
// créneau", jamais "sur place" (docs/permissions.md §11).
//
// Coordonnées absentes (0,0) : refusé. Sous cette licence, ne pas dire où on
// est n'est pas la même chose qu'être au bon endroit.
func requireVoteResiduals(event db.Event, lat, lon float64) error {
	// PLACEHOLDER -- events.status n'est vérifié nulle part, ni ici ni
	// ailleurs. docs/permissions.md §11 le demande : on ne suggère et on ne
	// vote que dans un événement `scheduled` ou `live`. Ce n'est pas un tuple
	// et ça ne le sera pas (le statut change à chaque pause, ce serait une
	// écriture de tuple par action de lecture), donc c'est ici que ça va :
	//
	//	if event.Status != db.EventStatusScheduled && event.Status != db.EventStatusLive {
	//		return status.Error(codes.FailedPrecondition, "this event is not open for votes")
	//	}
	//
	// Laissé en attente et non écrit : il faut d'abord décider ce que
	// `paused` autorise, et le scheduler (scheduler.go) n'est pas branché sur
	// les transitions de statut.
	if event.VoteLicense != db.VoteLicenseLocationTime {
		return nil
	}
	if !withinVoteWindow(event) {
		return status.Error(codes.PermissionDenied, "outside this event's vote window")
	}
	if !withinVenueRadius(event, lat, lon) {
		return status.Error(codes.PermissionDenied, "outside this event's venue radius")
	}
	return nil
}

// canControlPlayback implémente V.2.2 Music Control Delegation pour la
// radio d'un événement : l'hôte peut toujours piloter la lecture ; sinon il
// faut un appareil (deviceID) porteur d'une délégation active — permanente
// ou limitée à cet événement.
//
// PLACEHOLDER -- celle-ci RESTE en SQL, et c'est le seul contrôle d'accès
// encore décidé ici.
// La règle est un OU entre deux objets (docs/permissions.md §12) :
// Check(event#can_control_playback) OU Check(device#can_skip) -- et laquelle
// des cinq relations de l'appareil dépend du bouton pressé. La table de
// politique ne sait pas exprimer ça, et la réduire à un seul des deux termes
// enfermerait dehors soit les délégués, soit la licence. À porter vers deux
// Check dans ce handler, avec request_event_id dans le contexte de condition :
// c'est la dernière lecture de permission qui n'interroge pas le graphe
// (docs/todo.md).
//
// Ce que l'appel SQL fait déjà correctement et que le graphe ferait autrement :
// revoked_at et expires_at sont dans la requête (voir
// ResolveDeviceControlLicense), là où le graphe les traite par suppression de
// tuple et par la condition license_active.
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
