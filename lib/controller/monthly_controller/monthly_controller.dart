import 'dart:developer';

import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/controller/monthly_controller/monthly_state.dart';
import 'package:gamezone/models/monthly_game_model.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class MonthlyGameController extends StateNotifier<MonthlyGameState> {
  MonthlyGameController()
    : super(
        MonthlyGameState(
          selectedMonth: DateFormat('MMMM').format(DateTime.now()),
          selectedYear: DateTime.now().year.toString(),
        ),
      ) {
    getMonthlyGames();
  }

  Future<void> getMonthlyGames() async {
    final box = Hive.box('monthlyGameTable');

    List<MonthlyGameModel> monthlyList = [];

    for (final item in box.values) {
      monthlyList.add(
        MonthlyGameModel.fromMap(Map<String, dynamic>.from(item)),
      );
    }

    state = state.copyWith(monthlyList: monthlyList);

    filterGames();
  }

  void filterGames() {
    final selected = state.monthlyList.where((item) {
      return item.monthYear == '${state.selectedMonth}-${state.selectedYear}';
    }).toList();

    state = state.copyWith(
      gameList: selected.isNotEmpty ? selected.first.games : [],
    );
  }

  void changeMonth(String month) {
    state = state.copyWith(selectedMonth: month);
    filterGames();
  }

  void changeYear(String year) {
    state = state.copyWith(selectedYear: year);
    filterGames();
  }

  @override
  void dispose() {
    log('===== monthly history screen disposed =====');
    super.dispose();
  }
}

final monthlyGameProvider =
    StateNotifierProvider.autoDispose<MonthlyGameController, MonthlyGameState>(
      (ref) => MonthlyGameController(),
    );
