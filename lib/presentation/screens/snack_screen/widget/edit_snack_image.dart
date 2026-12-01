import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:gamezone/controller/edit_snack_controller/edit_snack_controller.dart';
import 'package:gamezone/core/services/image_helper/image_helper.dart';

import 'package:image_picker/image_picker.dart';

class EditSnackImage extends ConsumerWidget {
  final int index;
  const EditSnackImage({super.key, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final editSnackController = ref.read(editSnacksProvider(index).notifier);
    final editSnackState = ref.watch(editSnacksProvider(index));
    return InkWell(
      splashColor: Colors.transparent,
      focusColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,

      onTap: () async {
        final XFile? image = await ImageHelper.pickImage(context: context);
        if (image == null) return;

        //  Step 4 — Save to controller
        editSnackController.updateSnackImage(image.path);
      },
      child: Container(
        height: 200.h,
        width: double.infinity,

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: .05),
          ),
          gradient: RadialGradient(
            colors: isDark
                ? [
                    colorScheme.primary.withValues(alpha: 0.15),
                    Colors.transparent,
                  ]
                : [
                    colorScheme.primary.withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
            radius: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child:
              editSnackState.snackImage.isNotEmpty &&
                  File(editSnackState.snackImage).existsSync()
              ? Image.file(
                  File(editSnackState.snackImage),
                  width: double.infinity,
                  height: 200.h,
                  fit: BoxFit.fitWidth,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildUploadPlaceholder(context);
                  },
                )
              : _buildUploadPlaceholder(context),
        ),
      ),
    );
  }

  Widget _buildUploadPlaceholder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2A2D39) : const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.cloud_upload_outlined,
            color: colorScheme.primary,
            size: 28,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Upload Snack Photo',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'PNG, JPG, JPEG, WEBP files',
          style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
        ),
      ],
    );
  }
}
