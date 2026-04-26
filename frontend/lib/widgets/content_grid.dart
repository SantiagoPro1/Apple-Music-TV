import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:apple_music_tv/providers/music_provider.dart';
import 'package:apple_music_tv/models/album.dart';
import 'package:apple_music_tv/widgets/album_card.dart';
import 'package:apple_music_tv/services/apple_webview_player.dart';

class ContentGrid extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Album>? albums;
  final bool? isLoading;
  final String emptyMessage;
  final void Function(Album album)? onSelectAlbum;

  const ContentGrid({
    super.key,
    required this.title,
    required this.subtitle,
    this.albums,
    this.isLoading,
    this.emptyMessage = 'No hay contenido para mostrar',
    this.onSelectAlbum,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, _) {
        final resolvedLoading = isLoading ?? provider.isLoading;
        final resolvedAlbums = albums ?? provider.albums;

        if (resolvedLoading) return const Center(child: CircularProgressIndicator());
        if (resolvedAlbums.isEmpty) {
          return Center(
            child: Text(
              emptyMessage,
              style: const TextStyle(color: Colors.white70, fontSize: 20),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: resolvedAlbums.length,
                itemBuilder: (context, i) {
                  final album = resolvedAlbums[i];
                  return AlbumCard(
                    album: album,
                    index: i,
                    onSelect: () {
                      provider.setCurrentAlbum(album);
                      if (onSelectAlbum != null) {
                        onSelectAlbum!(album);
                      } else {
                        AppleWebViewPlayer().play(album.id);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
