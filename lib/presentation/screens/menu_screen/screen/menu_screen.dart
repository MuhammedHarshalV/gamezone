import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/_menu_controller/menu_controller.dart';
import 'package:gamezone/core/themes/colors.dart';
import 'package:gamezone/presentation/common_widgets/glass_container.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gamezone/presentation/screens/game_screen/screen/add_game_screen.dart';
import 'package:gamezone/presentation/screens/snack_screen/screen/add_snack_screen.dart';
import 'package:gamezone/presentation/screens/menu_screen/widget/game_card.dart';
import 'package:gamezone/presentation/screens/menu_screen/widget/snack_card.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuState = ref.watch(menuProvider);
    final menuController = ref.read(menuProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            InkWell(
              focusColor: Colors.transparent,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              onTap: () {
                Navigator.pop(context);
              },
              child: GlassContainer(
                padding: const EdgeInsets.all(8),
                borderRadius: BorderRadius.circular(360),
                border: Border.all(color: AppColors.appWhite),
                child: Icon(
                  Icons.arrow_back_ios_new_sharp,
                  color: AppColors.appWhite,
                  size: 24,
                ),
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
        toolbarHeight: 70.0,
        elevation: 0,
        foregroundColor: Colors.white,

        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A2980), Color(0xFF26D0CE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
          ),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          await menuController.getMenuData();
        },

        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      focusColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddGameScreen(),
                          ),
                        );
                      },
                      child: _buildAddButton(
                        context: context,
                        icon: Icons.gamepad_outlined,
                        label: '+ ADD GAME',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      focusColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddSnackScreen(),
                          ),
                        );
                      },
                      child: _buildAddButton(
                        context: context,
                        icon: Icons.fastfood_outlined,
                        label: '+ ADD\nSNACK',
                        isMultiLine: true,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      focusColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      onTap: () {
                        menuController.updateState(gameORsnack: 0);
                      },
                      child: _buildStatusCard(
                        context: context,
                        icon: Icons.gamepad,
                        title: 'GAMES',
                        subtitle: ' ${menuState.gameList.length} Available',
                        badgeText: menuState.gameORsnack == 0
                            ? 'ACTIVE'
                            : "GAME",
                        isActive: menuState.gameORsnack == 0
                            ? true
                            : false, // Triggers the glowing cyan border
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      focusColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      onTap: () {
                        menuController.updateState(gameORsnack: 1);
                      },
                      child: _buildStatusCard(
                        context: context,
                        icon: Icons.local_cafe_outlined,
                        title: 'SNACKS',
                        subtitle: ' ${menuState.snackList.length} Available',
                        badgeText: menuState.gameORsnack == 1
                            ? "ACTICE"
                            : 'STORE',
                        isActive: menuState.gameORsnack == 1 ? true : false,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => menuState.gameORsnack == 0
                    ? GameCard(index: index)
                    : SnackCard(index: index),
                separatorBuilder: (context, index) => SizedBox(height: 5.h),
                itemCount: menuState.gameORsnack == 0
                    ? menuState.gameList.length
                    : menuState.snackList.length,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    bool isMultiLine = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFF1F8FC);

    final accentColor = isDark
        ? const Color(0xFF4DD0E1)
        : const Color(0xFF00838F);

    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFB2DFDB);

    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: accentColor, size: 20.h),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                label,
                textAlign: isMultiLine ? TextAlign.left : TextAlign.center,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget for the Bottom Row Status Cards ---

  Widget _buildStatusCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String badgeText,
    required bool isActive,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final accentColor = isDark
        ? const Color(0xFF4DD0E1)
        : const Color(0xFF00838F);

    final titleColor = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF1E293B);

    final subtitleColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    final backgroundColor = isActive
        ? (isDark ? const Color(0xFF172F3A) : const Color(0xFFE8F8FA))
        : (isDark ? const Color(0xFF1E293B) : Colors.white);

    final borderColor = isActive
        ? accentColor.withValues(alpha: 0.7)
        : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));

    return Container(
      height: 145,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: isActive
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF1B3944), const Color(0xFF172F3A)]
                    : [const Color(0xFFF0FCFD), const Color(0xFFDDF5F7)],
              )
            : null,
        color: isActive ? null : backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: isActive ? 1.4 : 1),
        boxShadow: [
          BoxShadow(
            color: isActive
                ? accentColor.withValues(alpha: isDark ? 0.15 : 0.12)
                : Colors.black.withValues(alpha: isDark ? 0.08 : 0.035),
            blurRadius: isActive ? 14 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isActive
                      ? accentColor.withValues(alpha: 0.13)
                      : (isDark
                            ? const Color(0xFF111827)
                            : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: isActive ? accentColor : subtitleColor,
                  size: 21,
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? accentColor.withValues(alpha: 0.13)
                      : (isDark
                            ? const Color(0xFF111827)
                            : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isActive) ...[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      badgeText,
                      style: TextStyle(
                        color: isActive ? accentColor : subtitleColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Spacer(),

          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: subtitleColor,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
