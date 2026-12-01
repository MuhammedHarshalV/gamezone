import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gamezone/controller/add_snack_controller/add_snack_state.dart';
import 'package:gamezone/models/hive_snack_model.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class SnacksController extends StateNotifier<SnacksState> {
  SnacksController() : super(SnacksState());

  final TextEditingController snackNameController = TextEditingController();

  final TextEditingController snackPriceController = TextEditingController();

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

  Future<void> updateSnackImage(String imagePath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      final extension = path.extension(imagePath);

      final savedPath = path.join(directory.path, 'snack_image$extension');

      final imageFile = File(imagePath);

      // Copy image to permanent app storage
      await imageFile.copy(savedPath);

      // Update state
      state = state.copyWith(snackImage: imagePath);

      // Save permanent path

      log('snack image saved: $savedPath');
    } catch (e) {
      log('Error saving snack image: $e');
    }
  }

  Future<void> saveSnack(BuildContext context) async {
    if (!validateSnack(context)) return;

    state = state.copyWith(isSave: true);
    try {
      log('========== SNACK DETAILS ==========');
      log('isSave : ${state.isSave}');
      log('snackName : ${state.snackName}');
      log('snackPrice : ${state.snackPrice}');
      log('snackImage : ${state.snackImage}');
      log('===================================');
      await addSnackToHive();
    } catch (e) {
      log(e.toString());
    } finally {
      state = state.copyWith(isSave: false);
    }
  }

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

  Future<void> addSnackToHive() async {
    final box = await Hive.openBox('snackTable');

    List snacks = box.get('snacks', defaultValue: []);

    snacks.add(
      HiveSnackModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        snackname: state.snackName,
        snackPrice: state.snackPrice,
        snackPhoto: state.snackImage,
      ).toMap(),
    );

    await box.put('snacks', snacks);

    log('Snack added successfully');
    clearState();
  }

  //delete snacks
  Future<void> deleteSnack(int index) async {
    final box = await Hive.openBox('snackTable');

    List snacks = box.get('snacks', defaultValue: []);

    if (index < 0 || index >= snacks.length) {
      return;
    }

    snacks.removeAt(index);

    await box.put('snacks', snacks);
  }

  void clearState() {
    snackNameController.clear();
    snackPriceController.clear();

    state = SnacksState();
  }

  @override
  void dispose() {
    log("===== add snack screen disposed =====");
    super.dispose();
  }
}

final snacksProvider =
    StateNotifierProvider.autoDispose<SnacksController, SnacksState>((ref) {
      return SnacksController();
    });
