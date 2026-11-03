import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:inzynierka/models/person.dart';

class PersonService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Person>> getPersons({bool full = false}) async {
    if (full) {
      final response = await _client.from('Person').select();

      return (response as List)
          .map((json) => Person.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    final response = await _client.rpc('person_names');

    return (response as List).map((json) {
      final data = json as Map<String, dynamic>;
      return Person(
        id: data['id'] as String,
        firstName: data['first_name'] as String,
        lastName: data['last_name'] as String,
        email: '',
        role: '',
      );
    }).toList();
  }

  Future<void> addPerson(Map<String, dynamic> data) async {
    await _client.from('Person').insert(data);
  }

  Future<Person?> getPersonById(String id) async {
    final response = await _client
        .from('Person')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return Person.fromJson(response);
  }

  Future<Person> updateProfile(
      String id, {
        required String firstName,
        required String lastName,
        String? phone,
      }) async {
    final response = await _client
        .from('Person')
        .update({
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
    })
        .eq('id', id)
        .select()
        .maybeSingle();

    if (response == null) {
      throw Exception('Nie udało się zapisać zmian.');
    }

    return Person.fromJson(response);
  }

  Future<void> updateRole(String id, String role) async {
    await _client.from('Person').update({'role': role}).eq('id', id);
  }

  Future<void> deletePerson(String id) async {
    await _client.from('Person').delete().eq('id', id);
  }
}