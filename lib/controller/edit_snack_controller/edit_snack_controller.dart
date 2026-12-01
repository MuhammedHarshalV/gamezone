import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'package:gamezone/controller/edit_snack_controller/edit_snack_state.dart';

class EditSnacksController extends StateNotifier<EditSnacksState> {
  EditSnacksController(this.index) : super(EditSnacksState()) {
    loadSnack();
  }

  final int index;

  final TextEditingController snackNameController = TextEditingController();

  final TextEditingController snackPriceController = TextEditingController();

  // Load existing snack details
  Future<void> loadSnack() async {
    try {
      final box = await Hive.openBox('snackTable');

      final List snacks = box.get('snacks', defaultValue: []);

      if (index < 0 || index >= snacks.length) {
        log('Invalid snack index');
        return;
      }

      final snack = Map<String, dynamic>.from(snacks[index]);

      snackNameController.text = snack['snackname'] ?? '';
      snackPriceController.text = (snack['snackPrice'] ?? 0).toString();

      state = state.copyWith(
        key: snack['id'] ?? '',
        snackName: snack['snackname'] ?? '',
        snackPrice: snack['snackPrice'] ?? 0,
        snackImage: snack['snackPhoto'] ?? '',
      );

      log('Snack loaded successfully');
    } catch (e) {
      log('Error loading snack: $e');
    }
  }

  void updateState({
    bool? isSave,
    String? snackName,
    String? snackPrice,
    String? snackImage,
  }) {
    state = state.copyWith(
      isSave: isSave,
      snackName: snackName,
      snackPrice: snackPrice != null ? int.tryParse(snackPrice) ?? 0 : null,
      snackImage: snackImage,
    );
  }

  // Update snack image
  Future<void> updateSnackImage(String imagePath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      final extension = path.extension(imagePath);

      final savedPath = path.join(
        directory.path,
        'snack_image_${DateTime.now().millisecondsSinceEpoch}$extension',
      );

      await File(imagePath).copy(savedPath);

      state = state.copyWith(snackImage: savedPath);

      log('Snack image saved: $savedPath');
    } catch (e) {
      log('Error saving snack image: $e');
    }
  }

  // Validate snack
  bool validateSnack(BuildContext context) {
    String message = '';

    if (state.snackName.trim().isEmpty) {
      message = 'Please enter Snack name';
    } else if (state.snackPrice <= 0) {
      message = 'Please enter Snack price';
    }

    if (message.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Center(
            child: Text(
              'Required Fields',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      return false;
    }

    return true;
  }

  // Update existing snack in Hive
  Future<void> updateSnack(BuildContext context, {required String key}) async {
    if (!validateSnack(context)) return;

    try {
      state = state.copyWith(isSave: true);

      final box = await Hive.openBox('snackTable');

      final List snacks = box.get('snacks', defaultValue: []);

      final index = snacks.indexWhere((item) => item['id'].toString() == key);

      if (index == -1) {
        log('Snack not found');
        return;
      }

      snacks[index] = {
        'id': key,
        'snackname': state.snackName.trim(),
        'snackPrice': state.snackPrice,
        'snackPhoto': state.snackImage,
      };

      await box.put('snacks', snacks);

      log('Snack updated successfully');
      Navigator.pop(context, true);
    } catch (e) {
      log('Error updating snack: $e');
    } finally {
      state = state.copyWith(isSave: false);
    }
  }

  @override
  void dispose() {
    log('===== edit snack screen disposed =====');

    super.dispose();
  }
}

final editSnacksProvider = StateNotifierProvider.autoDispose
    .family<EditSnacksController, EditSnacksState, int>((ref, index) {
      return EditSnacksController(index);
    });
