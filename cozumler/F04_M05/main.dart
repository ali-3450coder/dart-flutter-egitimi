enum Priority { normal, urgent }

int rank(Priority priority) => switch (priority) {
  Priority.normal => 1,
  Priority.urgent => 5,
};

void main() {
  for (final priority in Priority.values) {
    print('${priority.name}:${rank(priority)}');
  }
}
