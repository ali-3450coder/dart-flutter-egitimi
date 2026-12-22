import 'main.dart';

void main() {
  if (!mayPreview('preview', true) ||
      mayPreview('preview', false) ||
      mayPreview('other', true) ||
      mayPreview(null, true) ||
      mayPreview(1, true) ||
      mayPreview(' preview ', true)) {
    throw StateError('İzin matrisi uyuşmadı.');
  }
  print('İzin matrisi doğrulandı.');
}
