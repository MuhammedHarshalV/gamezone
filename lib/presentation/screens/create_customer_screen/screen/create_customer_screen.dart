import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/add_customer_controller/add_customer_controller.dart';

import 'package:gamezone/core/themes/colors.dart';
import 'package:gamezone/presentation/common_widgets/glass_container.dart';
import 'package:gamezone/presentation/screens/create_customer_screen/widget/customer_details_card.dart';
import 'package:gamezone/presentation/screens/create_customer_screen/widget/game_selection_card.dart';
import 'package:gamezone/presentation/screens/create_customer_screen/widget/ledger_widget_card.dart';
import 'package:gamezone/presentation/screens/create_customer_screen/widget/ps_selelcted_card.dart';
import 'package:gamezone/presentation/screens/create_customer_screen/widget/search_contact_card.dart';
import 'package:gamezone/presentation/screens/create_customer_screen/widget/snack_selelction_card.dart';
import 'package:gamezone/presentation/screens/create_customer_screen/widget/time_selection_card.dart';

// -----------------------------------------------------------------------------
// Screen
// -----------------------------------------------------------------------------

class CreateCustomerScreen extends ConsumerWidget {
  const CreateCustomerScreen({super.key});

  static const Color _warning = Color(0xFFE0A12D);

  Color _borderColor(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface.withValues(alpha: .15);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final customerState = ref.watch(addCustomerProvider);
    final customerController = ref.read(addCustomerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            InkWell(
              focusColor: Colors.transparent,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              onTap: () {
                Navigator.pop(context);
              },
              child: GlassContainer(
                padding: const EdgeInsets.all(8),
                borderRadius: BorderRadius.circular(360),
                border: Border.all(color: AppColors.appWhite),
                child: Icon(
                  Icons.arrow_back_ios_new_sharp,
                  color: AppColors.appWhite,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Arena World',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        toolbarHeight: 70.0,
        elevation: 0,
        foregroundColor: Colors.white,

        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A2980), Color(0xFF26D0CE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldLabel(
                'SEARCH CUSTOMER',
                isRequired: false,
                context: context,
              ),
              SizedBox(height: 6.h),
              SearchContactCard(),
              SizedBox(height: 24.h),
              _buildFieldLabel(
                'CUSTOMER DETAILS',
                isRequired: true,
                context: context,
              ),
              SizedBox(height: 6.h),
              CustomerDetailsCard(),
              SizedBox(height: 24.h),
              InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,

                onTap: () {
                  if (customerState.customerName.isNotEmpty &&
                      customerState.customerPhone.toString().isNotEmpty) {
                    customerController.saveContact(
                      customerState.customerName,
                      customerState.customerPhone.toString(),
                      context,
                    );
                  }
                },
                child: Container(
                  height: 50.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Save Customer',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24.h),

              PsSelectorWidget(),
              SizedBox(height: 24.h),
              _buildFieldLabel(
                'GAME & ALLOCATION',
                isRequired: true,
                context: context,
              ),
              SizedBox(height: 6.h),

              GameSelectionCard(),
              SizedBox(height: 24.h),
              LaunchScheduleWidget(),
              SizedBox(height: 24.h),
              _buildSectionTitle(
                context,
                '03',
                'SNACKS & DRINKS',
                'OPTIONAL',
                suffixColor: _warning,
              ),
              SnacksListCard(),
              SizedBox(height: 24.h),

              _buildSectionTitle(context, '04', 'BILL SUMMARY', 'ESTIMATED'),
              LedgerWidget(),
              const SizedBox(height: 16),

              _buildInfoBanner(context),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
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
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () async {
                    final success = await ref
                        .read(addCustomerProvider.notifier)
                        .saveCustomer(context: context);

                    if (!context.mounted) return;

                    if (success) {
                      Navigator.pop(context);
                    }
                  },
                  icon: customerState.isCustomerSave
                      ? null
                      : Icon(Icons.check_circle_outline, size: 18),
                  label: customerState.isCustomerSave
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.appWhite,
                          ),
                        )
                      : Text('Create Customer'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: AppColors.appWhite,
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
      ),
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
          fontSize: 13.sp,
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
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Text(
            suffix,
            style: TextStyle(
              color: suffixColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.secondary.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colors.secondary, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Please collect the total session amount externally.",
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 12.sp,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
