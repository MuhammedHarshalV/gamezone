import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:gamezone/controller/splash_controller/splash_state.dart';
import 'package:gamezone/models/hive_game_model.dart';
import 'package:gamezone/models/monthly_game_model.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashNotifierController extends StateNotifier<SplashState> {
  SplashNotifierController() : super(const SplashState()) {
    _initialize();
  }
  @override
  void dispose() {
    log('===== Splash controller disposed =====');
    super.dispose();
  }

  Future<void> _initialize() async {
    await Future.wait([checkInitialRoute()]);
  }

  Future<void> checkInitialRoute() async {
    try {
      await checkDailyDate();
    } catch (e) {
      log('Splash initialization error: $e');
    }

    state = state.copyWith(navigationScreen: SplashNavigationState.homeScreen);
  }

  Future<void> checkDailyDate() async {
    final prefs = await SharedPreferences.getInstance();

    final storedDate = prefs.getString('stored_date');
    final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (storedDate == currentDate) {
      log('Same date detected. No need to clear daily games.');
      return;
    }

    log('New date detected: $storedDate -> $currentDate');

    final gameBox = await Hive.openBox('gameDailyTable');

    final rawGames = gameBox.get('gameDaily', defaultValue: []);

    final List<GameDailyModel> games = (rawGames as List)
        .map((e) => GameDailyModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    // Save the previous day's image before clearing Hive.
    if (games.isNotEmpty) {
      await saveDailyImage(games, storedDate!);
      await saveMonthlyGames(games, storedDate);
    }

    // Clear only after image saving succeeds.
    await gameBox.put('gameDaily', []);

    await prefs.setString('stored_date', currentDate);

    log('Daily games cleared and date updated successfully.');
  }

  static Future<void> saveDailyImage(
    List<GameDailyModel> games,
    String date,
  ) async {
    if (games.isEmpty) return;

    final bytes = await generatePdf(games, date);

    final raster = await Printing.raster(bytes, pages: [0], dpi: 200).first;

    final imageBytes = await raster.toPng();

    final decodedImage = img.decodeImage(imageBytes);

    if (decodedImage == null) {
      throw Exception('Unable to convert PDF to image');
    }

    final whiteImage = img.Image(
      width: decodedImage.width,
      height: decodedImage.height,
      numChannels: 3,
    );

    img.fill(whiteImage, color: img.ColorRgb8(255, 255, 255));

    img.compositeImage(whiteImage, decodedImage);

    final finalBytes = Uint8List.fromList(img.encodePng(whiteImage));

    await Gal.putImageBytes(finalBytes, album: 'Arena World');

    log('Daily summary image saved to gallery');
  }

  static Future<Uint8List> generatePdf(
    List<GameDailyModel> games,
    String date,
  ) async {
    final pdf = pw.Document();

    int gameTotal = 0;
    int snackTotal = 0;

    for (final game in games) {
      gameTotal += game.standardAmount + game.extensionAmount;

      for (final snack in game.snackList) {
        snackTotal += snack.snackPrice * snack.bookedCount;
      }
    }

    // GROUP SNACKS
    final allSnacks = games
        .expand((game) => game.snackList)
        .where((snack) => snack.bookedCount > 0)
        .toList();

    final Map<String, Map<String, dynamic>> snackMap = {};

    for (final snack in allSnacks) {
      final key = '${snack.snackname}_${snack.snackPrice}';

      if (snackMap.containsKey(key)) {
        snackMap[key]!['quantity'] += snack.bookedCount;
      } else {
        snackMap[key] = {
          'name': snack.snackname,
          'price': snack.snackPrice,
          'quantity': snack.bookedCount,
        };
      }
    }

    final groupedSnacks = snackMap.values.toList();

    final grandTotal = gameTotal + snackTotal;

    final formattedDate = DateFormat(
      'EEEE, MMMM dd, yyyy',
    ).format(DateFormat('yyyy-MM-dd').parse(date));

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(25),
          buildBackground: (context) => pw.Container(color: PdfColors.white),
          theme: pw.ThemeData.withFont(
            base: pw.Font.helvetica(),
            bold: pw.Font.helveticaBold(),
          ),
        ),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              'ARENA WORLD - CHECKOUT SUMMARY',

              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
            ),
          ),

          pw.SizedBox(height: 5),

          pw.Center(
            child: pw.Text(
              formattedDate,
              style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Text(
            'Game Sessions',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),

          pw.SizedBox(height: 10),

          pw.TableHelper.fromTextArray(
            headers: [
              'Customer',
              'Phone',
              'Game',
              'Standard',
              'Extension',
              'Total',
            ],
            data: games.map((game) {
              final total = game.standardAmount + game.extensionAmount;

              return [
                game.customerName,
                game.phoneNumber.toString(),
                game.gameName,
                'Rs. ${game.standardAmount}',
                'Rs. ${game.extensionAmount}',
                'Rs. $total',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellStyle: const pw.TextStyle(fontSize: 9),
          ),

          pw.SizedBox(height: 20),

          pw.Text(
            'Snack Details',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),

          pw.SizedBox(height: 10),

          pw.TableHelper.fromTextArray(
            headers: ['Snack', 'Price', 'Quantity', 'Total'],
            data: groupedSnacks.map((snack) {
              final price = snack['price'] as int;
              final quantity = snack['quantity'] as int;

              return [
                snack['name'].toString(),
                'Rs. $price',
                quantity.toString(),
                'Rs. ${price * quantity}',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellStyle: const pw.TextStyle(fontSize: 10),
          ),

          pw.SizedBox(height: 25),

          pw.Divider(),

          _totalRow('Game Total', gameTotal),
          _totalRow('Snack Total', snackTotal),

          pw.Divider(),

          _totalRow('GRAND TOTAL', grandTotal, bold: true),
        ],
      ),
    );

    return await pdf.save();
  }

  static pw.Widget _totalRow(String title, int amount, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: bold ? 15 : 12,
            ),
          ),
          pw.Text(
            'Rs. $amount',
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: bold ? 15 : 12,
            ),
          ),
        ],
      ),
    );
  }

  //monthly game saving
  Future<void> saveMonthlyGames(List<GameDailyModel> games, String date) async {
    final box = Hive.box('monthlyGameTable');

    final monthYear = DateFormat(
      'MMMM-yyyy',
    ).format(DateFormat('yyyy-MM-dd').parse(date));

    final List<MonthlyGameModel> monthlyList = [];

    for (final item in box.values) {
      monthlyList.add(
        MonthlyGameModel.fromMap(Map<String, dynamic>.from(item)),
      );
    }

    final index = monthlyList.indexWhere((e) => e.monthYear == monthYear);

    if (index != -1) {
      monthlyList[index].games.addAll(games);
    } else {
      monthlyList.add(MonthlyGameModel(monthYear: monthYear, games: games));
    }

    await box.clear();

    for (int i = 0; i < monthlyList.length; i++) {
      await box.put(i, monthlyList[i].toMap());
    }
  }
}

final splashProvider =
    StateNotifierProvider.autoDispose<SplashNotifierController, SplashState>((
      ref,
    ) {
      return SplashNotifierController();
    });

final splashScreenProvider = Provider<SplashNavigationState>((ref) {
  return ref.watch(splashProvider).navigationScreen;
});
