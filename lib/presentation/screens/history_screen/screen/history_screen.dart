import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gamezone/core/themes/colors.dart';
import 'package:gamezone/presentation/common_widgets/glass_container.dart';
import 'package:gamezone/presentation/screens/history_screen/widget/developer_footer.dart';

import 'package:gamezone/presentation/screens/history_screen/widget/game_pdf_card.dart';
import 'package:gamezone/presentation/screens/history_screen/widget/pdf_button.dart';
import 'package:gamezone/presentation/screens/monthly_screen/screen/monthly_history_screen.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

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
            actions: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MonthlyHistoryScreen(),
                    ),
                  );
                },
                child: GlassContainer(
                  padding: EdgeInsets.all(7),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: AppColors.appWhite,
                  ),
                ),
              ),
              SizedBox(width: 10),
            ],
          ),
          SliverToBoxAdapter(child: CheckoutSummaryScreen()),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: CreatePdfButton(),
            ),
          ),
          SliverToBoxAdapter(child: const DeveloperFooter()),
          SliverToBoxAdapter(child: SizedBox(height: 70)),
        ],
      ),
    );
  }
}
