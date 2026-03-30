import 'package:flutter/material.dart';

import '../../../../data/repositories/artist/artist_repository.dart';
import '../../../../data/repositories/songs/song_repository.dart';
import '../../../../model/artist/artist.dart';
import '../../../../model/songs/song.dart';
import '../../../states/player_state.dart';
import '../../../utils/async_value.dart';
import 'library_item_data.dart';

class LibraryViewModel extends ChangeNotifier {
  final SongRepository songRepository;
  final ArtistRepository artistRepository;
  final PlayerState playerState;

  AsyncValue<List<LibraryItemData>> data = AsyncValue.loading();

  LibraryViewModel({
    required this.songRepository,
    required this.artistRepository,
    required this.playerState,
  }) {
    playerState.addListener(notifyListeners);
    _init();
  }

  @override
  void dispose() {
    playerState.removeListener(notifyListeners);
    super.dispose();
  }

  void _init() {
    fetchSong();
  }

  /// 🔄 Fetch songs + artists (with cache support)
  Future<void> fetchSong({bool forceFetch = false}) async {
    data = AsyncValue.loading();
    notifyListeners();

    try {
      // 1. Fetch songs
      final List<Song> songs =
          await songRepository.fetchSongs(forceFetch: forceFetch);

      // 2. Fetch artists
      final List<Artist> artists =
          await artistRepository.fetchArtists(forceFetch: forceFetch);

      // 3. Map artistId -> artist
      final Map<String, Artist> mapArtist = {
        for (var artist in artists) artist.id: artist
      };

      // 4. Combine data
      final List<LibraryItemData> result = songs
          .map(
            (song) => LibraryItemData(
              song: song,
              artist: mapArtist[song.artistId]!,
            ),
          )
          .toList();

      data = AsyncValue.success(result);
    } catch (e) {
      data = AsyncValue.error(e);
    }
    notifyListeners();
  }

  Future<void> likeSong(Song song) async {
    try {
      await songRepository.likeSong(song);
      await fetchSong(); 
    } catch (e) {
      data = AsyncValue.error(e);
      notifyListeners();
    }
  }

  /// ▶️ Player logic
  bool isSongPlaying(Song song) => playerState.currentSong == song;

  void start(Song song) => playerState.start(song);

  void stop() => playerState.stop();
}