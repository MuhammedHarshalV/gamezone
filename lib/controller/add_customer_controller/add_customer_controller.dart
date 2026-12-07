import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/models/contact_model.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'add_customer_state.dart';

class AddCustomerController extends StateNotifier<AddCustomerState> {
  AddCustomerController() : super(AddCustomerState()) {
    getCurrentTime();
    getMenuData();
    getContacts();
  }

  final TextEditingController customerNameController = TextEditingController();

  final TextEditingController customerPhoneController = TextEditingController();

  final TextEditingController contactSearchController = TextEditingController();

  // Current time in 12-hour format
  void getCurrentTime() {
    final now = DateTime.now();

    final formattedTime = DateFormat('hh:mm a').format(now);

    state = state.copyWith(startTime: formattedTime);
  }

  // Load all menu data
  Future<void> getMenuData() async {
    await fetchGames();
    await getSnacks();
    await getGames();
  }

  // Fetch existing daily bookings
  Future<void> fetchGames() async {
    try {
      final box = await Hive.openBox('gameDailyTable');

      final List games = box.get('gameDaily', defaultValue: []);

      final gameList = games.map((game) {
        return GameDailyModel.fromMap(game);
      }).toList();

      state = state.copyWith(psGameList: gameList.reversed.toList());

      selectFirstAvailablePs();
    } catch (e) {
      debugPrint('Fetch game list error: $e');
    }
  }

  // Fetch snacks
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

  // Fetch games
  Future<void> getGames() async {
    try {
      final box = await Hive.openBox('gameTable');

      List games = box.get('games', defaultValue: []);

      final gameList = games.map((item) {
        return HiveGameModel.fromMap(item);
      }).toList();

      state = state.copyWith(gameList: gameList);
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

  // Update selected game and duration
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

  // Save customer
  Future<bool> saveCustomer({required BuildContext context}) async {
    try {
      String? errorMessage;

      // Validate customer details
      if (state.customerName.trim().isEmpty) {
        errorMessage = 'Customer name is required.';
      } else if (state.gameName.trim().isEmpty) {
        errorMessage = 'Please select a game.';
      } else if (state.selectedGame.isEmpty) {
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

      // Validate PlayStation availability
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
        gameImage: state.selectedGame.isNotEmpty
            ? state.selectedGame.first.gameImage
            : '',
        psName: state.psName,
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

      // Update state immediately after saving
      state = state.copyWith(psGameList: [...state.psGameList, game]);

      log('========== GAME DAILY SAVED ==========');
      log('Saved Value: ${game.toMap()}');
      log('======================================');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Customer saved successfully.'),
          backgroundColor: Colors.lightGreen,
        ),
      );

      selectFirstAvailablePs();

      return true;
    } catch (e) {
      log('Save customer error: $e');
      return false;
    } finally {
      state = state.copyWith(isCustomerSave: false);
    }
  }

  // Save game to Hive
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

  // Get contacts
  Future<void> getContacts() async {
    try {
      final permission = await FlutterContacts.permissions.request(
        PermissionType.readWrite,
      );

      if (permission != PermissionStatus.granted) {
        log('Contact permission denied');
        return;
      }

      final contacts = await FlutterContacts.getAll(
        properties: ContactProperties.allProperties,
      );

      List<ContactModel> contactList = [];

      for (final contact in contacts) {
        if (contact.phones.isEmpty) continue;

        final number = contact.phones.first.number.replaceAll(
          RegExp(r'[^0-9]'),
          '',
        );

        final parsedNumber = int.tryParse(number);

        if (parsedNumber == null) continue;

        contactList.add(
          ContactModel(
            contactName: contact.displayName ?? '',
            contactNumber: parsedNumber,
          ),
        );
      }

      state = state.copyWith(contactList: contactList);

      log('Total contacts loaded: ${contactList.length}');
    } catch (e) {
      log('Get contacts error: $e');
    }
  }

  // Search customer
  void searchCustomer(String value) {
    final searchValue = value.toLowerCase().trim();

    if (searchValue.isEmpty) {
      state = state.copyWith(searchList: []);
      return;
    }

    final List<ContactModel> searchList = [];

    for (final contact in state.contactList) {
      if (contact.contactName.toLowerCase().contains(searchValue) ||
          contact.contactNumber.toString().contains(searchValue)) {
        searchList.add(contact);
      }
    }

    state = state.copyWith(searchList: searchList);
  }

  // Select customer
  void selectCustomer(ContactModel customer) {
    state = state.copyWith(
      customerName: customer.contactName,
      customerPhone: customer.contactNumber,
      searchList: [],
    );

    customerNameController.text = customer.contactName;
    customerPhoneController.text = customer.contactNumber.toString();
  }

  // Save contact
  Future<void> saveContact(
    String name,
    String number,
    BuildContext context,
  ) async {
    try {
      final cleanNumber = number.replaceAll(RegExp(r'[^0-9]'), '');

      final existingContact = state.contactList.where((contact) {
        final existingNumber = contact.contactNumber.toString().replaceAll(
          RegExp(r'[^0-9]'),
          '',
        );

        return existingNumber == cleanNumber;
      }).firstOrNull;

      if (existingContact != null) {
        log('Contact already exists: ${existingContact.contactName}');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Number already exists: ${existingContact.contactName}',
            ),
            backgroundColor: Colors.orange,
          ),
        );

        return;
      }

      final newContact = Contact(
        name: Name(first: name),
        phones: [Phone(number: number)],
      );

      final String id = await FlutterContacts.create(newContact);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contact saved successfully'),
          backgroundColor: Colors.lightGreen,
        ),
      );

      log('Contact saved successfully. ID: $id');

      await getContacts();
    } catch (e) {
      log('Save contact error: $e');
    }
  }

  // Select first available PlayStation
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

  // Get available PlayStations according to booking time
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
      final bookedStart = _parseTime(game.startingTime);

      if (bookedStart == null) continue;

      final bookedMinutes =
          _getMinutes(game.standardTime) + _getMinutes(game.extensionTime);

      if (bookedMinutes <= 0) continue;

      final bookedEnd = bookedStart.add(Duration(minutes: bookedMinutes));

      // Check time overlap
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

  // Convert time string to DateTime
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

  // Convert duration to minutes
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

  // Select PlayStation manually
  void updatePsName(String value) {
    if (!getAvailablePs().contains(value)) return;

    state = state.copyWith(psName: value);
  }

  @override
  void dispose() {
    customerNameController.dispose();
    customerPhoneController.dispose();
    contactSearchController.dispose();
    super.dispose();
  }
}

final addCustomerProvider =
    StateNotifierProvider.autoDispose<AddCustomerController, AddCustomerState>(
      (ref) => AddCustomerController(),
    );
