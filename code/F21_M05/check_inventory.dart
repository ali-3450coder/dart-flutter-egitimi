import 'dart:convert';
import 'dart:io';

/// check_inventory.py ile aynı kabul kümesi ve aynı karar mantığı.
const approvedForExercise = {'MIT', 'Apache-2.0'};

void main(List<String> arguments) {
  if (arguments.isEmpty) {
    stderr.writeln('Kullanım: dart check_inventory.dart <inventory.json>');
    exit(2);
  }

  final file = File(arguments[0]);
  final components = jsonDecode(file.readAsStringSync()) as List<dynamic>;

  var needsReview = false;
  for (final raw in components) {
    final component = raw as Map<String, dynamic>;
    final licenseId = component['license'] as String?;

    String decision;
    if (licenseId == null) {
      decision = 'Lisans eksik';
    } else if (!approvedForExercise.contains(licenseId)) {
      decision = 'Lisans incelenecek';
    } else {
      decision = 'Örnek listeye uygun';
    }

    if (licenseId == null || !approvedForExercise.contains(licenseId)) {
      needsReview = true;
    }

    print('${component['required_by']} -> ${component['name']} '
        '${component['version']}: $decision');
  }

  print(needsReview ? 'Elle inceleme gerekli.' : 'Örnek liste denetimi geçti.');
  exit(needsReview ? 1 : 0);
}
