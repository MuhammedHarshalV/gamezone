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
        gameImage: state.selectedGame.first.gameImage,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Customer saved successfully.'),
          backgroundColor: Colors.lightGreen,
        ),
      );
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

      for (final contact in contactList) {
        log('Name: ${contact.contactName}, Number: ${contact.contactNumber}');
      }
    } catch (e) {
      log('Get contacts error: $e');
    }
  }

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

  void selectCustomer(ContactModel customer) {
    state = state.copyWith(
      customerName: customer.contactName,
      customerPhone: customer.contactNumber,
    );
    customerNameController.text = customer.contactName;
    customerPhoneController.text = customer.contactNumber.toString();
    state = state.copyWith(searchList: []);
  }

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
        SnackBar(
          content: Text('Contact saved successfully'),
          backgroundColor: Colors.lightGreen,
        ),
      );
      log('Contact saved successfully. ID: $id');
    } catch (e) {
      log('Save contact error: $e');
    }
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
