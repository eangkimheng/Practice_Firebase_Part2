import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../theme/theme.dart';
import '../../../utils/async_value.dart';
import '../view_model/library_item_data.dart';
import '../view_model/library_view_model.dart';
import 'library_item_tile.dart';

class LibraryContent extends StatelessWidget {
  const LibraryContent({super.key});

  @override
  Widget build(BuildContext context) {
    final LibraryViewModel mv = context.watch<LibraryViewModel>();
    final AsyncValue<List<LibraryItemData>> asyncValue = mv.data;

    Widget content;

    switch (asyncValue.state) {
      case AsyncValueState.loading:
        content = const Center(child: CircularProgressIndicator());
        break;

      case AsyncValueState.error:
        content = Center(
          child: Text(
            'Error: ${asyncValue.error}',
            style: const TextStyle(color: Colors.red),
          ),
        );
        break;

      case AsyncValueState.success:
        final List<LibraryItemData> data = asyncValue.data!;

        content = RefreshIndicator(
          onRefresh: () async {
            await mv.fetchSong(forceFetch: true);
          },
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];

              return LibraryItemTile(
                data: item,
                isPlaying: mv.isSongPlaying(item.song),
                onTap: () => mv.start(item.song),
                onTapLike: () => mv.likeSong(item.song),
              );
            },
          ),
        );
        break;
    }

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          Text("Library", style: AppTextStyles.heading),
          const SizedBox(height: 30),
          Expanded(child: content),
        ],
      ),
    );
  }
}