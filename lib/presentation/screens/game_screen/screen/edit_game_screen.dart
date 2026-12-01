import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:gamezone/controller/edit_game_controller/edit_game_controller.dart';
import 'package:gamezone/core/themes/colors.dart';
import 'package:gamezone/presentation/common_widgets/glass_container.dart';
import 'package:gamezone/presentation/screens/game_screen/widget/amount_card.dart';
import 'package:gamezone/presentation/screens/game_screen/widget/edit_image_card.dart';

class EditGameScreen extends ConsumerWidget {
  final int index;
  const EditGameScreen({super.key, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    //controller
    final editGameController = ref.read(editGameProvider(index).notifier);
    final editGameState = ref.watch(editGameProvider(index));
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
            _buildFieldLabel('NAME', isRequired: true, context: context),
            SizedBox(height: 6.h),
            TextFormField(
              controller: editGameController.gameNameController,
              onChanged: (value) {
                editGameController.updateState(gameName: value);
              },
              style: TextStyle(
                fontFamily: "Notche",
                fontSize: 13.5.h,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hint: Text(
                  'Enter Game Name...',
                  style: TextStyle(
                    fontFamily: "Notche",
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: .35),
                  ),
                ),
                prefixIcon: Icon(
                  Icons.sports_esports_rounded,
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
            EditImageCard(index: index),
            SizedBox(height: 20.h),
            _buildFieldLabel(
              'STANDARD GAMING RATES',
              isRequired: true,
              context: context,
            ),
            SizedBox(height: 6.h),
            // const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: RateCard(
                    title: '30 Min Price',
                    price: editGameState.standard30Price.toString(),
                    controller: editGameController.standard30Controller,
                    onChanged: (p0) {
                      editGameController.updateState(standard30: p0);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RateCard(
                    title: '1 Hour Price',
                    price: editGameState.standard60Price.toString(),
                    controller: editGameController.standard60Controller,
                    onChanged: (p0) {
                      editGameController.updateState(standard60: p0);
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            _buildFieldLabel(
              'EXTENSION RATES',
              isRequired: true,
              context: context,
            ),
            SizedBox(height: 6.h),
            // const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: RateCard(
                    title: '30 Min Price',
                    price: editGameState.extension30Price.toString(),
                    controller: editGameController.extension30Controller,
                    onChanged: (p0) {
                      editGameController.updateState(extension30: p0);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RateCard(
                    title: '1 Hour Price',
                    price: editGameState.extension60Price.toString(),
                    controller: editGameController.extension60Controller,
                    onChanged: (p0) {
                      editGameController.updateState(extension60: p0);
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
                onPressed: () async {
                  final result = await editGameController.updateGame(
                    context,
                    key: editGameState.key,
                  );
                  if (result) {
                    Navigator.pop(context, true);
                  }
                },
                icon: Icon(
                  Icons.add_circle_outline,
                  color: colorScheme.onSurface,
                  size: 20,
                ),
                label: Text(
                  'UPDATE GAME',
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
