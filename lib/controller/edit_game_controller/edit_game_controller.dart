import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/controller/edit_game_controller/edit_game_state.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class EditGameController extends StateNotifier<EditGameState> {
  EditGameController(this.index) : super(EditGameState()) {
    loadGame();
  }

  final int index;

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

  // LOAD GAME USING INDEX
  Future<void> loadGame() async {
    try {
      final box = await Hive.openBox('gameTable');

      final List games = box.get('games', defaultValue: []);

      if (index < 0 || index >= games.length) {
        log('Invalid game index');
        return;
      }

      final game = Map<String, dynamic>.from(games[index]);

      gameNameController.text = game['gameName'] ?? '';
      standard30Controller.text = (game['standard30Price'] ?? 0).toString();
      standard60Controller.text = (game['standard60Price'] ?? 0).toString();
      extension30Controller.text = (game['extension30Price'] ?? 0).toString();
      extension60Controller.text = (game['extension60Price'] ?? 0).toString();

      state = state.copyWith(
        key: game['id'] ?? '',
        gameName: game['gameName'] ?? '',
        standard30Price: game['standard30Price'] ?? 0,
        standard60Price: game['standard60Price'] ?? 0,
        extension30Price: game['extension30Price'] ?? 0,
        extension60Price: game['extension60Price'] ?? 0,
        gameImage: game['gameImage'] ?? '',
      );

      log('Game loaded successfully');
    } catch (e) {
      log('Error loading game: $e');
    }
  }

  // UPDATE GAME IMAGE
  Future<void> updateGameImage(String imagePath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      final extension = path.extension(imagePath);

      final savedPath = path.join(
        directory.path,
        'game_image_${DateTime.now().microsecondsSinceEpoch}$extension',
      );

      await File(imagePath).copy(savedPath);

      state = state.copyWith(gameImage: savedPath);

      log('Game image saved: $savedPath');
    } catch (e) {
      log('Error saving game image: $e');
    }
  }

  // UPDATE GAME USING ID
  Future<bool> updateGame(BuildContext context, {required String key}) async {
    if (!validateGame(context)) return false;

    try {
      state = state.copyWith(isSave: true);

      final box = await Hive.openBox('gameTable');

      final List games = box.get('games', defaultValue: []);

      final gameIndex = games.indexWhere(
        (item) => item['id'].toString() == key,
      );

      if (gameIndex == -1) {
        log('Game not found');
        return false;
      }

      games[gameIndex] = {
        'id': key,
        'gameName': state.gameName.trim(),
        'standard30Price': state.standard30Price,
        'standard60Price': state.standard60Price,
        'extension30Price': state.extension30Price,
        'extension60Price': state.extension60Price,
        'gameImage': state.gameImage,
      };

      await box.put('games', games);

      log('Game updated successfully');

      return true;
    } catch (e) {
      log('Error updating game: $e');
      return false;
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
          title: const Center(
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

  @override
  void dispose() {
    gameNameController.dispose();
    standard30Controller.dispose();
    standard60Controller.dispose();
    extension30Controller.dispose();
    extension60Controller.dispose();

    log('===== edit gaming screen disposed =====');
    super.dispose();
  }
}

// FAMILY PROVIDER
final editGameProvider = StateNotifierProvider.autoDispose
    .family<EditGameController, EditGameState, int>((ref, index) {
      return EditGameController(index);
    });
