import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeveloperFooter extends StatelessWidget {
  const DeveloperFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.sports_esports_rounded,
            color: colors.primary,
            size: 25.sp,
          ),
          SizedBox(height: 10.h),

          Text(
            'PANDA ENTERTAINMENTS',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),

          SizedBox(height: 12.h),

          Divider(color: colors.outline.withValues(alpha: 0.2)),

          SizedBox(height: 8.h),

          Text(
            'Developed by',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11.sp),
          ),

          SizedBox(height: 4.h),

          Text(
            'Muhammed Harshal V',
            style: TextStyle(
              color: colors.primary,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 5.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.phone_outlined,
                size: 14.sp,
                color: colors.onSurfaceVariant,
              ),
              SizedBox(width: 6.w),
              Text(
                '6282064088',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          Text(
            '© ${DateTime.now().year} Panda Entertainments',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 10.sp,
              letterSpacing: 0.4,
            ),
          ),

          SizedBox(height: 3.h),

          Text(
            'All Rights Reserved',
            style: TextStyle(
              color: colors.onSurfaceVariant.withValues(alpha: 0.7),
              fontSize: 9.sp,
            ),
          ),
        ],
      ),
    );
  }
}
