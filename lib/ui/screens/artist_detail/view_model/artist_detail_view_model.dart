import 'package:flutter/material.dart';

import '../../../../data/repositories/artist/artist_repository.dart';
import '../../../../model/artist/artist.dart';
import '../../../../model/comment/comment.dart';
import '../../../../model/songs/song.dart';
import '../../../utils/async_value.dart';

class ArtistDetailViewModel extends ChangeNotifier {
  final ArtistRepository artistRepository;
  final String artistId;

  AsyncValue<Artist> artistValue = AsyncValue.loading();
  AsyncValue<List<Song>> songsValue = AsyncValue.loading();
  AsyncValue<List<Comment>> commentsValue = AsyncValue.loading();

  ArtistDetailViewModel({
    required this.artistRepository,
    required this.artistId,
  }) {
    fetchData();
  }

  Future<void> fetchData() async {
    artistValue = AsyncValue.loading();
    songsValue = AsyncValue.loading();
    commentsValue = AsyncValue.loading();
    notifyListeners();

    try {
      final artist = await artistRepository.fetchArtistById(artistId);
      final songs = await artistRepository.fetchSongsByArtist(artistId);
      final comments = await artistRepository.fetchCommentsByArtist(artistId);

      artistValue = AsyncValue.success(artist!);
      songsValue = AsyncValue.success(songs);
      commentsValue = AsyncValue.success(comments);
    } catch (e) {
      artistValue = AsyncValue.error(e);
      songsValue = AsyncValue.error(e);
      commentsValue = AsyncValue.error(e);
    }

    notifyListeners();
  }

  Future<void> addComment(String text) async {
    if (text.trim().isEmpty) {
      commentsValue = AsyncValue.error(Exception("Comment cannot be empty"));
      notifyListeners();
      return;
    }

    try {
      await artistRepository.addComment(artistId, text.trim());
      final comments = await artistRepository.fetchCommentsByArtist(artistId);
      commentsValue = AsyncValue.success(comments);
      notifyListeners();
    } catch (e) {
      commentsValue = AsyncValue.error(e);
      notifyListeners();
    }
  }
}