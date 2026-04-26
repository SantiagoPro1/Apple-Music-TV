import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/music_provider.dart';
import '../theme/app_theme.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _sessionId;
  Timer? _pollingTimer;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _startAuthFlow();
  }

  Future<void> _startAuthFlow() async {
    try {
      final id = await _apiService.requestSession();
      setState(() => _sessionId = id);
      _startPolling(id);
    } catch (e) {
      print('Error iniciando auth: $e');
    }
  }

  void _startPolling(String uuid) {
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final result = await _apiService.checkSessionStatus(uuid);
        if (result['status'] == 'authorized' && result['userToken'] != null) {
          timer.cancel();
          if (mounted) {
            context.read<MusicProvider>().setUserToken(result['userToken']);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MainScreen()),
            );
          }
        }
      } catch (e) {
        print('Error en polling: $e');
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Usamos la IP local para el QR
    final loginUrl = 'http://192.168.1.23:3001/login?session=$_sessionId';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: _sessionId == null
            ? const CircularProgressIndicator(color: AppTheme.accent)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Conecta tu Apple Music',
                    style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Escanea este código con tu celular para iniciar sesión',
                    style: TextStyle(color: Colors.grey, fontSize: 20),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: QrImageView(
                      data: loginUrl,
                      version: QrVersions.auto,
                      size: 300.0,
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Esperando autorización...',
                    style: TextStyle(color: AppTheme.accent, fontSize: 18),
                  ),
                ],
              ),
      ),
    );
  }
}
