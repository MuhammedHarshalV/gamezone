import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/home_screen/home_screen_controller.dart';
import 'package:gamezone/presentation/screens/history_screen/widget/game_session_card.dart';
import 'package:gamezone/presentation/screens/history_screen/widget/grand_total_card.dart';

import 'package:gamezone/presentation/screens/history_screen/widget/snack_history_card.dart';

class CheckoutSummaryScreen extends ConsumerWidget {
  const CheckoutSummaryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(homeProvider);

    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...games.gameList.map(
            (game) => Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: GameHistoryCard(game: game),
            ),
          ),

          SizedBox(height: 5.h),

          const SnacksHistoryCard(),

          SizedBox(height: 5.h),

          const GrandTotalCard(),

          SizedBox(height: 15.h),
        ],
      ),
    );
  }
}
