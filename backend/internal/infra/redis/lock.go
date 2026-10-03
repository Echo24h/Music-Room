package infraredis

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
)

var (
	ErrLockNotAcquired = errors.New("lock could not be acquired")
	ErrLockLost        = errors.New("lock was already released or expired")
)

// Locker provides distributed mutual exclusion across multiple server nodes.
type Locker struct {
	client *Client
}

// NewLocker constructs a distributed locker.
func NewLocker(client *Client) *Locker {
	return &Locker{client: client}
}

// Lock represents an acquired distributed lock lease.
type Lock struct {
	locker *Locker
	key    string
	token  string
}

// Acquire tries to acquire a distributed lock on resourceKey.
// If the lock is already held by another node, it immediately returns ErrLockNotAcquired.
func (l *Locker) Acquire(ctx context.Context, resourceKey string, ttl time.Duration) (*Lock, error) {
	token := uuid.NewString()
	key := "lock:" + resourceKey
	ttlMs := ttl.Milliseconds()

	acquired, err := l.client.scripts.ExecAcquireLock(ctx, l.client.rdb, key, token, ttlMs)
	if err != nil {
		return nil, fmt.Errorf("acquire lock: %w", err)
	}
	if !acquired {
		return nil, ErrLockNotAcquired
	}

	return &Lock{
		locker: l,
		key:    key,
		token:  token,
	}, nil
}

// Release safely releases the lock only if the token still matches.
func (lk *Lock) Release(ctx context.Context) error {
	released, err := lk.locker.client.scripts.ExecReleaseLock(ctx, lk.locker.client.rdb, lk.key, lk.token)
	if err != nil {
		return fmt.Errorf("release lock: %w", err)
	}
	if !released {
		return ErrLockLost
	}
	return nil
}
