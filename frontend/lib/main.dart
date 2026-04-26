import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:apple_music_tv/theme/app_theme.dart';
import 'package:apple_music_tv/screens/login_screen.dart';
import 'package:apple_music_tv/providers/music_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Forzar modo landscape y pantalla completa (ideal para TV)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const AppleMusicTVApp());
}

class AppleMusicTVApp extends StatelessWidget {
  const AppleMusicTVApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => MusicProvider())],
      child: MaterialApp(
        title: 'Apple Music TV',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,

        shortcuts: <ShortcutActivator, Intent>{
          ...WidgetsApp.defaultShortcuts,
          const SingleActivator(LogicalKeyboardKey.arrowUp):
              const DirectionalFocusIntent(TraversalDirection.up),
          const SingleActivator(LogicalKeyboardKey.arrowDown):
              const DirectionalFocusIntent(TraversalDirection.down),
          const SingleActivator(LogicalKeyboardKey.arrowLeft):
              const DirectionalFocusIntent(TraversalDirection.left),
          const SingleActivator(LogicalKeyboardKey.arrowRight):
              const DirectionalFocusIntent(TraversalDirection.right),
          const SingleActivator(LogicalKeyboardKey.enter):
              const ActivateIntent(),
          const SingleActivator(LogicalKeyboardKey.space):
              const ActivateIntent(),
          const SingleActivator(LogicalKeyboardKey.select):
              const ActivateIntent(),
        },

        home: const LoginScreen(),
      ),
    );
  }
}
