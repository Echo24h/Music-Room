package auth

import (
	"context"
	"errors"
	"strings"

	"google.golang.org/grpc/metadata"
)

var errMissingToken = errors.New("missing session token")

const authHeader = "authorization"

// bearerToken extracts token from grpc header "authorization: Bearer <token>".
func bearerToken(ctx context.Context) (string, error) {
	md, ok := metadata.FromIncomingContext(ctx)
	if !ok {
		return "", errMissingToken
	}

	values := md.Get(authHeader)
	if len(values) == 0 {
		return "", errMissingToken
	}

	const prefix = "bearer "
	raw := values[0]
	if len(raw) <= len(prefix) || !strings.EqualFold(raw[:len(prefix)], prefix) {
		return "", errMissingToken
	}

	token := strings.TrimSpace(raw[len(prefix):])
	if token == "" {
		return "", errMissingToken
	}
	return token, nil
}
