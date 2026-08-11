// package transport

// import (
// 	"context"
// 	"net/http"
// 	"time"

// 	"github.com/gorilla/websocket"
// 	"google.golang.org/protobuf/proto"

// 	pb "example.com/music-app/gen/go/app/v1"
// )

// // We define the websocket handler
// type WSServerHandler struct {
// 	musicServer pb.MusicServiceServer
// }

// // Upgrader to create the TCP connection (Websocket) from the Get request
// var upgrader = websocket.Upgrader{
// 	ReadBufferSize:  1024,
// 	WriteBufferSize: 1024,
// 	CheckOrigin: func(r *http.Request) bool {
// 		// Allow all origins for development (restrict this in production)
// 		return true
// 	},
// }

// // Handle all the websocket event from the host/ws route
// func (h *WSServerHandler) HandleConnection(w http.ResponseWriter, r *http.Request) {

// 	// 1. We upgrade the http connection to TCP connection
// 	conn, err := upgrader.Upgrade(w, r, nil)

// 	// 2. We stop if an error happened
// 	if err != nil {
// 		return
// 	}

// 	// 3. We close the connection when HandleConnection exits
// 	defer conn.Close()

// 	// 4. Read messages in a loop until the connection closes
// 	for {
// 		messageType, rawMessage, err := conn.ReadMessage()

// 		if err != nil {
// 			// Connection closed by client or network error
// 			break
// 		}

// 		// Ensure payload is binary
// 		if messageType != websocket.BinaryMessage {
// 			h.sendError(conn, "Expected binary WebSocket message frame")
// 			continue
// 		}

// 		// 5. Unmarshal into Protobuf binary socket request
// 		var socketRequest pb.SocketRequestDTO

// 		if err := proto.Unmarshal(rawMessage, &socketRequest); err != nil {
// 			h.sendError(conn, "Failed to decode binary envelope")
// 			continue
// 		}

// 		// 6 Handle special request like closing socket for example.
// 		handleSpecialRequest(socketRequest.Event, socketRequest.Payload.Value)

// 		// 7. Dispatch payload
// 		ctx, cancel := context.WithTimeout(r.Context(), 5*time.Second)
// 		response, err := h.dispatchBinary(ctx, socketRequest.Event, socketRequest.Payload.Value)
// 		cancel()

// 		// 8. Handle potential errors
// 		if err != nil {
// 			h.sendError(conn, err.Error())
// 			continue
// 		}

// 		// 9. Send response in a binary payload
// 		respBytes, err := proto.Marshal(response)
// 		if err != nil {
// 			h.sendError(conn, "Failed to encode binary response")
// 			continue
// 		}

// 		conn.WriteMessage(websocket.BinaryMessage, respBytes)
// 	}
// }

// func (h *WSServerHandler) handleSpecialRequest() {

// }

// // Function redirection the socket events to the grpc services
// func (h *WSServerHandler) dispatchBinary(ctx context.Context, qualifiedName string, payload []byte) (proto.Message, error) {

// 	switch qualifiedName {
// 	case "app.v1.GetSongsRequest":
// 		var req pb.GetSongsRequest
// 		if err := proto.Unmarshal(payload, &req); err != nil {
// 			return nil, err
// 		}
// 		return h.musicServer.GetSongs(ctx, &req)

// 	case "app.v1.GetSongDetailRequest":
// 		var req pb.GetSongDetailRequest
// 		if err := proto.Unmarshal(payload, &req); err != nil {
// 			return nil, err
// 		}
// 		return h.musicServer.GetSongDetail(ctx, &req)

// 	default:
// 		return nil, statusErrorUnimplemented
// 	}
// }

// func (h *WSServerHandler) sendError(conn *websocket.Conn, message string) {
// 	errResp := &pb.WebSocketErrorResponse{
// 		Message: message,
// 	}
// 	bytes, _ := proto.Marshal(errResp)
// 	conn.WriteMessage(websocket.BinaryMessage, bytes)
// }