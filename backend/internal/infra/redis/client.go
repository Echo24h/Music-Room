package infraredis

import (
	"context"
	"fmt"
	"time"

	"github.com/redis/go-redis/v9"
)

// Config defines connection and pooling settings for Redis.
type Config struct {
	Addr         string
	Password     string
	DB           int
	PoolSize     int
	MinIdleConns int
	DialTimeout  time.Duration
	ReadTimeout  time.Duration
	WriteTimeout time.Duration
}

// DefaultConfig provides sensible production-ready defaults.
func DefaultConfig(addr string, db int) Config {
	return Config{
		Addr:         addr,
		DB:           db,
		PoolSize:     20,
		MinIdleConns: 5,
		DialTimeout:  3 * time.Second,
		ReadTimeout:  2 * time.Second,
		WriteTimeout: 2 * time.Second,
	}
}

// Client wraps a go-redis client with centralized scripts and distributed primitives.
type Client struct {
	rdb     *redis.Client
	scripts *ScriptRegistry
}

// NewClient establishes a Redis connection pool, verifies connectivity, and initializes scripts.
func NewClient(ctx context.Context, cfg Config) (*Client, error) {
	if cfg.Addr == "" {
		cfg.Addr = "127.0.0.1:6379"
	}

	opts := &redis.Options{
		Addr:         cfg.Addr,
		Password:     cfg.Password,
		DB:           cfg.DB,
		PoolSize:     cfg.PoolSize,
		MinIdleConns: cfg.MinIdleConns,
		DialTimeout:  cfg.DialTimeout,
		ReadTimeout:  cfg.ReadTimeout,
		WriteTimeout: cfg.WriteTimeout,
	}

	rdb := redis.NewClient(opts)

	pingCtx, cancel := context.WithTimeout(ctx, cfg.DialTimeout)
	defer cancel()

	if err := rdb.Ping(pingCtx).Err(); err != nil {
		_ = rdb.Close()
		return nil, fmt.Errorf("redis ping failed at %s: %w", cfg.Addr, err)
	}

	scripts := newScriptRegistry()

	return &Client{
		rdb:     rdb,
		scripts: scripts,
	}, nil
}

// Raw returns the underlying go-redis client for direct operations.
func (c *Client) Raw() *redis.Client {
	return c.rdb
}

// Scripts returns the centralized Lua script registry.
func (c *Client) Scripts() *ScriptRegistry {
	return c.scripts
}

// Ping verifies connectivity with the Redis instance.
func (c *Client) Ping(ctx context.Context) error {
	return c.rdb.Ping(ctx).Err()
}

// Close gracefully closes all active connections in the pool.
func (c *Client) Close() error {
	return c.rdb.Close()
}
