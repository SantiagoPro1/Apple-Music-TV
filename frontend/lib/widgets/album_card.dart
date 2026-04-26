import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:apple_music_tv/models/album.dart';
import 'package:apple_music_tv/theme/app_theme.dart';

class AlbumCard extends StatefulWidget {
  final Album album;
  final int index;
  final VoidCallback? onSelect;
  final FocusNode? focusNode;

  const AlbumCard({
    super.key,
    required this.album,
    required this.index,
    this.onSelect,
    this.focusNode,
  });

  @override
  State<AlbumCard> createState() => _AlbumCardState();
}

class _AlbumCardState extends State<AlbumCard> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange(bool hasFocus) => setState(() => _isFocused = hasFocus);

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.select ||
            event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      widget.onSelect?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Color get _placeholderColor => AppTheme.coverColors[widget.index % AppTheme.coverColors.length];

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      onFocusChange: _handleFocusChange,
      onKeyEvent: _handleKeyEvent,
      child: AnimatedScale(
        scale: _isFocused ? AppTheme.focusScaleFactor : 1.0,
        duration: AppTheme.focusAnimationDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: AppTheme.focusAnimationDuration,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            border: _isFocused
                ? Border.all(color: AppTheme.focusBorder, width: 2.5)
                : Border.all(color: Colors.transparent, width: 2.5),
            boxShadow: _isFocused
                ? [BoxShadow(color: AppTheme.accentGlow, blurRadius: 20, spreadRadius: 2)]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _placeholderColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(AppTheme.cardBorderRadius),
                      topRight: Radius.circular(AppTheme.cardBorderRadius),
                    ),
                  ),
                  child: widget.album.imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(AppTheme.cardBorderRadius),
                            topRight: Radius.circular(AppTheme.cardBorderRadius),
                          ),
                          child: Image.network(
                            widget.album.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(child: Icon(Icons.music_note, size: 48, color: Colors.white)),
                          ),
                        )
                      : const Center(child: Icon(Icons.music_note, size: 48, color: Colors.white)),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(widget.album.title, style: AppTheme.albumTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(widget.album.artist, style: AppTheme.albumArtist, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

