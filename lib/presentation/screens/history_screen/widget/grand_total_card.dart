import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/home_screen/home_screen_controller.dart';

class GrandTotalCard extends ConsumerWidget {
  const GrandTotalCard({super.key});

  static const Color cyan = Color(0xFF00E5FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final colors = Theme.of(context).colorScheme;

    final games = homeState.gameList;

    // Game total
    final gamesTotal = games.fold<int>(
      0,
      (sum, game) => sum + game.standardAmount + game.extensionAmount,
    );

    // Total game sessions
    final gameCount = games.length;

    // Group snacks by name and price
    final Map<String, int> snackMap = {};

    for (final game in games) {
      for (final snack in game.snackList) {
        if (snack.bookedCount <= 0) continue;

        final key = '${snack.snackname}_${snack.snackPrice}';

        snackMap[key] = (snackMap[key] ?? 0) + snack.bookedCount;
      }
    }

    // Total snack quantity and amount
    int snacksCount = 0;
    int snacksTotal = 0;

    snackMap.forEach((key, quantity) {
      final price = int.parse(key.split('_').last);

      snacksCount += quantity;
      snacksTotal += price * quantity;
    });

    final grandTotal = gamesTotal + snacksTotal;

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: cyan.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: cyan.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _totalRow(
            context,
            label: 'GAMES ($gameCount)',
            value: '₹$gamesTotal',
          ),

          SizedBox(height: 14.h),

          _totalRow(
            context,
            label: 'SNACKS ($snacksCount ITEMS)',
            value: '₹$snacksTotal',
          ),

          SizedBox(height: 16.h),

          Divider(color: colors.outline.withValues(alpha: 0.2), height: 1),

          SizedBox(height: 18.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GRAND TOTAL',
                    style: TextStyle(
                      color: cyan,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    'Games + Snacks',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),

              Flexible(
                child: Text(
                  '₹$grandTotal',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: cyan,
                    fontSize: 27.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _totalRow(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          value,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
