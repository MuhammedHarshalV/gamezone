import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/home_screen/home_screen_controller.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/presentation/screens/edit_customer_screen/screen/edit_customer_screen.dart';
import 'package:gamezone/presentation/screens/home_screen/widget/customer_game_list.dart';
import 'package:gamezone/presentation/screens/home_screen/widget/menu_icon.dart';
import 'package:gamezone/presentation/screens/home_screen/widget/today_revenue_card.dart';
import 'package:intl/intl.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final homeController = ref.read(homeProvider.notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: RefreshIndicator(
        onRefresh: () async {
          await homeController.fetchGames();
        },
        child: CustomScrollView(
          slivers: [
            // HIDING TOP APP BAR
            SliverAppBar(
              floating: true, // Makes it appear as soon as you scroll up
              pinned: false, // Ensures it scrolls out of view completely
              snap: true, // Snaps into full view when scrolling up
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
                  const SizedBox(width: 12),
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
              actions: [MenuIcon()],
            ),
            // BODY CONTENT
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 5.h),

                    Text(
                      'Today, ${DateFormat('d MMM yyyy').format(DateTime.now())}',

                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    TodayRevenueWidget(),
                  ],
                ),
              ),
            ),
            homeState.gameList.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sports_esports_outlined,
                            size: 55.sp,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withValues(alpha: 0.5),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'No customers added today',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final game = homeState.gameList[index];
                        return SessionCard(
                          game: game,
                          onEdit: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditCustomerScreen(game: game),
                              ),
                            );
                          },
                          onDelete: () async {
                            final confirm = await showDeleteGameDialog(
                              context,
                              game,
                            );

                            if (confirm) {
                              await ref
                                  .read(homeProvider.notifier)
                                  .deleteGame(game.id);

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Session deleted successfully'),
                                ),
                              );
                            }
                          },
                        );
                      }, childCount: homeState.gameList.length),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 330.h,
                      ),
                    ),
                  ),
            SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Future<bool> showDeleteGameDialog(
    BuildContext context,
    GameDailyModel game,
  ) async {
    final colors = Theme.of(context).colorScheme;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.redAccent, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Delete Session?',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to delete the session of ${game.customerName} (${game.gameName})? This action cannot be undone.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 14.sp,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}
