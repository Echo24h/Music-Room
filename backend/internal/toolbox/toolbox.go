package toolbox

import (
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	dobermanninfra "example.com/music-app/internal/infra/dobermann"
	"example.com/music-app/internal/infra/media"
	"example.com/music-app/internal/infra/music_provider"
	infraredis "example.com/music-app/internal/infra/redis"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
)

// Toolbox provides handlers with high-level access to core platform capabilities.
type Toolbox struct {
	Pool      *pgxpool.Pool
	RDB       *redis.Client
	Pipeline  *CommandPipeline
	Rooms     *RoomManager
	Music     *MusicManager
	Scheduler *infraredis.DelayedScheduler
	Authz     *authz.Client
	Outbox    *outbox.Outbox
	Media     *media.Store
	Images    *media.Client
}

// NewToolbox constructs the unified toolbox with all core platform dependencies.
func NewToolbox(
	pool *pgxpool.Pool,
	rdb *redis.Client,
	streamer *dobermanninfra.RedisPostgresEventStreamer,
	authzClient *authz.Client,
	tupleOutbox *outbox.Outbox,
	mediaStore *media.Store,
	imageClient *media.Client,
	deezer *music_provider.DeezerClient,
	scheduler *infraredis.DelayedScheduler,
) *Toolbox {
	tb := &Toolbox{
		Pool:      pool,
		RDB:       rdb,
		Scheduler: scheduler,
		Authz:     authzClient,
		Outbox:    tupleOutbox,
		Media:     mediaStore,
		Images:    imageClient,
	}
	tb.Pipeline = NewCommandPipeline(pool, rdb, streamer)
	tb.Rooms = NewRoomManager(rdb)
	tb.Music = NewMusicManager(deezer)
	return tb
}
