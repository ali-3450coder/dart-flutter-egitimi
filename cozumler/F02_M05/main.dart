void main() {
  final tasks = <String>['Oku', 'Yaz', 'Oku'];
  tasks[1] = 'Çalış';
  tasks.add('Test');
  tasks.insert(0, 'Plan');
  tasks.remove('Oku');
  for (var i = 0; i < tasks.length; i++) {
    print('$i: ${tasks[i]}');
  }
}
