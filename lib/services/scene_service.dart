import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../models/scene_model.dart';

class SceneService {
  static final SceneService _instance = SceneService._internal();
  factory SceneService() => _instance;
  SceneService._internal();

  List<Scene> _scenes = [];
  final Random _random = Random();

  // Load scenes from JSON
  Future<void> loadScenes() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/scenes_data.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> scenesJson = jsonData['scenes'] as List<dynamic>;

      _scenes = scenesJson
          .map((json) => Scene.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading scenes: $e');
      // Fallback to empty list or throw error
      _scenes = [];
    }
  }

  // Get a random scene
  Scene getRandomScene() {
    if (_scenes.isEmpty) {
      throw Exception('No scenes available. Did you call loadScenes()?');
    }
    return _scenes[_random.nextInt(_scenes.length)];
  }

  // Get all scenes
  List<Scene> getAllScenes() => List.unmodifiable(_scenes);

  // Get favorites
  List<Scene> getFavoriteScenes() {
    return _scenes.where((scene) => scene.isFavorite).toList();
  }

  // Toggle favorite status
  Future<void> toggleFavorite(String sceneId) async {
    final index = _scenes.indexWhere((scene) => scene.id == sceneId);
    if (index != -1) {
      _scenes[index] = _scenes[index].copyWith(
        isFavorite: !_scenes[index].isFavorite,
      );

      // TODO: When you add user accounts, save this to backend/local storage here
      // For now, favorites are only saved during the app session
      // await _saveFavoritesToStorage();
    }
  }

  // Get scene by ID
  Scene? getSceneById(String id) {
    try {
      return _scenes.firstWhere((scene) => scene.id == id);
    } catch (e) {
      return null;
    }
  }

  // Future: Load user's favorite preferences from storage/backend
  // Future<void> _loadUserFavorites() async {
  //   // Load from SharedPreferences, Firebase, etc.
  // }

  // Future: Save user's favorite preferences to storage/backend
  // Future<void> _saveFavoritesToStorage() async {
  //   // Save to SharedPreferences, Firebase, etc.
  // }
}
