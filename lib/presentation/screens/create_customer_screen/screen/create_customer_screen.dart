import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// -----------------------------------------------------------------------------
// Local screen state
// -----------------------------------------------------------------------------

final runtimeProvider = StateProvider<int>((ref) => 60);
final extensionProvider = StateProvider<int>((ref) => 30);
final launchTypeProvider = StateProvider<String>((ref) => 'instant');

final snackQuantitiesProvider =
    StateNotifierProvider<SnackNotifier, Map<int, int>>((ref) {
      return SnackNotifier();
    });

class SnackNotifier extends StateNotifier<Map<int, int>> {
  SnackNotifier() : super({0: 2, 1: 1, 2: 0, 3: 0});

  void increment(int index) {
    state = {...state, index: (state[index] ?? 0) + 1};
  }

  void decrement(int index) {
    final currentQuantity = state[index] ?? 0;
    if (currentQuantity > 0) {
      state = {...state, index: currentQuantity - 1};
    }
  }
}

// -----------------------------------------------------------------------------
// Screen
// -----------------------------------------------------------------------------

class CreateCustomerScreen extends ConsumerWidget {
  const CreateCustomerScreen({super.key});

  static const Color _accent = Color(0xFF00AFC4);
  static const Color _purple = Color(0xFF7048C8);
  static const Color _warning = Color(0xFFE0A12D);

  static const List<Map<String, dynamic>> _snacks = [
    {'name': 'Red Bull Energy', 'price': 3.50},
    {'name': 'Doritos Nacho Cheese', 'price': 2.50},
    {'name': 'Nitro Cold Brew', 'price': 4.00},
    {'name': 'Monster Ultra Zero', 'price': 3.50},
  ];

