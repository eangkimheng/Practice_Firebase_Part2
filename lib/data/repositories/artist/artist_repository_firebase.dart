import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../model/artist/artist.dart';
import '../../../model/comment/comment.dart';
import '../../../model/songs/song.dart';
import '../../dtos/artist_dto.dart';
import '../../dtos/comment_dto.dart';
import '../../dtos/song_dto.dart';
import 'artist_repository.dart';

class ArtistRepositoryFirebase implements ArtistRepository {
  final Uri artistsUri = Uri.https(
    'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/artists.json',
  );

  final Uri songsUri = Uri.https(
    'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/songs.json',
  );

  final Uri commentsUri = Uri.https(
    'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/comments.json',
  );

  List<Artist>? _cachedArtists;

  @override
  Future<List<Artist>> fetchArtists({bool forceFetch = false}) async {
    if (_cachedArtists != null && !forceFetch) {
      return _cachedArtists!;
    }

    final http.Response response = await http.get(artistsUri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> artistJson = json.decode(response.body);

      final List<Artist> result = [];
      for (final entry in artistJson.entries) {
        result.add(ArtistDto.fromJson(entry.key, entry.value));
      }

      _cachedArtists = result;
      return result;
    } else {
      throw Exception('Failed to load artists');
    }
  }

  @override
  Future<Artist?> fetchArtistById(String id) async {
    final List<Artist> artists = await fetchArtists();
    return artists.firstWhere(
      (artist) => artist.id == id,
      orElse: () => throw Exception("No artist found with id $id"),
    );
  }

  @override
  Future<List<Song>> fetchSongsByArtist(String artistId) async {
    final response = await http.get(songsUri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> songJson = json.decode(response.body);

      final List<Song> result = [];
      for (final entry in songJson.entries) {
        final song = SongDto.fromJson(entry.key, entry.value);
        if (song.artistId == artistId) {
          result.add(song);
        }
      }

      return result;
    } else {
      throw Exception('Failed to load songs of artist');
    }
  }

  @override
  Future<List<Comment>> fetchCommentsByArtist(String artistId) async {
    final response = await http.get(commentsUri);

    if (response.statusCode == 200) {
      if (response.body == 'null') {
        return [];
      }

      final Map<String, dynamic> commentJson = json.decode(response.body);

      final List<Comment> result = [];
      for (final entry in commentJson.entries) {
        final comment = CommentDto.fromJson(entry.key, entry.value);
        if (comment.artistId == artistId) {
          result.add(comment);
        }
      }

      return result;
    } else {
      throw Exception('Failed to load comments');
    }
  }

  @override
  Future<void> addComment(String artistId, String text) async {
    final response = await http.post(
      commentsUri,
      body: json.encode({
        "artistId": artistId,
        "text": text,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to add comment');
    }
  }
}