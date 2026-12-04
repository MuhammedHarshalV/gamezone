import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/home_screen/home_screen_controller.dart';

class SnacksHistoryCard extends ConsumerWidget {
  const SnacksHistoryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final colors = Theme.of(context).colorScheme;
    final allSnacks = homeState.gameList
        .expand((game) => game.snackList)
        .where((snack) => snack.bookedCount > 0)
        .toList();

    final Map<String, dynamic> snackMap = {};

    for (final snack in allSnacks) {
      final key = '${snack.snackname}_${snack.snackPrice}';

      if (snackMap.containsKey(key)) {
        snackMap[key]['quantity'] += snack.bookedCount;
      } else {
        snackMap[key] = {
          'name': snack.snackname,
          'price': snack.snackPrice,
          'quantity': snack.bookedCount,
        };
      }
    }

    final groupedSnacks = snackMap.values.toList();

    final totalItems = groupedSnacks.fold<int>(
      0,
      (sum, snack) => sum + (snack['quantity'] as int),
    );

    final subtotal = groupedSnacks.fold<int>(
      0,
      (sum, snack) =>
          sum + (snack['price'] as int) * (snack['quantity'] as int),
    );

    if (allSnacks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.outline.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          ...groupedSnacks.map(
            (snack) => Padding(
              padding: EdgeInsets.only(bottom: 14.h),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 7.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      '${snack['quantity']}x',
                      style: TextStyle(
                        color: const Color(0xFF00B8D4),
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      snack['name'],
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '₹${snack['price'] * snack['quantity']}',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(color: colors.outline.withValues(alpha: 0.2)),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SNACKS SUBTOTAL',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                '$totalItems items  •  ₹$subtotal',
                style: TextStyle(
                  color: const Color(0xFF00B8D4),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
