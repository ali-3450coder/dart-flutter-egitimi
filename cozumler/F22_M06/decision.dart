bool mayShow(Object? suggestion, bool humanApproved) {
  if (suggestion is! String) return false;
  const allowed = {'summary', 'outline'};
  return allowed.contains(suggestion) && humanApproved;
}
