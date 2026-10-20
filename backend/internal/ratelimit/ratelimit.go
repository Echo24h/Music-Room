// Package ratelimit caps how fast one IP address may call the REST gateway.
//
// A coarse guard against one machine flooding the API, not a quota: each
// address gets a token bucket, refilled at perSecond and holding burst. The
// app talks native gRPC (:50051), which does not go through here; the REST
// gateway is for Swagger, scripts and tests. In memory: there is one backend.
package ratelimit

import (
	"io"
	"net"
	"net/http"
	"sync"
	"time"

	"golang.org/x/time/rate"
)

// idleAfter is how long an address keeps its bucket without calling. A bucket
// left alone that long is full again anyway, so forgetting it changes nothing.
const idleAfter = 10 * time.Minute

type Limiter struct {
	perSecond rate.Limit
	burst     int

	mu        sync.Mutex
	addresses map[string]*address
	swept     time.Time
	now       func() time.Time
}

type address struct {
	bucket *rate.Limiter
	seen   time.Time
}

func New(perSecond, burst int) *Limiter {
	return &Limiter{
		perSecond: rate.Limit(perSecond),
		burst:     burst,
		addresses: map[string]*address{},
		now:       time.Now,
	}
}

// Allow takes one token from ip's bucket.
func (l *Limiter) Allow(ip string) bool {
	l.mu.Lock()
	defer l.mu.Unlock()

	now := l.now()
	if now.Sub(l.swept) > idleAfter {
		for key, a := range l.addresses {
			if now.Sub(a.seen) > idleAfter {
				delete(l.addresses, key)
			}
		}
		l.swept = now
	}
	a, ok := l.addresses[ip]
	if !ok {
		a = &address{bucket: rate.NewLimiter(l.perSecond, l.burst)}
		l.addresses[ip] = a
	}
	a.seen = now
	return a.bucket.AllowN(now, 1)
}

// Middleware answers 429 to an address past its rate, with the body
// grpc-gateway gives any error (code 8, RESOURCE_EXHAUSTED). The address is
// the connection's: the backend is not behind a proxy, so X-Forwarded-For
// would only be what the client chose to write.
func (l *Limiter) Middleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ip, _, err := net.SplitHostPort(r.RemoteAddr)
		if err != nil {
			ip = r.RemoteAddr
		}
		if !l.Allow(ip) {
			w.Header().Set("Content-Type", "application/json")
			w.Header().Set("Retry-After", "1")
			w.WriteHeader(http.StatusTooManyRequests)
			_, _ = io.WriteString(w, `{"code":8,"message":"too many requests","details":[]}`)
			return
		}
		next.ServeHTTP(w, r)
	})
}
