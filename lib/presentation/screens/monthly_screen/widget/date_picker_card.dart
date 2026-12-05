import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gamezone/controller/monthly_controller/monthly_controller.dart';

class DateSelectorWidget extends ConsumerWidget {
  const DateSelectorWidget({super.key});

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static final List<String> _years = List.generate(
    3360 - 2026 + 1,
    (index) => (2026 + index).toString(),
  );
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(monthlyGameProvider);

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: _buildDropdownSection(
            context: context,
            label: 'MONTH',
            value: state.selectedMonth,
            items: _months,
            onChanged: (newValue) {
              if (newValue != null) {
                ref.read(monthlyGameProvider.notifier).changeMonth(newValue);
              }
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 4,
          child: _buildDropdownSection(
            context: context,
            label: 'YEAR',
            value: state.selectedYear,
            items: _years,
            onChanged: (newValue) {
              if (newValue != null) {
                ref.read(monthlyGameProvider.notifier).changeYear(newValue);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownSection({
    required BuildContext context,
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.primary.withValues(alpha: 0.4)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : null,
              isExpanded: true,
              dropdownColor: colors.surfaceContainerHighest,
              icon: Icon(Icons.keyboard_arrow_down, color: colors.primary),
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              onChanged: onChanged,
              items: items.map((item) {
                return DropdownMenuItem<String>(value: item, child: Text(item));
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
