import 'package:flutter/material.dart';
import 'package:apple_music_tv/services/api_service.dart';
import 'package:apple_music_tv/models/album.dart';

class MusicProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Album> _albums = [];
  List<Album> _recentPlayedAlbums = [];
  List<Album> _libraryAlbums = [];
  bool _isLoading = false;
  bool _isLoadingPersonal = false;
  String? _error;
  String? _personalError;
  Album? _currentAlbum; 
  String? _userToken; // Token de usuario de Apple Music

  List<Album> get albums => _albums;
  List<Album> get recentPlayedAlbums => _recentPlayedAlbums;
  List<Album> get libraryAlbums => _libraryAlbums;
  bool get isLoading => _isLoading;
  bool get isLoadingPersonal => _isLoadingPersonal;
  String? get error => _error;
  String? get personalError => _personalError;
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

  Future<void> loadPersonalLibrary({
    required String developerToken,
    required String userToken,
  }) async {
    _isLoadingPersonal = true;
    _personalError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.fetchRecentPlayedAlbums(
          developerToken: developerToken,
          userToken: userToken,
        ),
        _apiService.fetchLibraryAlbums(
          developerToken: developerToken,
          userToken: userToken,
        ),
      ]);

      _recentPlayedAlbums = results[0];
      _libraryAlbums = results[1];
    } catch (e) {
      _personalError = e.toString();
    } finally {
      _isLoadingPersonal = false;
      notifyListeners();
    }
  }
}
