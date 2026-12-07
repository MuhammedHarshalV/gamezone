import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/core/themes/colors.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/hive_snack_model.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class SessionCard extends StatelessWidget {
  final GameDailyModel game;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const SessionCard({
    super.key,
    this.onEdit,
    this.onDelete,
    required this.game,
  });

  static const Color cyan = Color(0xFF00E5FF);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final snacksCount = game.snackList.fold<int>(
      0,
      (total, snack) => total + snack.bookedCount,
    );
    final snacksPrice = game.snackList.fold<int>(
      0,
      (total, snack) => total + (snack.snackPrice * snack.bookedCount),
    );
    final totalGamePrice = game.standardAmount + game.extensionAmount;
    final status = getGameStatus(game);
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              game.gameImage.isNotEmpty && File(game.gameImage).existsSync()
                  ? Image.file(
                      File(game.gameImage),
                      fit: BoxFit.cover,
                      height: 100.h,
                      width: double.infinity,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.sports_esports_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  : Container(
                      height: 100.h,
                      color: colors.onSurface.withValues(alpha: .15),
                      child: Center(
                        child: Icon(
                          Icons.sports_esports_rounded,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
              Positioned(
                top: 8.h,
                left: 8.h,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: status == 'DONE'
                        ? Colors.purple
                        : status == 'ACTIVE'
                        ? Colors.green
                        : Colors.orange,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 8.h,
                top: 8.h,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    game.psName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: Padding(
              padding: EdgeInsets.all(10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          game.gameName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Text(
                        "₹${totalGamePrice}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5.h),

                  Text(
                    game.customerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: cyan,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 3.h),

                  Row(
                    children: [
                      Text(
                        game.phoneNumber.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11.sp,
                        ),
                      ),
                      Spacer(),
                      InkWell(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        focusColor: Colors.transparent,
                        hoverColor: Colors.transparent,

                        onTap: () async {
                          final Uri url = Uri(
                            scheme: 'tel',
                            path: '+91${game.phoneNumber.toString()}',
                          );

                          if (await canLaunchUrl(url)) {
                            await launchUrl(url); // opens dialer safely
                          } else {
                            log('Could not launch dialer');
                          }
                        },
                        child: Icon(
                          Icons.phone_in_talk_outlined,
                          color: colors.primary,
                          size: 15.sp,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(5.h),
                    decoration: BoxDecoration(
                      color: colors.onSurface.withValues(alpha: .05),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${game.standardTime} STANDARD",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 10.sp,
                          ),
                        ),
                        Text(
                          "${game.extensionTime} EXTENSION",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(5.h),
                    decoration: BoxDecoration(
                      color: status == 'DONE'
                          ? Colors.purple
                          : status == 'ACTIVE'
                          ? Colors.green
                          : Colors.orange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Start Time: ${DateFormat('hh:mm a').format(parseGameTime(game.startingTime))}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.appWhite,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          children: [
                            InkWell(
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              focusColor: Colors.transparent,

                              onTap: () {
                                showSnackPopup(context, game.snackList);
                              },
                              child: Row(
                                children: [
                                  Text(
                                    '${snacksCount} snacks ',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: colors.onSurfaceVariant,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 9.sp,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹$snacksPrice',
                        style: TextStyle(
                          color: cyan,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _actionButton(context, Icons.edit_outlined, onEdit),
                      SizedBox(width: 8.w),
                      _actionButton(context, Icons.delete_outline, onDelete),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  DateTime parseGameTime(String time) {
    try {
      return DateFormat('HH:mm').parseStrict(time);
    } catch (_) {
      return DateFormat('hh:mm a').parseStrict(time);
    }
  }

  Widget _actionButton(
    BuildContext context,
    IconData icon,
    VoidCallback? onTap,
  ) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: 30.h,
      height: 30.h,
      child: Material(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Icon(icon, color: colors.onSurfaceVariant, size: 16.sp),
        ),
      ),
    );
  }

  String getGameStatus(GameDailyModel game) {
    try {
      DateTime startTime;

      try {
        startTime = DateFormat('HH:mm').parseStrict(game.startingTime);
      } catch (_) {
        startTime = DateFormat('hh:mm a').parseStrict(game.startingTime);
      }

      int getMinutes(String time) {
        final value = int.tryParse(time.split(' ').first) ?? 0;

        if (time.toLowerCase().contains('hour') ||
            time.toLowerCase().contains('hr')) {
          return value * 60;
        }

        return value;
      }

      final totalMinutes =
          getMinutes(game.standardTime) + getMinutes(game.extensionTime);

      final now = DateTime.now();

      final sessionStart = DateTime(
        now.year,
        now.month,
        now.day,
        startTime.hour,
        startTime.minute,
      );

      final sessionEnd = sessionStart.add(Duration(minutes: totalMinutes));

      if (now.isBefore(sessionStart)) {
        return 'UPCOMING';
      } else if (now.isBefore(sessionEnd)) {
        return 'ACTIVE';
      } else {
        return 'DONE';
      }
    } catch (e) {
      log('Game status error: $e');
      return 'UPCOMING';
    }
  }

  void showSnackPopup(
    BuildContext context,
    List<SnackSelectionModel> snackList,
  ) {
    final colors = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) {
        return Dialog(
          alignment: Alignment.center,
          insetPadding: EdgeInsets.symmetric(horizontal: 60.w),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: 220.w,
            height: 150.h,
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.5),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),

            child: snackList.isEmpty
                ? const Center(child: Text('No snacks'))
                : ListView.separated(
                    padding: EdgeInsets.all(10.w),
                    itemCount: snackList.length,
                    separatorBuilder: (_, _) => SizedBox(height: 8.h),
                    itemBuilder: (context, index) {
                      final snack = snackList[index];

                      return Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: SizedBox(
                              height: 38.h,
                              width: 38.w,
                              child:
                                  snack.snackPhoto.isNotEmpty &&
                                      File(snack.snackPhoto).existsSync()
                                  ? Image.file(
                                      File(snack.snackPhoto),
                                      fit: BoxFit.cover,
                                    )
                                  : Icon(
                                      Icons.fastfood_outlined,
                                      color: colors.onSurface,
                                    ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              snack.snackname,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: colors.onSurface,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            'x ${snack.bookedCount}',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: colors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
