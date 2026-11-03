import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:inzynierka/models/post.dart';

class PostService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Post>> getPosts() async {
    final response = await _client.from('Post').select();

    return (response as List)
        .map((json) => Post.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Post>> getApprovedPosts() async {
    final response = await _client
        .from('Post')
        .select()
        .eq('status', 'approved')
        .order('published_at', ascending: false);

    return (response as List)
        .map((json) => Post.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Post>> getPendingPosts() async {
    final response = await _client
        .from('Post')
        .select()
        .eq('status', 'pending')
        .order('published_at', ascending: true);

    return (response as List)
        .map((json) => Post.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Post>> getPostsForPerson(String personId) async {
    final response = await _client
        .from('Post')
        .select()
        .eq('person_id', personId)
        .order('published_at', ascending: false);

    return (response as List)
        .map((json) => Post.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<String> uploadPhoto(File file, String fileName) async {
    final bytes = await file.readAsBytes();
    await _client.storage.from('post-photos').uploadBinary(
      fileName,
      bytes,
      fileOptions: const FileOptions(upsert: false),
    );
    return _client.storage.from('post-photos').getPublicUrl(fileName);
  }

  Future<void> addPost(Map<String, dynamic> data) async {
    await _client.from('Post').insert(data);
  }

  Future<void> updateStatus(String id, String status) async {
    final response = await _client
        .from('Post')
        .update({'status': status})
        .eq('id', id)
        .select();

    if ((response as List).isEmpty) {
      throw Exception('Brak uprawnień do zmiany statusu tego posta.');
    }
  }

  Future<String?> _getPhotoUrl(String id) async {
    final post = await _client
        .from('Post')
        .select('photo_url')
        .eq('id', id)
        .maybeSingle();

    if (post == null) {
      throw Exception('Brak uprawnień do tego posta.');
    }

    final photoUrl = post['photo_url'] as String?;
    if (photoUrl == null || photoUrl.isEmpty) return null;
    return photoUrl;
  }

  Future<void> deletePhoto(String photoUrl) async {
    final segments = Uri.parse(photoUrl).pathSegments;
    final bucketIndex = segments.indexOf('post-photos');
    if (bucketIndex == -1 || bucketIndex == segments.length - 1) return;

    final path = segments.sublist(bucketIndex + 1).join('/');
    await _client.storage.from('post-photos').remove([path]);
  }

  Future<void> rejectPost(String id) async {
    final photoUrl = await _getPhotoUrl(id);
    if (photoUrl != null) {
      await deletePhoto(photoUrl);
    }

    final response = await _client
        .from('Post')
        .update({'status': 'rejected', 'photo_url': ''})
        .eq('id', id)
        .select();

    if ((response as List).isEmpty) {
      throw Exception('Brak uprawnień do zmiany statusu tego posta.');
    }
  }

  Future<void> deletePost(String id) async {
    final photoUrl = await _getPhotoUrl(id);
    if (photoUrl != null) {
      await deletePhoto(photoUrl);
    }

    final response = await _client
        .from('Post')
        .delete()
        .eq('id', id)
        .select();

    if ((response as List).isEmpty) {
      throw Exception('Brak uprawnień do usunięcia tego posta.');
    }
  }
}