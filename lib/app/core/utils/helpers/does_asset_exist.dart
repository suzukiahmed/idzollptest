import 'package:flutter/services.dart';

Future<bool> doesAssetExist(String assetPath) async {
  try {
    await rootBundle.load(assetPath);
    return true; // Asset exists
  } catch (_) {
    return false; // Asset does not exist
  }
}


