import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';

class EditCustomerState {
  final String customerName;
  final int customerPhone;
  final String gameName;
  final String startTime;
  final String standardTime;
  final int standardPrice;
  final String extensionTime;
  final int extensionPrice;
  final bool isCustomerUpdate;
  final bool isDropdownOpen;
  final String timeType;
  final String psName;

  final List<SnackSelectionModel> snackList;
  final List<HiveGameModel> gameList;
  final List<HiveGameModel> selectedGame;
  final List<GameDailyModel> psGameList;

  EditCustomerState({
    this.psName = '',
    this.timeType = '',
    this.selectedGame = const [],
    this.isDropdownOpen = false,
    this.snackList = const [],
    this.gameList = const [],
    this.psGameList = const [],
    this.customerName = '',
    this.customerPhone = 0,
    this.gameName = '',
    this.startTime = '',
    this.standardTime = '',
    this.standardPrice = 0,
    this.extensionTime = '',
    this.extensionPrice = 0,
    this.isCustomerUpdate = false,
  });

  EditCustomerState copyWith({
    String? psName,
    String? timeType,
    bool? isDropdownOpen,
    List<SnackSelectionModel>? snackList,
    List<HiveGameModel>? gameList,
    List<HiveGameModel>? selectedGame,
    List<GameDailyModel>? psGameList,
    String? customerName,
    int? customerPhone,
    String? gameName,
    String? startTime,
    String? standardTime,
    int? standardPrice,
    String? extensionTime,
    int? extensionPrice,
    bool? isCustomerUpdate,
  }) {
    return EditCustomerState(
      psName: psName ?? this.psName,
      timeType: timeType ?? this.timeType,
      isDropdownOpen: isDropdownOpen ?? this.isDropdownOpen,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      selectedGame: selectedGame ?? this.selectedGame,
      gameName: gameName ?? this.gameName,
      startTime: startTime ?? this.startTime,
      standardTime: standardTime ?? this.standardTime,
      standardPrice: standardPrice ?? this.standardPrice,
      extensionTime: extensionTime ?? this.extensionTime,
      extensionPrice: extensionPrice ?? this.extensionPrice,
      isCustomerUpdate: isCustomerUpdate ?? this.isCustomerUpdate,
      snackList: snackList ?? this.snackList,
      gameList: gameList ?? this.gameList,
      psGameList: psGameList ?? this.psGameList,
    );
  }
}
