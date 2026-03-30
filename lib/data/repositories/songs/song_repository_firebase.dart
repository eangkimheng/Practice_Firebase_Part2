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

  @override
  Future<List<Song>> fetchSongs() async {
    final response = await http.get(songsUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonMap = json.decode(response.body);

      List<Song> songs = [];
      for (final entry in jsonMap.entries) {
        songs.add(SongDto.fromJson(entry.key, entry.value));
      }

      return songs;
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

    int newLikes = song.likes + 1;

    final response = await http.patch(
      songUri,
      body: json.encode({"likes": newLikes}),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to like song");
    }
  }
}