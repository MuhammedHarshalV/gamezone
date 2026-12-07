import 'package:gamezone/models/hive_game_model.dart';

class HomeState {
  final List<GameDailyModel> gameList;
  final bool ps1;
  final bool ps2;
  final bool ps3;

  const HomeState({
    this.gameList = const [],
    this.ps1 = true,
    this.ps2 = true,
    this.ps3 = true,
  });

  HomeState copyWith({
    List<GameDailyModel>? gameList,
    bool? ps1,
    bool? ps2,
    bool? ps3,
  }) {
    return HomeState(
      gameList: gameList ?? this.gameList,
      ps1: ps1 ?? this.ps1,
      ps2: ps2 ?? this.ps2,
      ps3: ps3 ?? this.ps3,
    );
  }
}
