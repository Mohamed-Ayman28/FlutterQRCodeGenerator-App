import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<String?> saveQrCodeImage(Uint8List bytes, String fileName) async {
  final directory = await getApplicationDocumentsDirectory();
  final qrDirectory = Directory('${directory.path}${Platform.pathSeparator}QR Codes');
  if (!await qrDirectory.exists()) {
    await qrDirectory.create(recursive: true);
  }

  final file = File('${qrDirectory.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}