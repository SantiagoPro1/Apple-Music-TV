import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/album.dart';

class ApiService {
  // IP Local detectada: 192.168.1.23
  static const String hostIp = '192.168.1.23';
  static const String baseUrl = kIsWeb ? 'http://localhost:3001/api' : 'http://\${hostIp}:3001/api';

  // 1. Pedir nueva sesión de Auth
  Future<String> requestSession() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/auth/session'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['sessionId'];
      }
      throw Exception('Error al crear sesión');
    } catch (e) {
      rethrow;
    }
  }

  // 2. Revisar estado de la sesión (Polling)
  Future<Map<String, dynamic>> checkSessionStatus(String uuid) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/auth/status?session=$uuid'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      final body = response.body.isNotEmpty ? json.decode(response.body) : null;
      final message = body is Map<String, dynamic> ? body['message'] : null;
      throw Exception(
        'Error al consultar estado (HTTP ${response.statusCode})'
        '${message != null ? ': $message' : ''}',
      );
    } catch (e) {
      rethrow;
    }
  }

  // 3. Obtener Developer Token del Scraper
  Future<String> fetchDeveloperToken() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/auth/developer-token'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['token'];
      }
      throw Exception('Error al obtener Dev Token');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Album>> fetchAlbums(String query) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/search?q=$query'));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        final List<dynamic> data = body['data'];
        
        return data.map((item) => Album(
          id: item['id'],
          title: item['title'],
          artist: item['artist'],
          imageUrl: item['imageUrl'],
          previewUrl: item['previewUrl'],
        )).toList();
      } else {
        throw Exception('Error al cargar álbumes');
      }
    } catch (e) {
      print('Error en ApiService: $e');
      rethrow;
    }
  }

  Future<List<Album>> fetchRecentPlayedAlbums({
    required String developerToken,
    required String userToken,
  }) async {
    return _fetchPersonalAlbums(
      endpoint: '/me/recent/played/albums',
      developerToken: developerToken,
      userToken: userToken,
    );
  }

  Future<List<Album>> fetchLibraryAlbums({
    required String developerToken,
    required String userToken,
  }) async {
    return _fetchPersonalAlbums(
      endpoint: '/me/library/albums',
      developerToken: developerToken,
      userToken: userToken,
    );
  }

  Future<List<Album>> _fetchPersonalAlbums({
    required String endpoint,
    required String developerToken,
    required String userToken,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'x-developer-token': developerToken,
          'x-user-token': userToken,
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        final List<dynamic> data = body['data'] ?? [];

        return data
            .map(
              (item) => Album(
                id: item['id'] ?? '',
                title: item['title'] ?? 'Album',
                artist: item['artist'] ?? 'Artista desconocido',
                imageUrl: item['imageUrl'],
                previewUrl: item['previewUrl'],
              ),
            )
            .toList();
      }
      String errorMessage = 'Error al cargar datos personales de Apple Music';
      try {
        final body = json.decode(response.body);
        if (body is Map<String, dynamic> && body['message'] is String) {
          errorMessage = body['message'] as String;
        }
        final detail = body['detail'];
        if (detail is Map<String, dynamic> &&
            detail['errors'] is List &&
            (detail['errors'] as List).isNotEmpty) {
          final firstError = (detail['errors'] as List).first;
          if (firstError is Map<String, dynamic>) {
            final title = firstError['title'];
            final code = firstError['code'];
            errorMessage =
                'Apple Music respondió ${response.statusCode}'
                '${code != null ? ' ($code)' : ''}'
                '${title != null ? ': $title' : ''}';
          }
        }
      } catch (_) {
        // Ignore JSON parse errors and keep default message.
      }
      throw Exception(errorMessage);
    } catch (e) {
      print('Error en _fetchPersonalAlbums: $e');
      rethrow;
    }
  }

  // Método legacy para no romper el provider de inmediato
  Future<List<Album>> fetchMockAlbums() => fetchAlbums('Rock');
}
