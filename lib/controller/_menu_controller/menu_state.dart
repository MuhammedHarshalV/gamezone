import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';

class MenuState {
  List<HiveSnackModel> snackList;
  List<HiveGameModel> gameList;
  int gameORsnack;

  MenuState({
    this.snackList = const [],
    this.gameList = const [],
    this.gameORsnack = 0,
  });

  MenuState copyWith({
    List<HiveSnackModel>? snackList,
    List<HiveGameModel>? gameList,
    int? gameORsnack,
  }) {
    return MenuState(
      snackList: snackList ?? this.snackList,
      gameList: gameList ?? this.gameList,
      gameORsnack: gameORsnack ?? this.gameORsnack,
    );
  }
}
