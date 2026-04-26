import 'package:flutter/material.dart';
import 'package:apple_music_tv/services/api_service.dart';
import 'package:apple_music_tv/models/album.dart';

class MusicProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Album> _albums = [];
  bool _isLoading = false;
  String? _error;
  Album? _currentAlbum; 
  String? _userToken; // Token de usuario de Apple Music

  List<Album> get albums => _albums;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Album? get currentAlbum => _currentAlbum;
  String? get userToken => _userToken;

  void setUserToken(String token) {
    _userToken = token;
    notifyListeners();
  }

  void setCurrentAlbum(Album album) {
    _currentAlbum = album;
    notifyListeners();
  }

  MusicProvider() { _init(); }

  Future<void> _init() async {
    await loadAlbums();
  }

  Future<void> loadAlbums({String query = 'Rock'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _albums = await _apiService.fetchAlbums(query);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchAlbums(String query) async {
    await loadAlbums(query: query);
  }
}
