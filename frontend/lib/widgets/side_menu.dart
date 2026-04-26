import 'package:flutter/material.dart';
import 'package:apple_music_tv/theme/app_theme.dart';
import 'package:apple_music_tv/widgets/focusable_menu_item.dart';

class SideMenu extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final List<FocusNode> focusNodes;

  const SideMenu({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.focusNodes,
  });

  static const _menuItems = [
    {'icon': Icons.home_rounded, 'label': 'Inicio'},
    {'icon': Icons.explore_rounded, 'label': 'Explorar'},
    {'icon': Icons.settings_rounded, 'label': 'Ajustes'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTheme.menuWidth,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          right: BorderSide(
            color: Colors.white.withValues(alpha: 0.06),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.accent, Color(0xFFFF6B81)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                const Text('Music', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
              ],
            ),
          ),
          ...List.generate(_menuItems.length, (index) {
            return FocusableMenuItem(
              focusNode: focusNodes[index],
              icon: _menuItems[index]['icon'] as IconData,
              label: _menuItems[index]['label'] as String,
              isSelected: selectedIndex == index,
              onSelect: () => onItemSelected(index),
            );
          }),
        ],
      ),
    );
  }
}

