import 'package:flutter/services.dart';

const messageAsset = 'assets/data/message.txt';

Future<String> readMessage() async {
  return await rootBundle.loadString(messageAsset);
}
