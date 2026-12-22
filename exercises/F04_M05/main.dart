enum Priority { normal, urgent }

int rank(Priority priority) => switch (priority) {
  Priority.normal => 0,
  Priority.urgent => 0,
};

void main() {
  for (final priority in Priority.values) {
    print('${priority.name}:${rank(priority)}');
  }
}
