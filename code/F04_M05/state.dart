enum TaskState { queued, running, done }

String stateLabel(TaskState state) => switch (state) {
  TaskState.queued => 'Bekliyor',
  TaskState.running => 'Çalışıyor',
  TaskState.done => 'Bitti',
};

void main() {
  print(TaskState.values.length);
  for (final state in TaskState.values) {
    print('${state.index}:${state.name}:${stateLabel(state)}');
  }
}
