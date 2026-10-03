package infraredis

import (
	"context"

	"github.com/redis/go-redis/v9"
)

// ScriptRegistry manages all centralized Lua scripts used across the system.
// Having them centralized avoids ad-hoc string literals, enables SHA1 script caching,
// and ensures consistent atomic operations.
type ScriptRegistry struct {
	// PopDueTasks atomically fetches and removes items whose score <= now from a sorted set.
	// KEYS[1]: sorted set key
	// ARGV[1]: current timestamp in milliseconds
	// ARGV[2]: max batch size limit
	PopDueTasks *redis.Script

	// AcquireLock atomically acquires a distributed mutex with an owner token and TTL.
	// KEYS[1]: lock key
	// ARGV[1]: unique owner token (e.g. UUID)
	// ARGV[2]: TTL in milliseconds
	AcquireLock *redis.Script

	// ReleaseLock atomically releases a lock only if the caller owns the matching token.
	// KEYS[1]: lock key
	// ARGV[1]: expected owner token
	ReleaseLock *redis.Script
}

func newScriptRegistry() *ScriptRegistry {
	return &ScriptRegistry{
		PopDueTasks: redis.NewScript(`
			local key = KEYS[1]
			local now = tonumber(ARGV[1])
			local limit = tonumber(ARGV[2])

			local ready = redis.call('ZRANGEBYSCORE', key, '-inf', now, 'LIMIT', 0, limit)
			if #ready > 0 then
				redis.call('ZREM', key, unpack(ready))
			end
			return ready
		`),

		AcquireLock: redis.NewScript(`
			if redis.call('SET', KEYS[1], ARGV[1], 'NX', 'PX', ARGV[2]) then
				return 1
			else
				return 0
			end
		`),

		ReleaseLock: redis.NewScript(`
			if redis.call('GET', KEYS[1]) == ARGV[1] then
				return redis.call('DEL', KEYS[1])
			else
				return 0
			end
		`),
	}
}

// ExecPopDueTasks executes the PopDueTasks script on the given sorted set key.
func (r *ScriptRegistry) ExecPopDueTasks(ctx context.Context, rdb *redis.Client, key string, nowMs int64, limit int) ([]string, error) {
	return r.PopDueTasks.Run(ctx, rdb, []string{key}, nowMs, limit).StringSlice()
}

// ExecAcquireLock attempts to acquire a lock using the AcquireLock script.
func (r *ScriptRegistry) ExecAcquireLock(ctx context.Context, rdb *redis.Client, key string, token string, ttlMs int64) (bool, error) {
	val, err := r.AcquireLock.Run(ctx, rdb, []string{key}, token, ttlMs).Int()
	if err != nil {
		return false, err
	}
	return val == 1, nil
}

// ExecReleaseLock releases a lock if the token matches.
func (r *ScriptRegistry) ExecReleaseLock(ctx context.Context, rdb *redis.Client, key string, token string) (bool, error) {
	val, err := r.ReleaseLock.Run(ctx, rdb, []string{key}, token).Int()
	if err != nil {
		return false, err
	}
	return val == 1, nil
}
