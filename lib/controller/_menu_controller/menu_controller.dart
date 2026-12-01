import 'dart:developer';

import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/controller/_menu_controller/menu_state.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';
import 'package:hive/hive.dart';

class MenuController extends StateNotifier<MenuState> {
  MenuController() : super(MenuState()) {
    getMenuData();
  }

  Future<void> getMenuData() async {
    await getSnacks();
    await getGames();
  }

  Future<void> getSnacks() async {
    try {
      final box = await Hive.openBox('snackTable');

      final List snacks = box.get('snacks', defaultValue: []);

      final snackList = snacks.map((item) {
        return HiveSnackModel.fromMap(Map<dynamic, dynamic>.from(item));
      }).toList();

      state = state.copyWith(snackList: snackList);
    } catch (e) {
      log('Error getting snacks: $e');
    }
  }

  Future<void> getGames() async {
    final box = await Hive.openBox('gameTable');

    List games = box.get('games', defaultValue: []);

    final gameList = games.map((item) {
      return HiveGameModel.fromMap(item);
    }).toList();

    state = state.copyWith(gameList: gameList);
  }

  void updateState({int? gameORsnack}) {
    state = state.copyWith(gameORsnack: gameORsnack);
  }

  @override
  void dispose() {
    log("===== menu screen controller disposed =====");
    super.dispose();
  }
}

final menuProvider =
    StateNotifierProvider.autoDispose<MenuController, MenuState>((ref) {
      return MenuController();
    });
