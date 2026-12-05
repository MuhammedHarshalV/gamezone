import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/monthly_controller/monthly_controller.dart';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class MonthlyCreateButton extends ConsumerWidget {
  const MonthlyCreateButton({super.key});

  // GENERATE MONTHLY PDF
  Future<Uint8List> generatePdf(WidgetRef ref) async {
    final state = ref.read(monthlyGameProvider);
    final games = state.gameList;

    final pdf = pw.Document();

    int gameTotal = 0;
    int snackTotal = 0;

    for (final game in games) {
      gameTotal += game.standardAmount + game.extensionAmount;

      for (final snack in game.snackList) {
        if (snack.bookedCount > 0) {
          snackTotal += snack.snackPrice * snack.bookedCount;
        }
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

    final monthYear = '${state.selectedMonth} ${state.selectedYear}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(25),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              'ARENA WORLD - MONTHLY SUMMARY',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
            ),
          ),

          pw.SizedBox(height: 8),

          pw.Center(
            child: pw.Text(
              monthYear,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
          ),

          pw.SizedBox(height: 25),

          pw.Text(
            'Game Sessions (${games.length})',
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

          pw.SizedBox(height: 25),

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

  // CREATE AND SHARE PDF
  Future<void> createPdf(BuildContext context, WidgetRef ref) async {
    try {
      final bytes = await generatePdf(ref);

      final state = ref.read(monthlyGameProvider);

      final filename =
          'Arena_World_${state.selectedMonth}_${state.selectedYear}.pdf';

      await Printing.sharePdf(bytes: bytes, filename: filename);
    } catch (e) {
      log('Monthly PDF Error: $e');

      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('PDF creation failed: $e')));
    }
  }

  // CREATE AND SHARE IMAGE
  Future<void> createImage(BuildContext context, WidgetRef ref) async {
    try {
      final bytes = await generatePdf(ref);

      // CONVERT ALL PDF PAGES TO IMAGES
      final List<img.Image> pageImages = [];

      await for (final raster in Printing.raster(bytes, dpi: 150)) {
        final imageBytes = await raster.toPng();
        final decodedImage = img.decodeImage(imageBytes);

        if (decodedImage != null) {
          pageImages.add(decodedImage);
        }
      }

      if (pageImages.isEmpty) {
        throw Exception('Unable to convert PDF to image');
      }

      final width = pageImages.first.width;

      final height = pageImages.fold<int>(
        0,
        (sum, image) => sum + image.height,
      );

      // CREATE ONE LONG IMAGE FOR ALL PAGES
      final finalImage = img.Image(
        width: width,
        height: height,
        numChannels: 3,
      );

      img.fill(finalImage, color: img.ColorRgb8(255, 255, 255));

      int currentY = 0;

      for (final page in pageImages) {
        img.compositeImage(finalImage, page, dstX: 0, dstY: currentY);

        currentY += page.height;
      }

      final finalImageBytes = Uint8List.fromList(img.encodePng(finalImage));

      final directory = await getTemporaryDirectory();

      final state = ref.read(monthlyGameProvider);

      final imageFile = File(
        '${directory.path}/Arena_World_${state.selectedMonth}_${state.selectedYear}.png',
      );

      await imageFile.writeAsBytes(finalImageBytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(imageFile.path)],
          text: 'Arena World Monthly Summary',
        ),
      );
    } catch (e) {
      log('Monthly Image Error: $e');

      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Image creation failed: $e')));
    }
  }

  // TOTAL ROW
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final monthlyState = ref.watch(monthlyGameProvider);

    final hasGames = monthlyState.gameList.isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50.h,
            child: ElevatedButton.icon(
              onPressed: hasGames ? () => createPdf(context, ref) : null,
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
              label: Text(
                'CREATE PDF',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 10.sp,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                disabledBackgroundColor: colors.surfaceContainerHighest,
                disabledForegroundColor: colors.onSurfaceVariant,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
          ),
        ),

        SizedBox(width: 10.w),

        Expanded(
          child: SizedBox(
            height: 50.h,
            child: ElevatedButton.icon(
              onPressed: hasGames ? () => createImage(context, ref) : null,
              icon: const Icon(Icons.image_outlined, size: 20),
              label: Text(
                'CREATE IMAGE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 10.sp,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                disabledBackgroundColor: colors.surfaceContainerHighest,
                disabledForegroundColor: colors.onSurfaceVariant,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
