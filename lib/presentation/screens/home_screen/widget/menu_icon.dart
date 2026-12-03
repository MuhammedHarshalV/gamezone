import 'package:gamezone/core/themes/colors.dart';
import 'package:gamezone/presentation/common_widgets/glass_container.dart';
import 'package:gamezone/presentation/screens/menu_screen/screen/menu_screen.dart';
import 'package:flutter/material.dart';

class MenuIcon extends StatelessWidget {
  const MenuIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MenuScreen()),
          );
        },
        child: GlassContainer(
          width: 40,
          height: 40,

          borderRadius: BorderRadius.circular(360),
          color: Colors.white.withValues(alpha: 0.15),
          child: ClipOval(
            child: Icon(
              Icons.menu_outlined,
              color: AppColors.appWhite,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
