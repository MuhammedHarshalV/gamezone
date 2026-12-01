import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/_menu_controller/menu_controller.dart';

class GameCard extends ConsumerWidget {
  final int index;
  const GameCard({super.key, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    final innerColor = isDark
        ? const Color(0xFF111827)
        : const Color(0xFFF1F5F9);

    final titleColor = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF1E293B);

    final subtitleColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);

    const cyanColor = Color(0xFF00AFC2);
    const purpleColor = Color(0xFFAA65D9);

    final menuState = ref.watch(menuProvider);
    final menuController = ref.read(menuProvider.notifier);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.10 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top section
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Game image
              Container(
                width: 76.h,
                height: 76.h,
                decoration: BoxDecoration(
                  color: innerColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border(
                    bottom: BorderSide(color: cyanColor, width: 3),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child:
                      menuState.gameList[index].gameImage.isNotEmpty &&
                          File(menuState.gameList[index].gameImage).existsSync()
                      ? Image.file(
                          File(menuState.gameList[index].gameImage),
                          width: 76.h,
                          height: 76.h,
                          fit: BoxFit.cover,
                        )
                      : Icon(
                          Icons.image_not_supported_outlined,
                          //  color: secondaryColor,
                          size: 25,
                        ),
                ),
              ),

              SizedBox(width: 12.w),

              // Game details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF0F2933)
                                : const Color(0xFFE0F7FA),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            menuState.gameList[index].gameName,
                            style: TextStyle(
                              color: cyanColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.speed, color: cyanColor, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Any time available',
                            style: TextStyle(
                              color: subtitleColor,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              // Action buttons
              Column(
                children: [
                  _buildActionButton(
                    icon: Icons.edit_outlined,
                    isDark: isDark,
                    innerColor: innerColor,
                    subtitleColor: subtitleColor,
                  ),
                  const SizedBox(height: 7),
                  _buildActionButton(
                    icon: Icons.delete_outline,
                    isDark: isDark,
                    innerColor: innerColor,
                    subtitleColor: subtitleColor,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Rate section
          Row(
            children: [
              Expanded(
                child: _buildRateBox(
                  title: 'STANDARD RATE',
                  icon: Icons.access_time,
                  time1: '30m',
                  price1: '₹${menuState.gameList[index].standard30Price}',
                  time2: '60m',
                  price2: '₹${menuState.gameList[index].standard60Price}',
                  accentColor: cyanColor,
                  isDark: isDark,
                  innerColor: innerColor,
                  borderColor: borderColor,
                  titleColor: titleColor,
                  subtitleColor: subtitleColor,
                ),
              ),

              SizedBox(width: 10.w),

              Expanded(
                child: _buildRateBox(
                  title: 'EXTENSION',
                  icon: Icons.more_time,
                  time1: '30m',
                  price1: '₹${menuState.gameList[index].extension30Price}',
                  time2: '60m',
                  price2: '₹${menuState.gameList[index].extension60Price}',
                  accentColor: purpleColor,
                  isDark: isDark,
                  innerColor: innerColor,
                  borderColor: borderColor,
                  titleColor: titleColor,
                  subtitleColor: subtitleColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Action button
  Widget _buildActionButton({
    required IconData icon,
    required bool isDark,
    required Color innerColor,
    required Color subtitleColor,
  }) {
    return Container(
      width: 34.h,
      height: 34.h,
      decoration: BoxDecoration(
        color: innerColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        icon: Icon(icon, color: subtitleColor, size: 17),
        onPressed: () {},
        padding: EdgeInsets.zero,
      ),
    );
  }

  // Rate box
  Widget _buildRateBox({
    required String title,
    required IconData icon,
    required String time1,
    required String price1,
    required String time2,
    required String price2,
    required Color accentColor,
    required bool isDark,
    required Color innerColor,
    required Color borderColor,
    required Color titleColor,
    required Color subtitleColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: innerColor,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: subtitleColor,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Icon(icon, color: accentColor, size: 14),
            ],
          ),

          SizedBox(height: 15.h),

          // Pricing
          Row(
            children: [
              Expanded(
                child: _buildPriceItem(
                  time: time1,
                  price: price1,
                  accentColor: accentColor,
                  titleColor: titleColor,
                  subtitleColor: subtitleColor,
                ),
              ),

              Container(width: 1, height: 32.h, color: borderColor),

              SizedBox(width: 9.w),

              Expanded(
                child: _buildPriceItem(
                  time: time2,
                  price: price2,
                  accentColor: accentColor,
                  titleColor: titleColor,
                  subtitleColor: subtitleColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceItem({
    required String time,
    required String price,
    required Color accentColor,
    required Color titleColor,
    required Color subtitleColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          time,
          style: TextStyle(
            color: subtitleColor,
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 6.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            price,
            style: TextStyle(
              color: accentColor,
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
