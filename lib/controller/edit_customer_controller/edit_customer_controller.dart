import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/controller/edit_customer_controller/edit_customer_state.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class EditCustomerController extends StateNotifier<EditCustomerState> {
  EditCustomerController(GameDailyModel game)
    : _currentGameId = game.id,
      super(
        EditCustomerState(
          customerName: game.customerName,
          customerPhone: game.phoneNumber,
          gameName: game.gameName,
          standardTime: game.standardTime,
          standardPrice: game.standardAmount,
          extensionTime: game.extensionTime,
          extensionPrice: game.extensionAmount,
          startTime: game.startingTime,
          psName: game.psName,
        ),
      ) {
    customerNameController.text = game.customerName;
    customerPhoneController.text = game.phoneNumber.toString();

    getMenuData(game);
  }

  final String _currentGameId;

  final TextEditingController customerNameController = TextEditingController();

  final TextEditingController customerPhoneController = TextEditingController();

  // Load all menu data
  Future<void> getMenuData(GameDailyModel game) async {
    await fetchGames();
    await getGames(game);
    await getSnacks(game);
  }

  // Fetch existing daily bookings
  Future<void> fetchGames() async {
    try {
      final box = await Hive.openBox('gameDailyTable');

      final List games = box.get('gameDaily', defaultValue: []);

      final gameList = games.map((item) {
        return GameDailyModel.fromMap(item);
      }).toList();

      state = state.copyWith(psGameList: gameList);

      selectFirstAvailablePs();
    } catch (e) {
      log('Fetch daily games error: $e');
    }
  }

  // Fetch snacks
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

  // Fetch games
  Future<void> getGames(GameDailyModel game) async {
    try {
      final box = await Hive.openBox('gameTable');

      List games = box.get('games', defaultValue: []);

      final gameList = games.map((item) {
        return HiveGameModel.fromMap(item);
      }).toList();

      final selected = gameList
          .where((item) => item.gameName == game.gameName)
          .toList();

      state = state.copyWith(gameList: gameList, selectedGame: selected);
    } catch (e) {
      log('Get games error: $e');
    }
  }

  // Update customer name
  void updateCustomerName(String value) {
    state = state.copyWith(customerName: value);
  }

  // Update customer phone
  void updateCustomerPhone(String value) {
    state = state.copyWith(customerPhone: int.tryParse(value) ?? 0);
  }

  // Update game details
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

    if (standardTime != null || extensionTime != null) {
      selectFirstAvailablePs();
    }
  }

  // Set instant time
  void setInstantTime() {
    final formattedTime = DateFormat('hh:mm a').format(DateTime.now());

    state = state.copyWith(startTime: formattedTime, timeType: 'instant');

    selectFirstAvailablePs();
  }

  // Set custom time
  void setCustomTime(String time) {
    state = state.copyWith(startTime: time, timeType: 'custom');

    selectFirstAvailablePs();
  }

  // Increment snack count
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

  // Decrement snack count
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

  // Get available PlayStations
  List<String> getAvailablePs() {
    final allPs = ['PS1', 'PS2', 'PS3'];

    if (state.startTime.isEmpty || state.standardTime.isEmpty) {
      return [];
    }

    final requestedStart = _parseTime(state.startTime);

    final totalMinutes =
        _getMinutes(state.standardTime) + _getMinutes(state.extensionTime);

    if (requestedStart == null || totalMinutes <= 0) {
      return [];
    }

    final requestedEnd = requestedStart.add(Duration(minutes: totalMinutes));

    final List<String> bookedPs = [];

    for (final game in state.psGameList) {
      // Ignore the booking currently being edited
      if (game.id == _currentGameId) continue;

      final bookedStart = _parseTime(game.startingTime);

      if (bookedStart == null) continue;

      final bookedMinutes =
          _getMinutes(game.standardTime) + _getMinutes(game.extensionTime);

      if (bookedMinutes <= 0) continue;

      final bookedEnd = bookedStart.add(Duration(minutes: bookedMinutes));

      // Check whether requested time overlaps existing booking
      final isOverlapping =
          requestedStart.isBefore(bookedEnd) &&
          requestedEnd.isAfter(bookedStart);

      if (isOverlapping &&
          allPs.contains(game.psName) &&
          !bookedPs.contains(game.psName)) {
        bookedPs.add(game.psName);
      }
    }

    return allPs.where((ps) => !bookedPs.contains(ps)).toList();
  }

  // Automatically select first available PS
  void selectFirstAvailablePs() {
    final available = getAvailablePs();

    state = state.copyWith(
      psName: available.contains(state.psName)
          ? state.psName
          : available.isNotEmpty
          ? available.first
          : '',
    );
  }

  // Manually select PS
  void updatePsName(String value) {
    if (!getAvailablePs().contains(value)) return;

    state = state.copyWith(psName: value);
  }

  // Parse time
  DateTime? _parseTime(String time) {
    try {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      if (time.toUpperCase().contains('AM') ||
          time.toUpperCase().contains('PM')) {
        return DateFormat('yyyy-MM-dd hh:mm a').parse('$today $time');
      }

      return DateFormat('yyyy-MM-dd HH:mm').parse('$today $time');
    } catch (e) {
      log('Time parsing error: $e');
      return null;
    }
  }

  // Convert duration into minutes
  int _getMinutes(String value) {
    if (value.trim().isEmpty) return 0;

    final match = RegExp(r'\d+').firstMatch(value);

    if (match == null) return 0;

    final number = int.parse(match.group(0)!);
    final lower = value.toLowerCase();

    if (lower.contains('hour') || lower.contains('hr')) {
      return number * 60;
    }

    return number;
  }

  // Update existing daily booking
  Future<bool> updateGameDaily({
    required String id,
    required BuildContext context,
  }) async {
    try {
      String? errorMessage;

      if (state.customerName.trim().isEmpty) {
        errorMessage = 'Customer name is required.';
      } else if (state.gameName.trim().isEmpty) {
        errorMessage = 'Please select a game.';
      } else if (state.selectedGame.isEmpty) {
        errorMessage = 'Please select a game.';
      } else if (state.standardTime.isEmpty || state.standardPrice <= 0) {
        errorMessage = 'Please select standard time and price.';
      } else if (state.startTime.trim().isEmpty) {
        errorMessage = 'Please select starting time.';
      }

      if (errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
        return false;
      }

      // Validate PS availability, excluding this booking
      final availablePs = getAvailablePs();

      if (state.psName.isEmpty || !availablePs.contains(state.psName)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select an available PlayStation.'),
          ),
        );

        selectFirstAvailablePs();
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
        psName: state.psName,
        gameImage: state.selectedGame.isNotEmpty
            ? state.selectedGame.first.gameImage
            : '',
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

      games[index] = game.toMap();

      await box.put('gameDaily', games);

      // Update local booking list
      final updatedList = List<GameDailyModel>.from(state.psGameList);

      final localIndex = updatedList.indexWhere((item) => item.id == id);

      if (localIndex != -1) {
        updatedList[localIndex] = game;
      } else {
        updatedList.add(game);
      }

      state = state.copyWith(psGameList: updatedList);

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

  // Update customer status
  void updateCustomerSave(bool value) {
    state = state.copyWith(isCustomerUpdate: value);
  }

  @override
  void dispose() {
    customerNameController.dispose();
    customerPhoneController.dispose();

    log('===== edit customer screen disposed =====');

    super.dispose();
  }
}

final editCustomerProvider = StateNotifierProvider.autoDispose
    .family<EditCustomerController, EditCustomerState, GameDailyModel>(
      (ref, game) => EditCustomerController(game),
    );
