import 'package:flutter/foundation.dart';

void debugLog(String message, {String level = 'INFO', bool fullLog = true}) {
  const String reset = '\x1B[0m';
  const String red = '\x1B[31m';
  const String green = '\x1B[32m';
  const String yellow = '\x1B[33m';
  const String blue = '\x1B[34m';

  String color;
  switch (level.toUpperCase()) {
    case 'ERROR':
      color = red;
      break;
    case 'SUCCESS':
      color = green;
      break;
    case 'WARNING':
      color = yellow;
      break;
    default: // INFO
      color = red;
      break;
  }

  // Handle long messages
  const int chunkSize = 800; // Smaller than the log limit for safety

  if (fullLog) {
    print('$color[$level]: $message$reset');
  }
  for (int i = 0; i < message.length; i += chunkSize) {
    String chunk = message.substring(
        i, i + chunkSize > message.length ? message.length : i + chunkSize);
    if (kDebugMode) {
      print('$color[$level]: $chunk$reset');
    }
  }
}
