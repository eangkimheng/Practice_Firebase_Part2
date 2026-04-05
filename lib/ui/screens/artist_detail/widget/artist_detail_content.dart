import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../model/artist/artist.dart';
import '../../../../model/comment/comment.dart';
import '../../../../model/songs/song.dart';
import '../../../theme/theme.dart';
import '../../../utils/async_value.dart';
import '../view_model/artist_detail_view_model.dart';
import 'comment_tile.dart';

class ArtistDetailContent extends StatefulWidget {
  const ArtistDetailContent({super.key});

  @override
  State<ArtistDetailContent> createState() => _ArtistDetailContentState();
}

class _ArtistDetailContentState extends State<ArtistDetailContent> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ArtistDetailViewModel>();

    if (vm.artistValue.state == AsyncValueState.loading ||
        vm.songsValue.state == AsyncValueState.loading ||
        vm.commentsValue.state == AsyncValueState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.artistValue.state == AsyncValueState.error ||
        vm.songsValue.state == AsyncValueState.error ||
        vm.commentsValue.state == AsyncValueState.error) {
      return Center(
        child: Text(
          'Error: ${vm.commentsValue.error ?? vm.songsValue.error ?? vm.artistValue.error}',
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    final Artist artist = vm.artistValue.data!;
    final List<Song> songs = vm.songsValue.data!;
    final List<Comment> comments = vm.commentsValue.data!;

    return Scaffold(
      appBar: AppBar(
        title: Text(artist.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundImage: NetworkImage(artist.imageUrl.toString()),
            ),
            const SizedBox(height: 12),
            Text(artist.name, style: AppTextStyles.title),
            Text("Genre: ${artist.genre}"),
            const SizedBox(height: 20),

            Align(
              alignment: Alignment.centerLeft,
              child: Text("Songs", style: AppTextStyles.title),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: songs.isEmpty
                  ? const Center(child: Text("No songs yet"))
                  : ListView.builder(
                      itemCount: songs.length,
                      itemBuilder: (context, index) {
                        final song = songs[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundImage:
                                  NetworkImage(song.imageUrl.toString()),
                            ),
                            title: Text(song.title),
                            subtitle: Text(
                              "${song.duration.inMinutes} mins • ${song.likes} likes",
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerLeft,
              child: Text("Comments", style: AppTextStyles.title),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: comments.isEmpty
                  ? const Center(child: Text("No comments yet"))
                  : ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        return CommentTile(comment: comments[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                decoration: const InputDecoration(
                  hintText: "Write a comment",
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () async {
                final text = _commentController.text;

                if (text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Comment cannot be empty"),
                    ),
                  );
                  return;
                }

                await vm.addComment(text);
                _commentController.clear();

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Comment added"),
                    ),
                  );
                }
              },
              child: const Text("Post"),
            ),
          ],
        ),
      ),
    );
  }
}