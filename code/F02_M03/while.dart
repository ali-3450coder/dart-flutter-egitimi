int consume(int remaining) {
  var count = 0;
  while (remaining > 0) {
    count++;
    remaining--;
  }
  return count;
}

void main() {
  print(consume(0));
  print(consume(1));
  print(consume(3));
}
