bool mayContinue(String reviewed, String pending, bool confirmed) {
  return reviewed.isNotEmpty && reviewed == pending && confirmed;
}
