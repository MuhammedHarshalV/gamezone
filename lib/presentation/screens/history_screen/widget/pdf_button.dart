import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamezone/controller/home_screen/home_screen_controller.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class CreatePdfButton extends ConsumerWidget {
  const CreatePdfButton({super.key});

  // GENERATE PDF
  Future<Uint8List> generatePdf(WidgetRef ref) async {
    final games = ref.read(homeProvider).gameList;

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

    final today = DateFormat('EEEE, MMMM dd, yyyy').format(DateTime.now());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(25),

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
              today,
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

  // CREATE AND SHARE PDF
  Future<void> createPdf(BuildContext context, WidgetRef ref) async {
    try {
      final bytes = await generatePdf(ref);

      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Arena_World_Summary.pdf',
      );
    } catch (e) {
      log('PDF Error: $e');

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

      final raster = await Printing.raster(bytes, pages: [0], dpi: 200).first;

      final imageBytes = await raster.toPng();

      final decodedImage = img.decodeImage(imageBytes);

      if (decodedImage == null) {
        throw Exception('Unable to convert PDF to image');
      }

      // Create a new solid white image
      final whiteImage = img.Image(
        width: decodedImage.width,
        height: decodedImage.height,
        numChannels: 3,
      );

      img.fill(whiteImage, color: img.ColorRgb8(255, 255, 255));

      // Draw the PDF image over the white background
      img.compositeImage(whiteImage, decodedImage, blend: img.BlendMode.alpha);

      // Encode final image
      final finalImageBytes = Uint8List.fromList(img.encodePng(whiteImage));

      final directory = await getTemporaryDirectory();

      final imageFile = File('${directory.path}/Arena_World_Summary.png');

      await imageFile.writeAsBytes(finalImageBytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(imageFile.path)],
          text: 'Arena World Checkout Summary',
        ),
      );
    } catch (e) {
      log('Image Error: $e');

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
    final gameState = ref.watch(homeProvider);

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () =>
                  gameState.gameList.isEmpty ? null : createPdf(context, ref),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
              label: Text(
                'CREATE PDF',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 10,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),

        SizedBox(width: 10.w),

        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () =>
                  gameState.gameList.isEmpty ? null : createImage(context, ref),
              icon: const Icon(Icons.image_outlined, size: 20),
              label: Text(
                'CREATE IMAGE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 10,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
