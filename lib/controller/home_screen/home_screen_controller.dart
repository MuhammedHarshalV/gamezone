import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:hive/hive.dart';

import 'package:gamezone/controller/home_screen/home_screen_state.dart';

class HomeController extends StateNotifier<HomeState> {
  HomeController() : super(const HomeState()) {
    fetchGames();
  }

  // GET CUSTOMER GAME LIST
  Future<void> fetchGames() async {
    try {
      final box = await Hive.openBox('gameDailyTable');

      final List games = box.get('gameDaily', defaultValue: []);
      for (int i = 0; i < games.length; i++) {
        log('---------- Game $i ----------');

        final Map game = Map.from(games[i]);

        game.forEach((key, value) {
          log('$key : $value');
        });
      }

      final gameList = games.map((game) {
        return GameDailyModel.fromMap(game);
      }).toList();

      state = state.copyWith(gameList: gameList.reversed.toList());
    } catch (e) {
      debugPrint('Fetch game list error: $e');
    }
  }

  // DELETE CUSTOMER GAME
  Future<void> deleteGame(String id) async {
    try {
      final box = await Hive.openBox('gameDailyTable');

      final List games = box.get('gameDaily', defaultValue: []);

      games.removeWhere((game) => game['id'] == id);

      await box.put('gameDaily', games);

      // Refresh UI
      await fetchGames();
    } catch (e) {
      debugPrint('Delete game error: $e');
    }
  }
}

final homeProvider = StateNotifierProvider<HomeController, HomeState>(
  (ref) => HomeController(),
);