  Color _muted(BuildContext context) =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  Color _cardColor(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerLow;

  Color _borderColor(BuildContext context) =>
      Theme.of(context).colorScheme.outlineVariant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text(
          'NEW SESSION',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          tooltip: 'Go back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Help',
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Help information is not connected yet.'),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: colors.primaryContainer,
              child: Icon(
                Icons.person,
                size: 19,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldLabel(
                'CUSTOMER DETAILS',
                isRequired: true,
                context: context,
              ),
              SizedBox(height: 6.h),
              _buildCustomerDetails(context),
              const SizedBox(height: 24),
              _buildFieldLabel(
                'GAME & ALLOCATION',
                isRequired: true,
                context: context,
              ),
              SizedBox(height: 6.h),

              _buildGameAllocation(context, ref),
              const SizedBox(height: 24),

              _buildSectionTitle(
                context,
                '03',
                'SNACKS & DRINKS',
                'OPTIONAL',
                suffixColor: _warning,
              ),
              _buildSnacksList(context, ref),
              const SizedBox(height: 24),

              _buildSectionTitle(context, '04', 'BILL SUMMARY', 'ESTIMATED'),
              _buildLedger(context, ref),
              const SizedBox(height: 16),

              _buildInfoBanner(context),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomActions(context),
    );
  }

  static Widget _buildFieldLabel(
    String label, {
    bool isRequired = false,
    required BuildContext context,
  }) {
    return RichText(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
          letterSpacing: 0.3,
        ),
        children: [
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String number,
    String title,
    String suffix, {
    Color? suffixColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            number,
            style: const TextStyle(
              color: _accent,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
          Text(
            suffix,
            style: TextStyle(
              color: suffixColor ?? _muted(context),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel(BuildContext context, Widget child, {EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor(context)),
      ),
      child: child,
    );
  }

  Widget _buildCustomerDetails(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(
            context,
            Icons.person_outline,
            'Customer name',
            'Enter customer name',
          ),
          Divider(height: 24, color: colorScheme.outlineVariant),
          _buildDetailRow(
            context,
            Icons.phone_outlined,
            'Phone number',
            'Enter phone number',
            isPhone: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String hint, {
    bool isPhone = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: colorScheme.primary, size: 22),
        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),

              TextField(
                keyboardType: isPhone
                    ? TextInputType.phone
                    : TextInputType.name,
                textInputAction: isPhone
                    ? TextInputAction.done
                    : TextInputAction.next,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGameAllocation(BuildContext context, WidgetRef ref) {
    final runtime = ref.watch(runtimeProvider);
    final extension = ref.watch(extensionProvider);
    final launchType = ref.watch(launchTypeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SELECTED GAME',
          style: TextStyle(
            color: _muted(context),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        _panel(
          context,
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.sports_esports,
                  color: _muted(context),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select a game',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Game details will appear here',
                      style: TextStyle(color: _muted(context), fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: _muted(context)),
            ],
          ),
        ),
        const SizedBox(height: 18),

        Text(
          'LAUNCH TIME',
          style: TextStyle(
            color: _muted(context),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildChoiceCard(
                context,
                title: 'Instant',
                subtitle: 'Start now',
                icon: Icons.bolt,
                selected: launchType == 'instant',
                onTap: () =>
                    ref.read(launchTypeProvider.notifier).state = 'instant',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildChoiceCard(
                context,
                title: 'Custom time',
                subtitle: 'Schedule later',
                icon: Icons.schedule,
                selected: launchType == 'custom',
                onTap: () =>
                    ref.read(launchTypeProvider.notifier).state = 'custom',
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        _buildOptionHeading(context, 'STANDARD RUNTIME'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildPriceOption(
                context,
                title: '30 minutes',
                price: '5.00',
                selected: runtime == 30,
                onTap: () => ref.read(runtimeProvider.notifier).state = 30,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildPriceOption(
                context,
                title: '60 minutes',
                price: '9.00',
                selected: runtime == 60,
                recommended: true,
                onTap: () => ref.read(runtimeProvider.notifier).state = 60,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        Row(
          children: [
            Expanded(child: _buildOptionHeading(context, 'EXTENSION')),
            Text(
              extension == 0 ? 'No extension' : '+$extension minutes',
              style: TextStyle(color: _muted(context), fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildPriceOption(
                context,
                title: 'None',
                price: '0.00',
                selected: extension == 0,
                compact: true,
                onTap: () => ref.read(extensionProvider.notifier).state = 0,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildPriceOption(
                context,
                title: '+30 min',
                price: '4.00',
                selected: extension == 30,
                compact: true,
                onTap: () => ref.read(extensionProvider.notifier).state = 30,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildPriceOption(
                context,
                title: '+60 min',
                price: '7.50',
                selected: extension == 60,
                compact: true,
                onTap: () => ref.read(extensionProvider.notifier).state = 60,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOptionHeading(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        color: _muted(context),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildChoiceCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colors.primaryContainer : _cardColor(context),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? colors.primary : _borderColor(context),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? colors.onPrimaryContainer : _muted(context),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: selected
                            ? colors.onPrimaryContainer.withOpacity(0.8)
                            : _muted(context),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceOption(
    BuildContext context, {
    required String title,
    required String price,
    required bool selected,
    required VoidCallback onTap,
    bool recommended = false,
    bool compact = false,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colors.primaryContainer : _cardColor(context),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.all(compact ? 10 : 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? colors.primary : _borderColor(context),
              width: selected ? 1.5 : 1,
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
                      style: TextStyle(
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurface,
                        fontSize: compact ? 11 : 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(Icons.check_circle, color: colors.primary, size: 16)
                  else
                    Icon(
                      Icons.circle_outlined,
                      color: _muted(context),
                      size: 16,
                    ),
                ],
              ),
              if (recommended) ...[
                const SizedBox(height: 4),
                const Text(
                  'RECOMMENDED',
                  style: TextStyle(
                    color: _purple,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
              SizedBox(height: compact ? 6 : 10),
              Text(
                price,
                style: TextStyle(
                  color: selected ? colors.primary : colors.onSurface,
                  fontSize: compact ? 13 : 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSnacksList(BuildContext context, WidgetRef ref) {
    final quantities = ref.watch(snackQuantitiesProvider);
    final totalItems = quantities.values.fold<int>(0, (sum, qty) => sum + qty);

    return _panel(
      context,
      Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Add snacks to this session',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '$totalItems selected',
                style: TextStyle(
                  color: _muted(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(_snacks.length, (index) {
            final snack = _snacks[index];
            final quantity = quantities[index] ?? 0;

            return Column(
              children: [
                if (index != 0)
                  Divider(height: 1, color: _borderColor(context)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          Icons.fastfood_outlined,
                          color: _muted(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              snack['name'] as String,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(snack['price'] as double).toStringAsFixed(2)} / unit',
                              style: const TextStyle(
                                color: _accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildQuantityControl(context, ref, index, quantity),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildQuantityControl(
    BuildContext context,
    WidgetRef ref,
    int index,
    int quantity,
  ) {
    final notifier = ref.read(snackQuantitiesProvider.notifier);
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _borderColor(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
            onPressed: quantity > 0 ? () => notifier.decrement(index) : null,
            icon: const Icon(Icons.remove, size: 16),
          ),
          SizedBox(
            width: 22,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
            onPressed: () => notifier.increment(index),
            icon: const Icon(Icons.add, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildLedger(BuildContext context, WidgetRef ref) {
    final runtime = ref.watch(runtimeProvider);
    final extension = ref.watch(extensionProvider);
    final quantities = ref.watch(snackQuantitiesProvider);

    // Demo prices. Replace these with the selected game's actual prices.
    final runtimePrice = runtime == 30 ? 5.0 : 9.0;
    final extensionPrice = extension == 30
        ? 4.0
        : extension == 60
        ? 7.5
        : 0.0;

    double snackTotal = 0;
    for (var i = 0; i < _snacks.length; i++) {
      snackTotal += (_snacks[i]['price'] as double) * (quantities[i] ?? 0);
    }

    final total = runtimePrice + extensionPrice + snackTotal;

    return _panel(
      context,
      Column(
        children: [
          _buildLedgerRow(
            context,
            'Game session',
            '$runtime minutes',
            '{runtimePrice.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 14),
          _buildLedgerRow(
            context,
            'Extension',
            extension == 0 ? 'No extension' : '$extension minutes',
            '{extensionPrice.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 14),
          _buildLedgerRow(
            context,
            'Snacks & drinks',
            '${quantities.values.fold<int>(0, (sum, qty) => sum + qty)} items',
            '{snackTotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 14),
          Divider(color: _borderColor(context), thickness: 1),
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
                      'Final amount may change',
                      style: TextStyle(color: _muted(context), fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(
                '${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: _accent,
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
                style: TextStyle(color: _muted(context), fontSize: 11),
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

  Widget _buildInfoBanner(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withOpacity(0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.secondary.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colors.secondary, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Customer notification and session-expiry reminders should be connected when the booking workflow is implemented.',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: _borderColor(context))),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Save draft is not connected yet.'),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Save draft'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Booking action is not connected yet.'),
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Create session'),
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
