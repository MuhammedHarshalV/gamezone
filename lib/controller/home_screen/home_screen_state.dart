import 'package:gamezone/models/hive_game_model.dart';

class HomeState {
  final List<GameDailyModel> gameList;

  const HomeState({this.gameList = const []});

  HomeState copyWith({List<GameDailyModel>? gameList}) {
    return HomeState(gameList: gameList ?? this.gameList);
  }
}
