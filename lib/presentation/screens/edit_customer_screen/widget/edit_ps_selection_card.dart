import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/edit_customer_controller/edit_customer_controller.dart';
import 'package:gamezone/models/hive_game_model.dart';

class EditPsSelectionCard extends ConsumerWidget {
  final GameDailyModel game;
  const EditPsSelectionCard({super.key, required this.game});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final state = ref.watch(editCustomerProvider(game));

    final availablePs = ref
        .read(editCustomerProvider(game).notifier)
        .getAvailablePs();

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          _buildItem(context, ref, 'PS1', availablePs, state.psName),
          SizedBox(width: 10.w),
          _buildItem(context, ref, 'PS2', availablePs, state.psName),
          SizedBox(width: 10.w),
          _buildItem(context, ref, 'PS3', availablePs, state.psName),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    WidgetRef ref,
    String value,
    List<String> availablePs,
    String selectedPs,
  ) {
    final colors = Theme.of(context).colorScheme;

    final isAvailable = availablePs.contains(value);
    final isSelected = selectedPs == value;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: isAvailable
            ? () {
                ref
                    .read(editCustomerProvider(game).notifier)
                    .updatePsName(value);
              }
            : null,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 5.h),
          decoration: BoxDecoration(
            color: !isAvailable
                ? colors.surface.withValues(alpha: 0.4)
                : isSelected
                ? colors.primary
                : colors.surface,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isSelected && isAvailable
                  ? colors.primary
                  : colors.outline.withValues(alpha: 0.3),
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  color: !isAvailable
                      ? colors.onSurface.withValues(alpha: 0.35)
                      : isSelected
                      ? colors.onPrimary
                      : colors.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                isAvailable ? 'Available' : 'Booked',
                style: TextStyle(
                  color: !isAvailable
                      ? colors.error
                      : isSelected
                      ? colors.onPrimary
                      : colors.onSurfaceVariant,
                  fontSize: 9.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
