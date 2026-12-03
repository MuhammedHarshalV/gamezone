import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gamezone/controller/edit_customer_controller/edit_customer_controller.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:intl/intl.dart';

class EditLaunchScheduleWidget extends ConsumerWidget {
  final GameDailyModel game;
  const EditLaunchScheduleWidget({super.key, required this.game});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editCustomerProvider(game));
    final controller = ref.read(editCustomerProvider(game).notifier);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isInstant = state.timeType == 'instant';

    String displayTime = '';

    if (state.startTime.isNotEmpty) {
      final parsedTime = DateFormat('HH:mm').parse(state.startTime);
      displayTime = DateFormat('HH:mm / hh:mm a').format(parsedTime);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.access_time_rounded, color: colors.primary, size: 20),
              const SizedBox(width: 9),
              Text(
                'LAUNCH SCHEDULE',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildTimeOption(
                  context: context,
                  title: 'INSTANT',
                  subtitle: state.startTime.isEmpty
                      ? 'NOW'
                      : 'NOW ${state.startTime}',
                  icon: Icons.bolt_rounded,
                  isSelected: isInstant,
                  onTap: () {
                    controller.setInstantTime();
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _buildTimeOption(
                  context: context,
                  title: 'CUSTOM TIME',
                  subtitle:
                      state.timeType == 'custom' && state.startTime.isNotEmpty
                      ? displayTime
                      : 'Select time',
                  icon: Icons.tune_rounded,
                  isSelected: !isInstant,
                  onTap: () async {
                    final initialTime = state.startTime.isNotEmpty
                        ? DateFormat('HH:mm').parse(state.startTime)
                        : DateTime.now();

                    final selectedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: initialTime.hour,
                        minute: initialTime.minute,
                      ),
                      builder: (context, child) {
                        return Theme(
                          data: theme.copyWith(colorScheme: colors),
                          child: child!,
                        );
                      },
                    );

                    if (selectedTime != null) {
                      final formattedTime =
                          '${selectedTime.hour.toString().padLeft(2, '0')}:'
                          '${selectedTime.minute.toString().padLeft(2, '0')}';

                      controller.setCustomTime(formattedTime);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeOption({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    final backgroundColor = isSelected
        ? colors.primaryContainer
        : colors.surfaceContainerHighest;

    final foregroundColor = isSelected
        ? colors.onPrimaryContainer
        : colors.onSurface;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 108,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? colors.primary
                  : colors.onSurface.withValues(alpha: .15),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  Icon(icon, size: 20, color: foregroundColor),
                ],
              ),

              const Spacer(),

              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
