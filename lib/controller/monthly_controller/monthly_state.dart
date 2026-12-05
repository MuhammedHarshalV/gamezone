import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/monthly_game_model.dart';

class MonthlyGameState {
  String selectedMonth;
  String selectedYear;

  List<MonthlyGameModel> monthlyList;
  List<GameDailyModel> gameList;

  MonthlyGameState({
    required this.selectedMonth,
    required this.selectedYear,
    this.monthlyList = const [],
    this.gameList = const [],
  });

  MonthlyGameState copyWith({
    String? selectedMonth,
    String? selectedYear,
    List<MonthlyGameModel>? monthlyList,
    List<GameDailyModel>? gameList,
  }) {
    return MonthlyGameState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
      monthlyList: monthlyList ?? this.monthlyList,
      gameList: gameList ?? this.gameList,
    );
  }
}
