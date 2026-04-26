import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:apple_music_tv/providers/music_provider.dart';
import 'package:apple_music_tv/widgets/album_card.dart';
import 'package:apple_music_tv/services/apple_webview_player.dart';

class ContentGrid extends StatelessWidget {
  final String title;
  final String subtitle;
  const ContentGrid({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, 
            crossAxisSpacing: 20, 
            mainAxisSpacing: 20
          ),
          itemCount: provider.albums.length,
          itemBuilder: (context, i) {
            final album = provider.albums[i];
            return AlbumCard(
              album: album, 
              index: i,
              onSelect: () {
                provider.setCurrentAlbum(album);
                // Ahora siempre usamos AppleWebViewPlayer, que ya es inteligente para Web
                AppleWebViewPlayer().play(album.id);
              },
            );
          },
        );
      },
    );
  }
}
