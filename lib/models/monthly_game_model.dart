import 'package:gamezone/models/hive_game_model.dart';

class MonthlyGameModel {
  String monthYear;
  List<GameDailyModel> games;

  MonthlyGameModel({required this.monthYear, required this.games});

  Map<String, dynamic> toMap() {
    return {
      'monthYear': monthYear,
      'games': games.map((e) => e.toMap()).toList(),
    };
  }

  factory MonthlyGameModel.fromMap(Map<String, dynamic> map) {
    return MonthlyGameModel(
      monthYear: map['monthYear'],
      games: (map['games'] as List)
          .map((e) => GameDailyModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
