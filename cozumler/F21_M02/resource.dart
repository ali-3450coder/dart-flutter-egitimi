import 'dart:convert';

const resources = {
  'guide': 'Başlangıç kılavuzu',
  'rules': 'Kullanım kuralları',
};

String? selectResource(String input) {
  if (input.length > 40) return null;

  final Object? decoded;
  try {
    decoded = jsonDecode(input);
  } on FormatException {
    return null;
  }

  if (decoded is! Map<String, dynamic> || decoded.length != 1) return null;
  final Object? id = decoded['id'];
  if (id is! String || id.isEmpty || id.length > 5) return null;

  return resources[id];
}
