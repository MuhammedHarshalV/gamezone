import 'package:gamezone/models/contact_model.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';

class AddCustomerState {
  final String customerName;
  final int customerPhone;
  final String gameName;
  final String startTime;
  final String standardTime;
  final int standardPrice;
  final String extensionTime;
  final int extensionPrice;
  final bool isCustomerSave;
  final bool isDropdownOpen;
  final List<GameDailyModel> psGameList;
  String timeType;
  final List<ContactModel> contactList;
  final List<ContactModel> searchList;
  List<SnackSelectionModel> snackList;
  List<HiveGameModel> gameList;
  List<HiveGameModel> selectedGame;
  final String psName;

  AddCustomerState({
    this.timeType = '',
    this.psGameList = const [],
    this.selectedGame = const [],
    this.isDropdownOpen = false,
    this.snackList = const [],
    this.gameList = const [],
    this.contactList = const [],
    this.searchList = const [],
    this.customerName = '',
    this.customerPhone = 0,
    this.gameName = '',
    this.startTime = '',
    this.standardTime = '',
    this.standardPrice = 0,
    this.extensionTime = '',
    this.extensionPrice = 0,
    this.isCustomerSave = false,
    this.psName = '',
  });

  AddCustomerState copyWith({
    List<GameDailyModel>? psGameList,
    String? timeType,
    bool? isDropdownOpen,
    List<SnackSelectionModel>? snackList,
    List<HiveGameModel>? gameList,
    List<HiveGameModel>? selectedGame,
    String? customerName,
    int? customerPhone,
    String? gameName,
    String? startTime,
    List<ContactModel>? contactList,
    List<ContactModel>? searchList,
    String? psName,
    String? standardTime,
    int? standardPrice,
    String? extensionTime,
    int? extensionPrice,
    bool? isCustomerSave,
  }) {
    return AddCustomerState(
      timeType: timeType ?? this.timeType,
      isDropdownOpen: isDropdownOpen ?? this.isDropdownOpen,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      selectedGame: selectedGame ?? this.selectedGame,
      gameName: gameName ?? this.gameName,
      startTime: startTime ?? this.startTime,
      contactList: contactList ?? this.contactList,
      searchList: searchList ?? this.searchList,
      psName: psName ?? this.psName,
      standardTime: standardTime ?? this.standardTime,
      standardPrice: standardPrice ?? this.standardPrice,
      extensionTime: extensionTime ?? this.extensionTime,
      extensionPrice: extensionPrice ?? this.extensionPrice,
      isCustomerSave: isCustomerSave ?? this.isCustomerSave,
      snackList: snackList ?? this.snackList,
      gameList: gameList ?? this.gameList,
      psGameList: psGameList ?? this.psGameList,
    );
  }
}
