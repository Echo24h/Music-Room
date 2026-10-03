import 'package:app/core/commands/categories/grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/event_service.pbgrpc.dart';

// One command per EventService RPC the app calls. Add the rest as pages need them.

class GetMusicEventsCommand
    extends RpcCallCommand<GetMusicEventsRequest, GetMusicEventsResponse, EventServiceClient> {
  const GetMusicEventsCommand(super.request);

  @override
  Future<GetMusicEventsResponse> execute(
    EventServiceClient client,
    GetMusicEventsRequest request,
  ) =>
      client.getMusicEvents(request);
}

class CreateEventCommand
    extends RpcCallCommand<CreateEventRequest, CreateEventResponse, EventServiceClient> {
  const CreateEventCommand(super.request);

  @override
  Future<CreateEventResponse> execute(
    EventServiceClient client,
    CreateEventRequest request,
  ) =>
      client.createEvent(request);
}
