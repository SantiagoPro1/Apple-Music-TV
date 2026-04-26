import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:apple_music_tv/theme/app_theme.dart';

class FocusableMenuItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onSelect;
  final FocusNode? focusNode;

  const FocusableMenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onSelect,
    this.focusNode,
  });

  @override
  State<FocusableMenuItem> createState() => _FocusableMenuItemState();
}

class _FocusableMenuItemState extends State<FocusableMenuItem> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _handleFocusChange(bool hasFocus) {
    setState(() => _isFocused = hasFocus);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.select ||
            event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.gameButtonA)) {
      widget.onSelect();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final bool isHighlighted = _isFocused || widget.isSelected;

    return Focus(
      focusNode: _focusNode,
      onFocusChange: _handleFocusChange,
      onKeyEvent: _handleKeyEvent,
      child: AnimatedContainer(
        duration: AppTheme.focusAnimationDuration,
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isHighlighted
              ? AppTheme.menuActiveBackground
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: _isFocused
              ? Border.all(color: AppTheme.focusBorder, width: 2)
              : Border.all(color: Colors.transparent, width: 2),
          boxShadow: _isFocused
              ? [
                  BoxShadow(
                    color: AppTheme.accentGlow,
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Icon(
              widget.icon,
              color: isHighlighted
                  ? AppTheme.textPrimary
                  : AppTheme.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 14),
            Text(
              widget.label,
              style: isHighlighted
                  ? AppTheme.menuItemActive
                  : AppTheme.menuItem,
            ),
          ],
        ),
      ),
    );
  }
}
