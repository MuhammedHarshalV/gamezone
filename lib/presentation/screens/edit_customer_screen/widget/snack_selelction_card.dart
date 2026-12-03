import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:gamezone/controller/edit_customer_controller/edit_customer_controller.dart';
import 'package:gamezone/models/hive_game_model.dart';

class EditSnacksListCard extends ConsumerWidget {
  final GameDailyModel game;
  const EditSnacksListCard({super.key, required this.game});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final snackState = ref.watch(editCustomerProvider(game));
    final snackController = ref.read(editCustomerProvider(game).notifier);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 300.h),
      child: Container(
        width: double.infinity,

        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.onSurface.withValues(alpha: .05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.onSurface.withValues(alpha: .15)),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add snacks to this session',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${(snackState.snackList.fold<int>(0, (total, snackState) => total + snackState.bookedCount))} selected',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              if (snackState.snackList.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.fastfood_outlined,
                        size: 30,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No snacks available',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...List.generate(snackState.snackList.length, (index) {
                  final snack = snackState.snackList[index];
                  final quantity = snack.bookedCount;

                  return Column(
                    children: [
                      if (index != 0)
                        Divider(height: 1, color: colors.outlineVariant),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child:
                                  snack.snackPhoto.isNotEmpty &&
                                      File(snack.snackPhoto).existsSync()
                                  ? Image.file(
                                      File(snack.snackPhoto),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Icon(
                                        Icons.fastfood_outlined,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    )
                                  : Icon(
                                      Icons.fastfood_outlined,
                                      color: colors.onSurfaceVariant,
                                    ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    snack.snackname,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₹${snack.snackPrice} / unit',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Quantity control
                            Container(
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: colors.outlineVariant,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 36,
                                    ),
                                    onPressed: () {
                                      snackController.decrementSnack(index);
                                    },
                                    icon: const Icon(Icons.remove, size: 16),
                                  ),

                                  SizedBox(
                                    width: 22,
                                    child: Text(
                                      '$quantity',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),

                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 36,
                                    ),
                                    onPressed: () {
                                      snackController.incrementSnack(index);
                                    },
                                    icon: const Icon(Icons.add, size: 16),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
