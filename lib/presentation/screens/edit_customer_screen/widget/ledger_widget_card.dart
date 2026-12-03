import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gamezone/controller/edit_customer_controller/edit_customer_controller.dart';
import 'package:gamezone/models/hive_game_model.dart';

class EditLedgerWidget extends ConsumerWidget {
  final GameDailyModel game;
  const EditLedgerWidget({super.key, required this.game});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Replace with your actual snack selection provider.
    final snacks = ref.watch(editCustomerProvider(game));
    final standardPrice = snacks.standardPrice;

    // Extension price
    final extensionPrice = snacks.extensionPrice;

    // Total snack price
    final snackTotal = snacks.snackList.fold<int>(
      0,
      (total, snack) => total + (snack.snackPrice * snack.bookedCount),
    );

    // Final rate
    final finalRate = standardPrice + extensionPrice + snackTotal;

    return _panel(
      context,
      Column(
        children: [
          _buildLedgerRow(
            context,
            'Game session',
            '${snacks.standardTime} minutes',
            snacks.standardPrice.toString(),
          ),
          const SizedBox(height: 14),

          _buildLedgerRow(
            context,
            'Extension',
            '${snacks.extensionTime}  minutes',
            snacks.extensionPrice.toString(),
          ),
          const SizedBox(height: 14),

          _buildLedgerRow(
            context,
            'Snacks & drinks',
            '${(snacks.snackList.fold<int>(0, (total, snack) => total + snack.bookedCount))} items',
            snacks.snackList.fold<String>(
              '0',
              (total, snack) =>
                  (int.parse(total) + (snack.snackPrice * snack.bookedCount))
                      .toString(),
            ),
          ),
          const SizedBox(height: 14),

          Divider(color: Theme.of(context).colorScheme.onSurface, thickness: 1),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL ESTIMATE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Final amount',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                finalRate.toString(),
                style: const TextStyle(
                  color: Colors.deepOrangeAccent,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerRow(
    BuildContext context,
    String title,
    String subtitle,
    String price,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          price,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _panel(BuildContext context, Widget child, {EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .15),
        ),
      ),
      child: child,
    );
  }
}
