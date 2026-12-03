import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/home_screen/home_screen_controller.dart';

class TodayRevenueWidget extends ConsumerWidget {
  const TodayRevenueWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final colors = Theme.of(context).colorScheme;

    final gameRevenue = homeState.gameList.fold<int>(
      0,
      (total, game) => total + game.standardAmount + game.extensionAmount,
    );

    final snackRevenue = homeState.gameList.fold<int>(
      0,
      (total, game) =>
          total +
          game.snackList.fold<int>(
            0,
            (snackTotal, snack) =>
                snackTotal + (snack.snackPrice * snack.bookedCount),
          ),
    );

    return Row(
      children: [
        Expanded(
          child: _revenueCard(
            context,
            title: 'GAME REVENUE',
            amount: gameRevenue,
            icon: Icons.sports_esports_rounded,
            accent: const Color(0xFF00E5FF),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _revenueCard(
            context,
            title: 'SNACKS REVENUE',
            amount: snackRevenue,
            icon: Icons.fastfood_rounded,
            accent: const Color(0xFFFFB74D),
          ),
        ),
      ],
    );
  }

  Widget _revenueCard(
    BuildContext context, {
    required String title,
    required int amount,
    required IconData icon,
    required Color accent,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: accent.withValues(alpha: 0.25), width: 2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 30.w,
                width: 30.w,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: accent, size: 21.sp),
              ),
              const Spacer(),
              Icon(
                Icons.trending_up_rounded,
                color: accent.withValues(alpha: 0.8),
                size: 20.sp,
              ),
            ],
          ),
          SizedBox(height: 5.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 5.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '₹${amount.toString()}',
              style: TextStyle(
                fontSize: 25.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
