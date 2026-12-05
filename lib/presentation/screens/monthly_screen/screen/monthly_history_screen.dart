import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/presentation/screens/history_screen/widget/developer_footer.dart';

import 'package:gamezone/presentation/screens/monthly_screen/widget/date_picker_card.dart';
import 'package:gamezone/presentation/screens/monthly_screen/widget/monthly_create_button.dart';
import 'package:gamezone/presentation/screens/monthly_screen/widget/monthly_game_card.dart';
import 'package:gamezone/presentation/screens/monthly_screen/widget/monthly_grand_total.dart';
import 'package:gamezone/presentation/screens/monthly_screen/widget/monthly_snack_card.dart';

class MonthlyHistoryScreen extends ConsumerWidget {
  const MonthlyHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,

      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            automaticallyImplyLeading: false,
            pinned: true,
            floating: false,
            snap: false,
            // Snaps into full view when scrolling up
            elevation: 4,
            shadowColor: Colors.black45,
            expandedHeight: 70.0, // Slightly taller for a premium feel
            backgroundColor:
                Colors.transparent, // Required to show the gradient
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1A2980), // Deep stylish blue
                    Color(0xFF26D0CE), // Vibrant teal
                  ],

                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.sports_esports_outlined,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                SizedBox(width: 12),
                const Text(
                  'Arena World',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  DateSelectorWidget(),
                  MonthlyGameCard(),
                  SizedBox(height: 10.h),
                  MonthlySnackCard(),
                  SizedBox(height: 10.h),
                  MonthlyGrandTotal(),
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: MonthlyCreateButton(),
            ),
          ),
          SliverToBoxAdapter(child: const DeveloperFooter()),
          SliverToBoxAdapter(child: SizedBox(height: 70)),
        ],
      ),
    );
  }
}
