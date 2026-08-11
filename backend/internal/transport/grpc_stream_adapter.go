package transport

import (
	"context"

	"google.golang.org/grpc"
	"google.golang.org/protobuf/proto"
)

type GrpcStreamAdapter struct {
	// Generated gRPC stream interface (e.g., pb.MusicService_SyncSongsServer)
	stream grpc.ServerStream
}

func NewGrpcStreamAdapter(stream grpc.ServerStream) AppStream {
	return &GrpcStreamAdapter{stream: stream}
}

func (a *GrpcStreamAdapter) Send(msg proto.Message) error {
	return a.stream.SendMsg(msg)
}

func (a *GrpcStreamAdapter) Recv(msg proto.Message) error {
	return a.stream.RecvMsg(msg)
}

func (a *GrpcStreamAdapter) Context() context.Context {
	return a.stream.Context()
}

func (a *GrpcStreamAdapter) Close() error {
	// gRPC streams close automatically when returning from the handler,
	// but context cancellation can be used for forced termination.
	return nil
}
