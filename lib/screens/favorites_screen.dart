import 'package:flutter/material.dart';

import '../services/scene_service.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = SceneService().getFavoriteScenes();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Places')),
      body: favorites.isEmpty
          ? const Center(child: Text('No favorites yet'))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final scene = favorites[index];
                return ListTile(
                  leading: Image.asset(
                    scene.imagePath,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                  title: Text(scene.title),
                  subtitle: Text(scene.description),
                  onTap: () {
                    // Navigate to this specific scene
                  },
                );
              },
            ),
    );
  }
}
