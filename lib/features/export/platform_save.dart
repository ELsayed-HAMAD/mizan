import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Writes the CSV into the app documents directory and returns the path so the
/// UI can show the user where it landed.
Future<String> saveCsvFileImpl(String fileName, String contents) async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File('${directory.path}${Platform.pathSeparator}$fileName');
  await file.writeAsString(contents, flush: true);
  return file.path;
}
