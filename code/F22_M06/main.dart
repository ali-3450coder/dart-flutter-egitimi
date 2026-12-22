bool mayPreview(Object? suggestion, bool humanApproved) {
  if (suggestion is! String) return false;
  const allowed = {'preview'};
  return allowed.contains(suggestion) && humanApproved;
}

void main() {
  print('Onaylı önizleme: ${mayPreview('preview', true)}');
  print('Onaysız önizleme: ${mayPreview('preview', false)}');
}
