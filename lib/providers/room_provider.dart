import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inzynierka/models/room.dart';
import 'package:inzynierka/services/room_service.dart';

final roomServiceProvider = Provider<RoomService>((ref) {
  return RoomService();
});

final roomListProvider = FutureProvider<List<Room>>((ref) async {
  final service = ref.watch(roomServiceProvider);
  return service.getRooms();
});