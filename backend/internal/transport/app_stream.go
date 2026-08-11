package transport

import (
	"context"

	"google.golang.org/protobuf/proto"
)

// AppStream abstracts a single bidirectional or server stream channel,
// regardless of whether the transport layer is WebSocket or gRPC.
type AppStream interface {
	// Send serializes and emits a Protobuf message to the client.
	Send(msg proto.Message) error

	// Recv blocks until the next incoming Protobuf message is received,
	// returning io.EOF when the client closes the stream.
	Recv(msg proto.Message) error

	// Context returns the request context, which cancels when the client disconnects.
	Context() context.Context

	// Close terminates the stream from the server side.
	Close() error
}
