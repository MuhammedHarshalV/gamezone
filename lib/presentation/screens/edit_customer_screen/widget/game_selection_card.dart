import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:gamezone/controller/edit_customer_controller/edit_customer_controller.dart';
import 'package:gamezone/models/hive_game_model.dart';

class EditGameSelectionCard extends ConsumerWidget {
  final GameDailyModel game;
  const EditGameSelectionCard({super.key, required this.game});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final customerState = ref.watch(editCustomerProvider(game));
    final customerController = ref.read(editCustomerProvider(game).notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // GAME SELECT HEADER
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            customerController.updateState(
              isDropdownOpen: !customerState.isDropdownOpen,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.onSurface.withValues(alpha: .05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colors.onSurface.withValues(alpha: .15),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48.h,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      customerState.selectedGame.isNotEmpty &&
                          File(
                            customerState.selectedGame.first.gameImage,
                          ).existsSync()
                      ? Image.file(
                          File(customerState.selectedGame.first.gameImage),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.sports_esports,
                              color: colors.primary,
                              size: 19,
                            );
                          },
                        )
                      : Icon(
                          Icons.sports_esports,
                          color: colors.onSurfaceVariant,
                          size: 25,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerState.selectedGame.isNotEmpty
                            ? customerState.selectedGame.first.gameName
                            : 'Select a game',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        customerState.selectedGame.isEmpty
                            ? 'Choose your game'
                            : 'Game selected successfully',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  customerState.isDropdownOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),

        // GAME DROPDOWN
        if (customerState.isDropdownOpen) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 200.h),
            child: Container(
              decoration: BoxDecoration(
                color: colors.onSurface.withValues(alpha: .05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.onSurface.withValues(alpha: .15),
                ),
              ),
              child: customerState.gameList.isEmpty
                  ? Center(
                      child: Text(
                        'No games available',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(8),
                      shrinkWrap: true,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: customerState.gameList.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.65,
                          ),
                      itemBuilder: (context, index) {
                        final game = customerState.gameList[index];

                        final isSelected =
                            customerState.gameName == game.gameName;

                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            customerController.updateState(
                              gameName: game.gameName,
                              standardTime: '30 min',
                              standardPrice: game.standard30Price,
                              extensionTime: '00 min',
                              extensionPrice: 0,
                              isDropdownOpen: !customerState.isDropdownOpen,
                              selectedGame: [game],
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colors.primary.withValues(alpha: .10)
                                  : colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? colors.primary
                                    : colors.outlineVariant,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      height: 34.h,
                                      width: 34.h,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        color: colors.primary.withValues(
                                          alpha: .10,
                                        ),
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child:
                                          game.gameImage.isNotEmpty &&
                                              File(game.gameImage).existsSync()
                                          ? Image.file(
                                              File(game.gameImage),
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return Icon(
                                                      Icons.sports_esports,
                                                      color: colors.primary,
                                                      size: 19,
                                                    );
                                                  },
                                            )
                                          : Icon(
                                              Icons.sports_esports,
                                              color: colors.primary,
                                              size: 19,
                                            ),
                                    ),
                                    if (isSelected)
                                      Icon(
                                        Icons.check_circle,
                                        color: colors.primary,
                                        size: 19,
                                      )
                                    else
                                      Icon(
                                        Icons.circle_outlined,
                                        color: colors.onSurfaceVariant
                                            .withValues(alpha: .4),
                                        size: 19,
                                      ),
                                  ],
                                ),

                                Text(
                                  game.gameName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],

        // TIME SELECTION
        if (customerState.selectedGame.isNotEmpty) ...[
          const SizedBox(height: 16),

          Text(
            'SESSION TIME',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: 0.3,
            ),
          ),

          const SizedBox(height: 10),

          // STANDARD TIME
          _buildTimeDropdown(
            context: context,
            title: 'Standard time',
            value: customerState.standardTime,
            options: ['30 min', '60 min'],
            onChanged: (value) {
              final price = value == '30 min'
                  ? customerState.selectedGame.first.standard30Price
                  : customerState.selectedGame.first.standard60Price;

              customerController.updateState(
                standardTime: value,
                standardPrice: price,
              );
            },
          ),

          const SizedBox(height: 10),

          // EXTENSION TIME
          _buildTimeDropdown(
            context: context,
            title: 'Extension time',
            value: customerState.extensionTime,
            options: ['00 min', '30 min', '60 min'],
            onChanged: (value) {
              final price = value == '30 min'
                  ? customerState.selectedGame.first.extension30Price
                  : value == '00 min'
                  ? 0
                  : customerState.selectedGame.first.extension60Price;

              customerController.updateState(
                extensionTime: value,
                extensionPrice: price,
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildTimeDropdown({
    required BuildContext context,
    required String title,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: colors.onSurface.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.onSurface.withValues(alpha: .15)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: options.contains(value) ? value : options.first,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: colors.onSurfaceVariant,
              ),
              dropdownColor: colors.surface,
              items: options.map((time) {
                return DropdownMenuItem(value: time, child: Text(time));
              }).toList(),
              onChanged: (newValue) {
                if (newValue != null) {
                  onChanged(newValue);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
