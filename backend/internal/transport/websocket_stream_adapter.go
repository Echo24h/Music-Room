// package transport

// import (
// 	"context"
// 	"io"

// 	"google.golang.org/protobuf/proto"
// )

// type WebSocketStreamAdapter struct {
// 	ctx      context.Context
// 	cancel   context.CancelFunc
// 	safeWS   *SafeWebSocket
// 	inBuffer chan []byte // Channel populated by the connection read loop
// }

// func NewWebSocketStreamAdapter(parentCtx context.Context, safeWS *SafeWebSocket, inBuffer chan []byte) AppStream {
// 	ctx, cancel := context.WithCancel(parentCtx)
// 	return &WebSocketStreamAdapter{
// 		ctx:      ctx,
// 		cancel:   cancel,
// 		safeWS:   safeWS,
// 		inBuffer: inBuffer,
// 	}
// }

// func (a *WebSocketStreamAdapter) Send(msg proto.Message) error {
// 	payload, err := proto.Marshal(msg)
// 	if err != nil {
// 		return err
// 	}
// 	return a.safeWS.WriteBinary(payload)
// }

// func (a *WebSocketStreamAdapter) Recv(msg proto.Message) error {
// 	select {
// 	case <-a.ctx.Done():
// 		return a.ctx.Err()
// 	case raw, ok := <-a.inBuffer:
// 		if !ok {
// 			return io.EOF
// 		}
// 		return proto.Unmarshal(raw, msg)
// 	}
// }

// func (a *WebSocketStreamAdapter) Context() context.Context {
// 	return a.ctx
// }

// func (a *WebSocketStreamAdapter) Close() error {
// 	a.cancel()
// 	return nil
// }
