import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:apple_music_tv/widgets/side_menu.dart';
import 'package:apple_music_tv/widgets/content_grid.dart';
import 'package:apple_music_tv/widgets/player_bottom_bar.dart';
import 'package:apple_music_tv/screens/search_screen.dart';
import 'package:apple_music_tv/services/apple_webview_player.dart';
import 'package:apple_music_tv/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:apple_music_tv/providers/music_provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedMenuIndex = 0;
  late final List<FocusNode> _menuFocusNodes;
  final AppleWebViewPlayer _player = AppleWebViewPlayer();

  static const _sectionData = [
    {'title': 'Inicio', 'subtitle': 'Tus álbumes favoritos'},
    {'title': 'Explorar', 'subtitle': 'Descubre nueva música'},
    {'title': 'Ajustes', 'subtitle': 'Configuración'},
  ];

  @override
  void initState() {
    super.initState();
    _menuFocusNodes = List.generate(3, (i) => FocusNode());
    _initApplePlayer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _menuFocusNodes[0].requestFocus());
  }

  Future<void> _initApplePlayer() async {
    try {
      final provider = context.read<MusicProvider>();
      final devToken = await ApiService().fetchDeveloperToken();
      final userToken = provider.userToken;
      
      if (userToken != null) {
        await _player.init(devToken, userToken);
        await provider.loadPersonalLibrary(
          developerToken: devToken,
          userToken: userToken,
        );
        print('✅ Apple WebView Player listo');
      }
    } catch (e) {
      print('❌ Error inicializando Apple Player: $e');
    }
  }

  Widget _buildHomeContent() {
    return Consumer<MusicProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingPersonal) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.personalError != null) {
          return Center(
            child: Text(
              'No se pudieron cargar tus datos personales.\n${provider.personalError}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ContentGrid(
                key: const ValueKey('recent-played-grid'),
                title: 'Recientes',
                subtitle: 'Tus álbumes reproducidos recientemente',
                albums: provider.recentPlayedAlbums,
                emptyMessage: 'Aún no hay álbumes recientes',
              ),
            ),
            Expanded(
              child: ContentGrid(
                key: const ValueKey('library-grid'),
                title: 'Biblioteca',
                subtitle: 'Álbumes de tu biblioteca de Apple Music',
                albums: provider.libraryAlbums,
                emptyMessage: 'Tu biblioteca no tiene álbumes todavía',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // WebView Oculto (Headless) - Solo en Android/iOS/Desktop
          if (!kIsWeb && _player.controller != null)
            Offstage(
              offstage: true,
              child: SizedBox(
                width: 1, height: 1,
                child: WebViewWidget(controller: _player.controller!),
              ),
            ),
          
          Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    SideMenu(
                      selectedIndex: _selectedMenuIndex,
                      onItemSelected: (i) => setState(() => _selectedMenuIndex = i),
                      focusNodes: _menuFocusNodes,
                    ),
                    Expanded(
                      child: _selectedMenuIndex == 1
                          ? const SearchScreen()
                          : _selectedMenuIndex == 0
                              ? _buildHomeContent()
                              : ContentGrid(
                                  key: ValueKey(_selectedMenuIndex),
                                  title: _sectionData[_selectedMenuIndex]['title']!,
                                  subtitle: _sectionData[_selectedMenuIndex]['subtitle']!,
                                ),
                    ),
                  ],
                ),
              ),
              const PlayerBottomBar(),
            ],
          ),
        ],
      ),
    );
  }
}
