package interceptor

import (
	"testing"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

func TestThrottleLimitsEachUserOnASocialRoute(t *testing.T) {
	const method = "/music_room.v1.UserService/BlockUser"
	const user, other = 900001, 900002

	for i := range 10 {
		if err := throttle(method, user); err != nil {
			t.Fatalf("call %d of the burst refused: %v", i+1, err)
		}
	}
	if status.Code(throttle(method, user)) != codes.ResourceExhausted {
		t.Fatal("the 11th call in a row was allowed")
	}
	if err := throttle(method, other); err != nil {
		t.Fatalf("another user shares the first one's budget: %v", err)
	}
	if err := throttle("/music_room.v1.EventService/CastVote", user); err != nil {
		t.Fatalf("a route without a limit was throttled: %v", err)
	}
}

func TestEveryLimitedRouteHasAPolicy(t *testing.T) {
	for method := range userLimits {
		if _, ok := policies[method]; !ok {
			t.Errorf("%s is limited but has no policy: the name is wrong, or the route is gone", method)
		}
	}
}
