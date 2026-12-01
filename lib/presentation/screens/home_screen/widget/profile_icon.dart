import 'package:gamezone/core/themes/colors.dart';
import 'package:gamezone/presentation/common_widgets/glass_container.dart';
import 'package:gamezone/presentation/screens/profile_screen/screen/menu_screen.dart';
import 'package:flutter/material.dart';

class ProfileIcon extends StatelessWidget {
  const ProfileIcon({super.key});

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

          border: Border.all(color: AppColors.appWhite, width: 1.5),
          borderRadius: BorderRadius.circular(360),
          color: Colors.white.withValues(alpha: 0.15),
          child: ClipOval(
            child: Icon(
              Icons.person_2_outlined,
              color: AppColors.appWhite,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
