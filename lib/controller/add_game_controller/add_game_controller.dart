import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/controller/add_game_controller/add_game_state.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class GameController extends StateNotifier<GameState> {
  GameController() : super(GameState());

  final TextEditingController gameNameController = TextEditingController();

  final TextEditingController standard30Controller = TextEditingController();

  final TextEditingController standard60Controller = TextEditingController();

  final TextEditingController extension30Controller = TextEditingController();

  final TextEditingController extension60Controller = TextEditingController();
  void updateState({
    String? gameName,
    String? gameImage,
    String? standard30,
    String? standard60,
    String? extension30,
    String? extension60,
  }) {
    state = state.copyWith(
      gameName: gameName,
      gameImage: gameImage,
      standard30Price: standard30 != null
          ? int.tryParse(standard30) ?? 0
          : null,
      standard60Price: standard60 != null
          ? int.tryParse(standard60) ?? 0
          : null,
      extension30Price: extension30 != null
          ? int.tryParse(extension30) ?? 0
          : null,
      extension60Price: extension60 != null
          ? int.tryParse(extension60) ?? 0
          : null,
    );
  }

  Future<void> updateGameImage(String imagePath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      final extension = path.extension(imagePath);

      final savedPath = path.join(directory.path, 'game_image$extension');

      final imageFile = File(imagePath);

      // Copy image to permanent app storage
      await imageFile.copy(savedPath);

      // Update state
      state = state.copyWith(gameImage: imagePath);

      // Save permanent path

      log('game image saved: $savedPath');
    } catch (e) {
      log('Error saving game image: $e');
    }
  }

  void clearState() {
    gameNameController.clear();
    standard30Controller.clear();
    standard60Controller.clear();
    extension30Controller.clear();
    extension60Controller.clear();

    state = GameState();
  }

  Future<void> saveGame(BuildContext context) async {
    if (!validateGame(context)) return;

    state = state.copyWith(isSave: true);
    try {
      log('========== GAME DETAILS ==========');
      log('gameName : ${state.gameName}');
      log('gameImage : ${state.gameImage}');
      log('standard30Price : ${state.standard30Price}');
      log('standard60Price : ${state.standard60Price}');
      log('extension30Price : ${state.extension30Price}');
      log('extension60Price : ${state.extension60Price}');
      log('isSave : ${state.isSave}');
      log('==================================');
      await addGameToHive();
    } catch (e) {
      log(e.toString());
    } finally {
      state = state.copyWith(isSave: false);
    }
  }

  bool validateGame(BuildContext context) {
    String message = '';

    if (state.gameName.trim().isEmpty) {
      message = 'Please enter Game name';
    } else if (state.standard30Price <= 0) {
      message = 'Please enter Standard 30 price';
    } else if (state.standard60Price <= 0) {
      message = 'Please enter Standard 60 price';
    } else if (state.extension30Price <= 0) {
      message = 'Please enter Extension 30 price';
    } else if (state.extension60Price <= 0) {
      message = 'Please enter Extension 60 price';
    }

    if (message.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Center(
            child: Text(
              'Required Fields',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      return false;
    }

    return true;
  }

  Future<void> addGameToHive() async {
    final box = await Hive.openBox('gameTable');

    List games = box.get('games', defaultValue: []);

    games.add(
      HiveGameModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        gameName: state.gameName,
        standard30Price: state.standard30Price,
        standard60Price: state.standard60Price,
        extension30Price: state.extension30Price,
        extension60Price: state.extension60Price,
        gameImage: state.gameImage,
      ).toMap(),
    );

    await box.put('games', games);

    log('Game added successfully');
    clearState();
  }

  // Delete games
  Future<void> deleteGame(int index) async {
    final box = await Hive.openBox('gameTable');

    List games = box.get('games', defaultValue: []);

    if (index < 0 || index >= games.length) {
      return;
    }

    games.removeAt(index);

    await box.put('games', games);

    log('Game deleted successfully');
  }

  @override
  void dispose() {
    log("===== add gaming screen disposed =====");
    super.dispose();
  }
}

final gameProvider =
    StateNotifierProvider.autoDispose<GameController, GameState>((ref) {
      return GameController();
    });
