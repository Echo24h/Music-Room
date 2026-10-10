package repositories

import (
	"context"
	"log"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
)

// EventRepository holds the event mutations that owe permission tuples.
type EventRepository struct {
	db     outbox.DB
	outbox *outbox.Outbox
}

func NewEventRepository(db outbox.DB, ob *outbox.Outbox) *EventRepository {
	return &EventRepository{db: db, outbox: ob}
}

// EventCreateParams is the event to insert, plus the queue it starts with.
type EventCreateParams struct {
	Insert        sqlc.CreateEventSimpleParams
	SourceSongIDs []int64
}

// Create inserts the event, its host's membership row, its playback state, and any seeded queue entries.
func (r *EventRepository) Create(ctx context.Context, params EventCreateParams) (sqlc.Event, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.Event, []authz.Change, error) {
			queries := sqlc.New(tx)

			hostPublicID, err := queries.GetUserPublicID(ctx, params.Insert.HostID)
			if err != nil {
				return sqlc.Event{}, nil, err
			}

			created, err := queries.CreateEventSimple(ctx, params.Insert)
			if err != nil {
				return sqlc.Event{}, nil, err
			}
			if err := queries.AddEventOwner(ctx, sqlc.AddEventOwnerParams{
				EventID: created.ID, UserID: params.Insert.HostID,
			}); err != nil {
				return sqlc.Event{}, nil, err
			}
			if err := queries.CreateEventPlaybackState(ctx, created.ID); err != nil {
				return sqlc.Event{}, nil, err
			}

			eventPublicID := created.PublicID.String()
			changes := []authz.Change{authz.NewEvent(
				eventPublicID,
				hostPublicID.String(),
				authz.Visibility(created.Visibility),
				authz.VoteLicense(created.VoteLicense),
				voteWindowOf(created),
			)}

			for _, songID := range params.SourceSongIDs {
				entry, err := queries.SuggestSongToQueue(ctx, sqlc.SuggestSongToQueueParams{
					PublicID:      pgtype.Text{Valid: false},
					EventID:       created.ID,
					SongID:        songID,
					SuggestedByID: params.Insert.HostID,
				})
				if err != nil {
					return sqlc.Event{}, nil, err
				}
				changes = append(changes, authz.NewQueueEntry(
					entry.PublicID.String(), eventPublicID, hostPublicID.String(),
				))
			}

			return created, changes, nil
		})
}

// SetVoteLicense swaps the licence and the venue/window columns that go with it.
func (r *EventRepository) SetVoteLicense(ctx context.Context, params sqlc.SetEventVoteLicenseParams) (sqlc.Event, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.Event, []authz.Change, error) {
			updated, err := sqlc.New(tx).SetEventVoteLicense(ctx, params)
			if err != nil {
				return sqlc.Event{}, nil, err
			}

			change := authz.EventVoteLicense(
				updated.PublicID.String(),
				authz.VoteLicense(updated.VoteLicense),
				voteWindowOf(updated),
			)
			return updated, []authz.Change{change}, nil
		})
}

// AddMember adds an invited user to the event as a viewer.
func (r *EventRepository) AddMember(ctx context.Context, eventID, userID int64) error {
	_, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (struct{}, []authz.Change, error) {
			queries := sqlc.New(tx)

			event, err := queries.GetEventByID(ctx, eventID)
			if err != nil {
				return struct{}{}, nil, err
			}
			memberPublicID, err := queries.GetUserPublicID(ctx, userID)
			if err != nil {
				return struct{}{}, nil, err
			}

			if err := queries.AddEventMember(ctx, sqlc.AddEventMemberParams{
				EventID: eventID, UserID: userID,
			}); err != nil {
				return struct{}{}, nil, err
			}

			change := authz.EventMember(
				event.PublicID.String(), memberPublicID.String(), authz.RoleViewer,
			)
			return struct{}{}, []authz.Change{change}, nil
		})
	return err
}

// SuggestSong adds one song to an event's queue.
func (r *EventRepository) SuggestSong(ctx context.Context, eventID, songID, suggesterID int64, queueEntryPublicID string) (sqlc.EventQueueEntry, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.EventQueueEntry, []authz.Change, error) {
			queries := sqlc.New(tx)

			event, err := queries.GetEventByID(ctx, eventID)
			if err != nil {
				return sqlc.EventQueueEntry{}, nil, err
			}

			var suggesterPublicID string
			if suggesterID > 0 {
				id, err := queries.GetUserPublicID(ctx, suggesterID)
				if err != nil {
					return sqlc.EventQueueEntry{}, nil, err
				}
				suggesterPublicID = id.String()
			}

			entry, err := queries.SuggestSongToQueue(ctx, sqlc.SuggestSongToQueueParams{
				PublicID:      pgtype.Text{String: queueEntryPublicID, Valid: queueEntryPublicID != ""},
				EventID:       eventID,
				SongID:        songID,
				SuggestedByID: suggesterID,
			})
			if err != nil {
				return sqlc.EventQueueEntry{}, nil, err
			}

			change := authz.NewQueueEntry(
				entry.PublicID.String(), event.PublicID.String(), suggesterPublicID,
			)
			return entry, []authz.Change{change}, nil
		})
}

func voteWindowOf(event sqlc.Event) *authz.VoteWindow {
	if event.VoteLicense != sqlc.VoteLicenseLocationTime {
		return nil
	}
	if !event.VoteWindowStart.Valid || !event.VoteWindowEnd.Valid || !event.VoteWindowTimezone.Valid {
		return nil
	}

	window := authz.VoteWindow{
		StartMinutes: int(event.VoteWindowStart.Microseconds / int64(time.Minute/time.Microsecond)),
		EndMinutes:   int(event.VoteWindowEnd.Microseconds / int64(time.Minute/time.Microsecond)),
		Timezone:     event.VoteWindowTimezone.String,
	}
	if err := window.Validate(); err != nil {
		log.Printf("authz: event %s has an unusable vote window, no vote tuple written: %v",
			event.PublicID.String(), err)
		return nil
	}
	return &window
}
