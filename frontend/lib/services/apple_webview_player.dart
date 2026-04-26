import 'dart:convert';
import 'dart:js' as js;
import 'package:flutter/foundation.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AppleWebViewPlayer {
  static final AppleWebViewPlayer _instance = AppleWebViewPlayer._internal();
  WebViewController? controller;
  bool _isInitialized = false;

  factory AppleWebViewPlayer() {
    return _instance;
  }

  AppleWebViewPlayer._internal() {
    // Si estamos en Web, NO creamos el WebViewController (evita el error rojo)
    if (!kIsWeb) {
      controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..addJavaScriptChannel(
          'FlutterAudioChannel',
          onMessageReceived: (JavaScriptMessage message) {
            final data = jsonDecode(message.message);
            print('Mensaje desde MusicKit: $data');
          },
        );

      final platformController = controller!.platform;
      if (platformController is AndroidWebViewController) {
        platformController.setMediaPlaybackRequiresUserGesture(false);
      }
    }
  }

  Future<void> init(String devToken, String userToken) async {
    if (_isInitialized) return;

    if (kIsWeb) {
      js.context.callMethod('initAppleMusic', [devToken, userToken]);
      _isInitialized = true;
      return;
    }

    if (controller == null) return;

    final html =
        '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="utf-8">
        <script src="https://js-cdn.music.apple.com/musickit/v3/musickit.js"></script>
      </head>
      <body>
        <script>
          let playerReady = false;

          async function initPlayer(devToken, usrToken) {
            if (!devToken || !usrToken) {
              console.error('Faltan tokens para iniciar MusicKit');
              return;
            }

            await MusicKit.configure({
              developerToken: devToken,
              musicUserToken: usrToken,
              app: { name: 'Apple Music TV', build: '1.0.0' }
            });

            const music = MusicKit.getInstance();
            // Evita prompts de login en TV/webview reutilizando el token del QR.
            if (usrToken) {
              music.musicUserToken = usrToken;
            }

            music.addEventListener(MusicKit.Events.playbackStateDidChange, (event) => {
              FlutterAudioChannel.postMessage(JSON.stringify({
                type: 'state',
                value: event.state
              }));
            });

            playerReady = true;
            console.log('MusicKit Player inicializado');
          }

          document.addEventListener('musickitloaded', async () => {
            try {
              await initPlayer('$devToken', '$userToken');
            } catch (err) {
              console.error('Error init MusicKit:', err);
            }
          });

          async function playTrack(id) {
            if (!playerReady) {
              console.warn('Player aún no inicializado; se ignora playTrack');
              return;
            }
            const music = MusicKit.getInstance();
            await music.setQueue({ song: id });
            await music.play();
          }

          function pause() { MusicKit.getInstance().pause(); }
          function resume() { MusicKit.getInstance().play(); }
        </script>
      </body>
      </html>
    ''';

    await controller?.loadHtmlString(html);
    _isInitialized = true;
  }

  Future<void> play(String trackId) async {
    if (kIsWeb) {
      js.context.callMethod('playAppleTrack', [trackId]);
    } else {
      await controller?.runJavaScript('playTrack("$trackId")');
    }
  }

  Future<void> pause() async {
    if (kIsWeb) {
      js.context.callMethod('pauseAppleMusic');
    } else {
      await controller?.runJavaScript('pause()');
    }
  }

  Future<void> resume() async {
    if (kIsWeb) {
      js.context.callMethod('resumeAppleMusic');
    } else {
      await controller?.runJavaScript('resume()');
    }
  }
}
