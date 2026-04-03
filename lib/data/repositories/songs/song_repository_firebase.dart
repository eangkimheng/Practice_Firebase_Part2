import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../model/songs/song.dart';
import '../../dtos/song_dto.dart';
import 'song_repository.dart';

class SongRepositoryFirebase extends SongRepository {
  final Uri songsUri = Uri.https(
    'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/songs.json',
  );

  List<Song>? _cachedSongs;

  @override
  Future<List<Song>> fetchSongs({bool forceFetch = false}) async {
    if (_cachedSongs != null && !forceFetch) {
      return _cachedSongs!;
    }

    final response = await http.get(songsUri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> songJson = json.decode(response.body);

      final List<Song> result = [];
      for (final entry in songJson.entries) {
        result.add(SongDto.fromJson(entry.key, entry.value));
      }

      _cachedSongs = result;
      return result;
    } else {
      throw Exception('Failed to load songs');
    }
  }

  @override
  Future<void> likeSong(Song song) async {
    final Uri songUri = Uri.https(
      'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/songs/${song.id}.json',
    );

    final int newLikes = song.likes + 1;

    final response = await http.patch(
      songUri,
      body: json.encode({"likes": newLikes}),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to like song");
    }

    // update cache too
    if (_cachedSongs != null) {
      _cachedSongs = _cachedSongs!.map((s) {
        if (s.id == song.id) {
          return s.copyWith(likes: newLikes);
        }
        return s;
      }).toList();
    }
  }
}