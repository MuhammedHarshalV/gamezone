import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/models/hive_game_model.dart';

class GameHistoryCard extends StatelessWidget {
  final GameDailyModel game;

  const GameHistoryCard({super.key, required this.game});

  static const Color cyan = Color(0xFF00E5FF);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.outline.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                height: 30.h,
                width: 30.h,

                decoration: BoxDecoration(
                  color: cyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child:
                    game.gameImage.isNotEmpty &&
                        File(game.gameImage).existsSync()
                    ? Image.file(
                        File(game.gameImage),
                        height: 30.h,
                        width: 30.h,
                        fit: BoxFit.cover,
                      )
                    : Center(
                        child: Icon(
                          Icons.gamepad_rounded,
                          color: cyan,
                          size: 21.sp,
                        ),
                      ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  game.gameName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: colors.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(7.r),
                ),
                child: Text(
                  game.startingTime,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 5.h),
          Row(
            children: [
              Expanded(
                child: _customerDetail(
                  context,
                  value: 'CUSTOMER NAME :- ${game.customerName}',
                  title: 'PHONE :- ${game.phoneNumber.toString()}',
                  icon: Icons.person,
                ),
              ),
            ],
          ),
          SizedBox(height: 5.h),
          // Standard and extension details
          Row(
            children: [
              Expanded(
                child: _priceDetail(
                  context,
                  title: 'STANDARD TIME',
                  duration: '${game.standardTime} min',
                  price: game.standardAmount,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _priceDetail(
                  context,
                  title: 'EXTENSION TIME',
                  duration: '+${game.extensionTime} min',
                  price: game.extensionAmount,
                ),
              ),
            ],
          ),

          SizedBox(height: 5.h),

          Divider(color: colors.outline.withValues(alpha: 0.18), height: 1),

          SizedBox(height: 5.h),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL GAME PRICE',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                '₹${(game.standardAmount + game.extensionAmount)}',
                style: TextStyle(
                  color: cyan,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceDetail(
    BuildContext context, {
    required String title,
    required String duration,
    required int price,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: colors.onSurface.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 9.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            duration,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            '₹${price.toStringAsFixed(2)}',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _customerDetail(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(11.w),
      decoration: BoxDecoration(
        color: colors.onSurface.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14.sp, color: const Color(0xFF00E5FF)),
              SizedBox(width: 5.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 9.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 9.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
