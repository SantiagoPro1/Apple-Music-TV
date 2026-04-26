class Album {
  final String id;
  final String title;
  final String artist;
  final String? imageUrl;
  final String? previewUrl;

  const Album({
    required this.id,
    required this.title,
    required this.artist,
    this.imageUrl,
    this.previewUrl,
  });
}

