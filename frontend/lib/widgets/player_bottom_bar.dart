import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:apple_music_tv/providers/music_provider.dart';

class PlayerBottomBar extends StatelessWidget {
  const PlayerBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, _) {
        final album = provider.currentAlbum;
        
        return Container(
          height: 80,
          color: const Color(0xFF1C1C1E),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              if (album != null && album.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(album.imageUrl!, width: 50, height: 50, fit: BoxFit.cover),
                )
              else
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(4)),
                  child: const Icon(Icons.music_note, color: Colors.white),
                ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(album?.title ?? 'No hay nada sonando', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text(album?.artist ?? 'Selecciona una canción', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.play_arrow, color: Colors.white, size: 30),
            ],
          ),
        );
      },
    );
  }
}
