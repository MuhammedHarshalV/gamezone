import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/monthly_controller/monthly_controller.dart';

class MonthlyGameCard extends ConsumerWidget {
  const MonthlyGameCard({super.key});

  double getMinutes(String time) {
    final value = double.tryParse(time.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

    if (time.toLowerCase().contains('hr')) {
      return value * 60;
    }

    return value;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final state = ref.watch(monthlyGameProvider);

    if (state.gameList.isEmpty) {
      return const SizedBox.shrink();
    }

    // Group games by game name
    final Map<String, List<dynamic>> groupedGames = {};

    for (final game in state.gameList) {
      groupedGames.putIfAbsent(game.gameName, () => []);
      groupedGames[game.gameName]!.add(game);
    }

    final uniqueGames = groupedGames.entries.toList();

    return ListView.separated(
      separatorBuilder: (context, index) => SizedBox(height: 5.h),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: uniqueGames.length,
      itemBuilder: (context, index) {
        final entry = uniqueGames[index];

        final game = entry.value.first;
        final sameGames = entry.value;

        // Total amount
        final totalAmount = sameGames.fold<double>(
          0,
          (sum, e) => sum + e.standardAmount + e.extensionAmount,
        );

        // Total customers
        final customerCount = sameGames.length;

        // Total hours
        final totalMinutes = sameGames.fold<double>(
          0,
          (sum, e) =>
              sum + getMinutes(e.standardTime) + getMinutes(e.extensionTime),
        );

        final totalHours = totalMinutes / 60;

        return Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    height: 42.w,
                    width: 42.w,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9.r),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child:
                        game.gameImage.isNotEmpty &&
                            File(game.gameImage).existsSync()
                        ? Image.file(File(game.gameImage), fit: BoxFit.cover)
                        : Icon(
                            Icons.gamepad_outlined,
                            color: colors.primary,
                            size: 22.sp,
                          ),
                  ),
                  SizedBox(width: 12.w),

                  Expanded(
                    child: Text(
                      game.gameName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  Text(
                    '₹$totalAmount',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 15.h),

              Divider(color: colors.outline.withValues(alpha: 0.15), height: 1),

              SizedBox(height: 15.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.people_alt_outlined,
                        color: colors.secondary,
                        size: 17.sp,
                      ),
                      SizedBox(width: 7.w),
                      Text(
                        '$customerCount customers',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),

                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: colors.primary,
                        size: 16.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '${totalHours.toStringAsFixed(1)} hrs',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
