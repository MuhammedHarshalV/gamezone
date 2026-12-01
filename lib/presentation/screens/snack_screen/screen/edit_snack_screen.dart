import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:gamezone/controller/edit_snack_controller/edit_snack_controller.dart';
import 'package:gamezone/core/themes/colors.dart';
import 'package:gamezone/presentation/common_widgets/glass_container.dart';
import 'package:gamezone/presentation/screens/add_game_screen/widget/amount_card.dart';
import 'package:gamezone/presentation/screens/snack_screen/widget/edit_snack_image.dart';

class EditSnackScreen extends ConsumerWidget {
  final int index;
  const EditSnackScreen({super.key, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    //controller
    final editSnackController = ref.read(editSnacksProvider(index).notifier);
    final editSnackState = ref.watch(editSnacksProvider(index));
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
              'Game Zone',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('SNACK NAME', isRequired: true, context: context),
            SizedBox(height: 6.h),
            TextFormField(
              controller: editSnackController.snackNameController,
              onChanged: (value) {
                editSnackController.updateState(snackName: value);
              },
              style: TextStyle(
                fontFamily: "Notche",
                fontSize: 13.5.h,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hint: Text(
                  'Enter Snack Name...',
                  style: TextStyle(
                    fontFamily: "Notche",
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: .35),
                  ),
                ),
                prefixIcon: Icon(
                  Icons.no_food_rounded,
                  size: 20,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: .5),
                ),

                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: .05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: .15),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: .15),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            _buildFieldLabel('PHOTO', isRequired: false, context: context),
            SizedBox(height: 6.h),
            EditSnackImage(index: index),
            SizedBox(height: 20.h),
            _buildFieldLabel('ITEM RATE', isRequired: true, context: context),
            SizedBox(height: 6.h),
            // const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: RateCard(
                    title: 'Snack Price',
                    price: editSnackState.snackPrice.toString(),
                    controller: editSnackController.snackPriceController,
                    onChanged: (p0) {
                      editSnackController.updateState(snackPrice: p0);
                    },
                  ),
                ),
              ],
            ),

            SizedBox(height: 20.h),

            // // ACTION BUTTONS
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  editSnackController.updateSnack(
                    context,
                    key: editSnackState.key,
                  );
                },
                icon: Icon(
                  Icons.add_circle_outline,
                  color: colorScheme.onSurface,
                  size: 20,
                ),
                label: Text(
                  'UPDATE SNACK',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },

                label: Text(
                  'Cancel',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.onSurface.withValues(alpha: .05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            SizedBox(height: 20.h),
          ],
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
}
