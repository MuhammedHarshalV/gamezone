import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/_menu_controller/menu_controller.dart';
import 'package:gamezone/controller/add_snack_controller/add_snack_controller.dart';
import 'package:gamezone/presentation/screens/snack_screen/screen/edit_snack_screen.dart';

class SnackCard extends ConsumerWidget {
  final int index;
  const SnackCard({Key? key, required this.index}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final innerColor = isDark
        ? const Color(0xFF111827)
        : const Color(0xFFF1F5F9);
    final titleColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final secondaryColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);

    const accentColor = Color(0xFFFFB938);
    final menuState = ref.watch(menuProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          // Snack Image
          Container(
            width: 60.h,
            height: 60.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: innerColor,
              border: const Border(
                bottom: BorderSide(color: accentColor, width: 3),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child:
                  menuState.snackList[index].snackPhoto.isNotEmpty &&
                      File(menuState.snackList[index].snackPhoto).existsSync()
                  ? Image.file(
                      File(menuState.snackList[index].snackPhoto),
                      width: 60.h,
                      height: 60.h,
                      fit: BoxFit.cover,
                    )
                  : Icon(
                      Icons.image_not_supported_outlined,
                      color: secondaryColor,
                      size: 25,
                    ),
            ),
          ),

          SizedBox(width: 14.w),

          // Snack Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      menuState.snackList[index].snackname,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF3B3320)
                            : const Color(0xFFFFF4D6),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        'SNACK',
                        style: TextStyle(
                          color: Color(0xFFB7791F),
                          fontSize: 9.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 9.h),

                Row(
                  children: [
                    Text(
                      '₹${menuState.snackList[index].snackPrice}',
                      style: TextStyle(
                        color: Color(0xFF00AFC2),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(width: 9.h),

                    Container(width: 1, height: 13.h, color: borderColor),

                    SizedBox(width: 9.w),

                    const Icon(Icons.circle, color: Color(0xFF00AFC2), size: 7),

                    SizedBox(width: 5.w),

                    Flexible(
                      child: Text(
                        'Available',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 11.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          // Edit / Delete Buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildActionButton(
                icon: Icons.edit_outlined,
                background: innerColor,
                iconColor: secondaryColor,
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditSnackScreen(index: index),
                    ),
                  );

                  if (result == true) {
                    await ref.read(menuProvider.notifier).getSnacks();
                  }
                },
              ),

              SizedBox(width: 7.w),

              InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                onTap: () {},
                child: _buildActionButton(
                  onPressed: () async {
                    final confirm = await showDeleteConfirmation(context);

                    if (confirm) {
                      ref.read(snacksProvider.notifier).deleteSnack(index);
                      ref.read(menuProvider.notifier).getSnacks();
                    }
                  },
                  icon: Icons.delete_outline,
                  background: innerColor,
                  iconColor: const Color(0xFFE57373),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color background,
    required Color iconColor,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 32.h,
      height: 32.h,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: IconButton(
        icon: Icon(icon, color: iconColor, size: 16),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    );
  }

  Future<bool> showDeleteConfirmation(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.delete_outline, color: Color(0xFFE57373)),
              const SizedBox(width: 10),
              Text(
                'Delete Snack?',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to delete this snack? This action cannot be undone.',
            style: TextStyle(
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE05252),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}
