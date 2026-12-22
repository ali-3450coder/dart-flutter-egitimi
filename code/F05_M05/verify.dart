import 'dart:convert';
import 'dart:io';

import 'lab.dart';

import 'data.dart';
import '../../cozumler/F05_M05/main.dart' as solution;

void check(bool ok, String label) {
  if (!ok) throw StateError(label);
}

void rejects(void Function() action, String label) {
  try {
    action();
  } on FormatException {
    return;
  }
  throw StateError('Ret bekleniyordu: $label');
}

void main(List<String> args) {
  if (args.single == 'behavior') {
    check(jsonEncode(parseCsv("")) == "[]", "CSV 0");
    check(jsonEncode(parseCsv("a")) == "[[\"a\"]]", "CSV 1");
    check(jsonEncode(parseCsv(",")) == "[[\"\",\"\"]]", "CSV 2");
    check(jsonEncode(parseCsv("a,")) == "[[\"a\",\"\"]]", "CSV 3");
    check(jsonEncode(parseCsv("\n")) == "[[\"\"]]", "CSV 4");
    check(jsonEncode(parseCsv("\r\n")) == "[[\"\"]]", "CSV 5");
    check(jsonEncode(parseCsv("a\nb")) == "[[\"a\"],[\"b\"]]", "CSV 6");
    check(jsonEncode(parseCsv("a\r\nb\r\n")) == "[[\"a\"],[\"b\"]]", "CSV 7");
    check(jsonEncode(parseCsv("\"a,b\",x")) == "[[\"a,b\",\"x\"]]", "CSV 8");
    check(jsonEncode(parseCsv("\"a\"\"b\"")) == "[[\"a\\\"b\"]]", "CSV 9");
    check(jsonEncode(parseCsv("\"\"")) == "[[\"\"]]", "CSV 10");
    check(jsonEncode(parseCsv("\"a\nb\"")) == "[[\"a\\nb\"]]", "CSV 11");
    check(jsonEncode(parseCsv("\"a\r\nb\"")) == "[[\"a\\r\\nb\"]]", "CSV 12");
    check(jsonEncode(parseCsv("a,,b")) == "[[\"a\",\"\",\"b\"]]", "CSV 13");
    check(jsonEncode(parseCsv(" a , b ")) == "[[\" a \",\" b \"]]", "CSV 14");
    check(jsonEncode(parseCsv("\n\n")) == "[[\"\"],[\"\"]]", "CSV 15");
    check(
      jsonEncode(parseCsv("\"x\n\",y\n")) == "[[\"x\\n\",\"y\"]]",
      "CSV 16",
    );
    check(jsonEncode(parseCsv("😀,İ")) == "[[\"😀\",\"İ\"]]", "CSV 17");
    const fields = ['', 'normal', 'a,b', 'a"b', 'a\nİ😀'];
    var combinations = 0;
    for (final a in fields) {
      for (final b in fields) {
        final encoded = [
          a,
          b,
        ].map((v) => '"${v.replaceAll('"', '""')}"').join(',');
        check(
          jsonEncode(parseCsv('$encoded\r\n')) ==
              jsonEncode([
                [a, b],
              ]),
          'Alan kombinasyonu',
        );
        combinations++;
      }
    }
    check(parseCsv('a' * 4096).single.single.length == 4096, 'Tam sınır');
    final profile = readProfile('{"name":"İ😀","age":0}');
    check(readProfile(jsonEncode(profile))['name'] == 'İ😀', 'JSON turu');
    check(readProfile('{"name":"a","age":150}')['age'] == 150, 'üst yaş');
    check(
      solution.importRow('name,age\n"İ,😀",21')['name'] == 'İ,😀',
      'CSV şema',
    );
    print('PASS: 18 CSV örneği, $combinations alan çifti, JSON ve çözüm');
  } else if (args.single == 'risk') {
    rejects(() => parseCsv("\""), "bozuk CSV");
    rejects(() => parseCsv("\"a"), "bozuk CSV");
    rejects(() => parseCsv("a\"b"), "bozuk CSV");
    rejects(() => parseCsv("\"a\"x"), "bozuk CSV");
    rejects(() => parseCsv("\"a\" "), "bozuk CSV");
    rejects(() => parseCsv("a\rb"), "bozuk CSV");
    rejects(() => parseCsv("\"a\rb\""), "bozuk CSV");
    rejects(() => parseCsv("\"a\"\r"), "bozuk CSV");
    rejects(() => parseCsv("\"a\",b\""), "bozuk CSV");
    rejects(() => parseCsv("\"a\"\""), "bozuk CSV");
    rejects(() => parseCsv('a' * 4097), 'boyut');
    for (final text in [
      '{',
      '[]',
      'null',
      '3',
      '{"name":"a"}',
      '{"name":"a","age":1,"x":0}',
      '{"name":null,"age":1}',
      '{"name":" ","age":1}',
      '{"name":"a","age":null}',
      '{"name":"a","age":"1"}',
      '{"name":"a","age":1.0}',
      '{"name":"a","age":-1}',
      '{"name":"a","age":151}',
    ]) {
      rejects(() => readProfile(text), 'JSON syntax/şema');
    }
    for (final bytes in [
      [0xc3, 0x28],
      [0xe2, 0x82],
      [0xff],
    ]) {
      rejects(() => utf8.decode(bytes, allowMalformed: false), 'UTF-8');
      check(
        utf8.decode(bytes, allowMalformed: true).contains('�'),
        'Kayıplı görünüm',
      );
    }
    for (final text in [
      'name,age\na,01',
      'name,age\na,-1',
      'name,age\na,1.0',
      'name,age\na,151',
      'name,age\na,1\nb,2',
      'bad,age\na,1',
    ]) {
      rejects(() => solution.importRow(text), 'CSV şema');
    }
    final root = newLab();
    try {
      final file = File('${root.path}${Platform.pathSeparator}safe.json');
      file.writeAsStringSync('koru İ😀', encoding: utf8);
      final before = file.readAsBytesSync();
      try {
        final value = readProfile('{"name":"a","age":null}');
        file.writeAsStringSync(jsonEncode(value), encoding: utf8);
        throw StateError('Bozuk veri yazıldı');
      } on FormatException {
        check(
          jsonEncode(before) == jsonEncode(file.readAsBytesSync()),
          'Önce doğrula sonra yaz',
        );
      }
      file.writeAsStringSync('Çağrı 😀', encoding: utf8);
      check(
        utf8.decode(file.readAsBytesSync(), allowMalformed: false) ==
            'Çağrı 😀',
        'Gerçek dosya turu',
      );
    } finally {
      removeLab(root);
    }
    print(
      'PASS: CSV retleri, JSON şema, bozuk UTF-8 ve yazmadan önce doğrulama',
    );
  } else {
    throw ArgumentError('behavior veya risk gerekli');
  }
}
