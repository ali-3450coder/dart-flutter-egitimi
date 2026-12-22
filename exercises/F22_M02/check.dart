import 'dart:io';

import 'training_model.dart';

bool acceptsKnownPrompt(TrainingModel model) {
  try {
    return model.reply('özet') == 'kısa metin' &&
        model.reply('özet') == 'kısa metin' &&
        model.reply('selam') == 'merhaba';
  } on ArgumentError {
    return false;
  }
}

bool rejectsUnknownPrompt(TrainingModel model) {
  try {
    model.reply('eksik');
    return false;
  } on ArgumentError {
    return true;
  }
}

void main() {
  final model = TrainingModel();
  if (!acceptsKnownPrompt(model) || !rejectsUnknownPrompt(model)) {
    print('Alıştırma sözleşmesi başarısız.');
    exitCode = 1;
    return;
  }
  print('Alıştırma sözleşmesi geçti.');
}
