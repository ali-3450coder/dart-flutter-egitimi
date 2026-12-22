int attempt(int limit) {
  var count = 0;
  do {
    count++;
  } while (count < limit);
  return count;
}

void main() {
  print(attempt(0));
  print(attempt(1));
  print(attempt(3));
}
