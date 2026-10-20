package interceptor

import (
	"strconv"
	"time"

	"example.com/music-app/internal/ratelimit"
	"golang.org/x/time/rate"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// userLimits caps how often one user may call a social route, gRPC or REST:
// spamming friend requests, or walking the user directory with SearchUsers.
// Past it, RESOURCE_EXHAUSTED (429 through the gateway). A route not listed
// here is not limited per user.
//
// No minimum delay per pair after a decline, an unfriend or a block: blocking
// already stops every request from the blocked user, and this limit slows the
// rest. Unfriend and unblock delete their row, so the delay would need its own
// store, for little.
var userLimits = map[string]*ratelimit.Limiter{
	// 10 in a row, then one every 6 s: 10 a minute.
	"/music_room.v1.UserService/SendFriendRequest": ratelimit.New(rate.Every(6*time.Second), 10),
	"/music_room.v1.UserService/RemoveFriend":      ratelimit.New(rate.Every(6*time.Second), 10),
	"/music_room.v1.UserService/BlockUser":         ratelimit.New(rate.Every(6*time.Second), 10),
	"/music_room.v1.UserService/UnblockUser":       ratelimit.New(rate.Every(6*time.Second), 10),
	// One a second, 10 in a row: a search as the user types.
	"/music_room.v1.UserService/SearchUsers": ratelimit.New(1, 10),
}

// throttle takes one call from userID's budget on method, if it has one.
func throttle(method string, userID int64) error {
	limiter, ok := userLimits[method]
	if !ok || userID <= 0 {
		return nil
	}
	if !limiter.Allow(strconv.FormatInt(userID, 10)) {
		return status.Error(codes.ResourceExhausted, "too many requests, try again in a moment")
	}
	return nil
}
