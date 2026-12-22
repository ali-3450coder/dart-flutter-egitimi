bool canReserve(int capacity, int reserved) {
  if (capacity <= 0 || reserved < 0) return false;
  return reserved <= capacity;
}
