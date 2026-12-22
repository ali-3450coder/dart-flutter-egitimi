part 'label_part.dart';

const _mark = 'İ😀';
String label(String text) => '$text $_mark';
String internalLabel() => label('İç');
