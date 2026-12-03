import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/controller/edit_customer_controller/edit_customer_state.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class EditCustomerController extends StateNotifier<EditCustomerState> {
  EditCustomerController(GameDailyModel game) : super(EditCustomerState()) {
    customerNameController.text = game.customerName;
    customerPhoneController.text = game.phoneNumber.toString();

    state = state.copyWith(
      customerName: game.customerName,
      customerPhone: game.phoneNumber,
      gameName: game.gameName,
      standardTime: game.standardTime,
      standardPrice: game.standardAmount,
      extensionTime: game.extensionTime,
      extensionPrice: game.extensionAmount,
      startTime: game.startingTime,
    );

    getMenuData(game);
  }

  final TextEditingController customerNameController = TextEditingController();

  final TextEditingController customerPhoneController = TextEditingController();

  // Current time in 12-hour format
  void getCurrentTime() {
    final now = DateTime.now();

    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';

    state = state.copyWith(
      startTime: '${hour.toString().padLeft(2, '0')}:$minute $period',
    );
  }

  Future<void> getMenuData(GameDailyModel game) async {
    await getGames(game);
    await getSnacks(game);
  }

  Future<void> getSnacks(GameDailyModel game) async {
    try {
      final box = await Hive.openBox('snackTable');

      final List snacks = box.get('snacks', defaultValue: []);

      final snackList = snacks.map((item) {
        final snack = HiveSnackModel.fromMap(Map<dynamic, dynamic>.from(item));

        int bookedCount = 0;

        for (final savedSnack in game.snackList) {
          if (savedSnack.id == snack.id) {
            bookedCount = savedSnack.bookedCount;
            break;
          }
        }

        return SnackSelectionModel(
          id: snack.id,
          snackname: snack.snackname,
          snackPrice: snack.snackPrice,
          snackPhoto: snack.snackPhoto,
          bookedCount: bookedCount,
        );
      }).toList();

      state = state.copyWith(snackList: snackList);
    } catch (e) {
      log('Error getting snacks: $e');
    }
  }

  Future<void> getGames(GameDailyModel game) async {
    final box = await Hive.openBox('gameTable');

    List games = box.get('games', defaultValue: []);

    final gameList = games.map((item) {
      return HiveGameModel.fromMap(item);
    }).toList();

    final selected = gameList
        .where((item) => item.gameName == game.gameName)
        .toList();

    state = state.copyWith(gameList: gameList, selectedGame: selected);
  }

  void updateCustomerName(String value) {
    state = state.copyWith(customerName: value);
  }

  void updateCustomerPhone(String value) {
    state = state.copyWith(customerPhone: int.tryParse(value) ?? 0);
  }

  // Game details
  void updateState({
    String? gameName,
    String? standardTime,
    int? standardPrice,
    String? extensionTime,
    int? extensionPrice,
    bool? isDropdownOpen,
    List<HiveGameModel>? selectedGame,
  }) {
    state = state.copyWith(
      isDropdownOpen: isDropdownOpen,
      gameName: gameName,
      standardTime: standardTime,
      standardPrice: standardPrice,
      extensionTime: extensionTime,
      extensionPrice: extensionPrice,
      selectedGame: selectedGame,
    );
  }

  void setInstantTime() {
    final formattedTime = DateFormat('HH:mm').format(DateTime.now());
    state = state.copyWith(startTime: formattedTime, timeType: 'instant');
  }

  void setCustomTime(String time) {
    state = state.copyWith(startTime: time, timeType: 'custom');
  }

  //increment snacks count
  void incrementSnack(int index) {
    final snacks = List<SnackSelectionModel>.from(state.snackList);

    if (index < 0 || index >= snacks.length) return;

    final snack = snacks[index];

    snacks[index] = SnackSelectionModel(
      id: snack.id,
      snackname: snack.snackname,
      snackPrice: snack.snackPrice,
      snackPhoto: snack.snackPhoto,
      bookedCount: snack.bookedCount + 1,
    );

    state = state.copyWith(snackList: snacks);
  }

  //decrement snack count
  void decrementSnack(int index) {
    final snacks = List<SnackSelectionModel>.from(state.snackList);

    if (index < 0 || index >= snacks.length) return;

    final snack = snacks[index];

    if (snack.bookedCount <= 0) return;

    snacks[index] = SnackSelectionModel(
      id: snack.id,
      snackname: snack.snackname,
      snackPrice: snack.snackPrice,
      snackPhoto: snack.snackPhoto,
      bookedCount: snack.bookedCount - 1,
    );

    state = state.copyWith(snackList: snacks);
  }

  //update game to daily list
  Future<bool> updateGameDaily({
    required String id,
    required BuildContext context,
  }) async {
    try {
      if (state.customerName.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Customer name is required.')),
        );
        return false;
      }

      if (state.gameName.trim().isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please select a game.')));
        return false;
      }

      if (state.standardTime.isEmpty || state.standardPrice <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select standard time and price.'),
          ),
        );
        return false;
      }

      state = state.copyWith(isCustomerUpdate: true);

      final box = await Hive.openBox('gameDailyTable');

      List games = box.get('gameDaily', defaultValue: []);

      final index = games.indexWhere((item) => item['id'] == id);

      if (index == -1) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Session not found.')));
        return false;
      }

      final game = GameDailyModel(
        id: id,
        gameName: state.gameName,
        customerName: state.customerName,
        phoneNumber: state.customerPhone,
        standardTime: state.standardTime,
        standardAmount: state.standardPrice,
        extensionTime: state.extensionTime,
        extensionAmount: state.extensionPrice,
        startingTime: state.startTime,
        gameImage: state.selectedGame.isNotEmpty
            ? state.selectedGame.first.gameImage
            : '',
        snackList: state.snackList
            .where((snack) => snack.bookedCount > 0)
            .toList(),
      );

      games[index] = game.toMap();

      await box.put('gameDaily', games);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer updated successfully.')),
      );

      return true;
    } catch (e) {
      log('Update customer error: $e');
      return false;
    } finally {
      state = state.copyWith(isCustomerUpdate: false);
    }
  }

  // Update customer save status
  void updateCustomerSave(bool value) {
    state = state.copyWith(isCustomerUpdate: value);
  }

  @override
  void dispose() {
    log("===== edit customer screen disposed =====");
    super.dispose();
  }
}

final editCustomerProvider = StateNotifierProvider.autoDispose
    .family<EditCustomerController, EditCustomerState, GameDailyModel>(
      (ref, game) => EditCustomerController(game),
    );
