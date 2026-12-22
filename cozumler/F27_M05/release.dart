bool ready(bool verified, bool licensed, bool installable) {
  return verified && licensed && installable;
}
