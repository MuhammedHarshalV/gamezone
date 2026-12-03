import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'add_customer_state.dart';

class AddCustomerController extends StateNotifier<AddCustomerState> {
  AddCustomerController() : super(AddCustomerState()) {
    getCurrentTime();
    getMenuData();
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

  Future<void> getMenuData() async {
    await getSnacks();
    await getGames();
  }

  Future<void> getSnacks() async {
    try {
      final box = await Hive.openBox('snackTable');

      final List snacks = box.get('snacks', defaultValue: []);

      final snackList = snacks.map((item) {
        final snack = HiveSnackModel.fromMap(Map<dynamic, dynamic>.from(item));

        return SnackSelectionModel(
          id: snack.id,
          snackname: snack.snackname,
          snackPrice: snack.snackPrice,
          snackPhoto: snack.snackPhoto,
          bookedCount: 0,
        );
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
    final parsedTime = DateFormat('HH:mm').parse(state.startTime);
    final displayTime = DateFormat('hh:mm a').format(parsedTime);
    state = state.copyWith(startTime: displayTime, timeType: 'instant');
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

  //save game to daily list
  Future<bool> saveCustomer({required BuildContext context}) async {
    try {
      String? errorMessage;

      if (state.customerName.trim().isEmpty) {
        errorMessage = 'Customer name is required.';
      } else if (state.gameName.trim().isEmpty) {
        errorMessage = 'Please select a game.';
      } else if (state.standardTime.trim().isEmpty) {
        errorMessage = 'Please select standard time.';
      } else if (state.standardPrice <= 0) {
        errorMessage = 'Standard price is required.';
      } else if (state.startTime.trim().isEmpty) {
        errorMessage = 'Please select starting time.';
      }

      if (errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
        return false;
      }

      state = state.copyWith(isCustomerSave: true);
      final game = GameDailyModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        gameName: state.gameName,
        customerName: state.customerName,
        phoneNumber: state.customerPhone,
        standardTime: state.standardTime,
        standardAmount: state.standardPrice,
        extensionTime: state.extensionTime,
        extensionAmount: state.extensionPrice,
        startingTime: state.startTime,
        snackList: state.snackList
            .where((snack) => snack.bookedCount > 0)
            .map(
              (snack) => SnackSelectionModel(
                id: snack.id,
                snackname: snack.snackname,
                snackPrice: snack.snackPrice,
                snackPhoto: snack.snackPhoto,
                bookedCount: snack.bookedCount,
              ),
            )
            .toList(),
      );

      await saveGameDaily(game);
      // Saved Hive key and value logs
      log('========== GAME DAILY SAVED ==========');
      log('Saved Value: ${game.toMap()}');
      log('======================================');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Customer saved successfully.')));
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    } finally {
      state = state.copyWith(isCustomerSave: false);
    }
  }

  Future<void> saveGameDaily(GameDailyModel game) async {
    final box = await Hive.openBox('gameDailyTable');

    List games = box.get('gameDaily', defaultValue: []);

    games.add(game.toMap());

    await box.put('gameDaily', games);
  }



  // Update customer save status
  void updateCustomerSave(bool value) {
    state = state.copyWith(isCustomerSave: value);
  }

  @override
  void dispose() {
    customerNameController.dispose();
    customerPhoneController.dispose();
    super.dispose();
  }
}

final addCustomerProvider =
    StateNotifierProvider.autoDispose<AddCustomerController, AddCustomerState>(
      (ref) => AddCustomerController(),
    );
