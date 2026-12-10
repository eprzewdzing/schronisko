import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:inzynierka/models/room.dart';

class RoomService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Room>> getRooms() async {
    final response = await _client
        .from('Room')
        .select()
        .order('map_row')
        .order('map_col');

    return (response as List)
        .map((json) => Room.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}