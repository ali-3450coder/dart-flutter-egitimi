import 'model.dart';

void main() {
  for (final task in [
    'business-rule',
    'layout-policy',
    'rasterize-scene',
    'connect-input',
    'grant-permission',
    'camera',
  ]) {
    print('$task -> ${ownerOf(task)}');
  }
}
