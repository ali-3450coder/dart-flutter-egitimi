abstract interface class Renderer {
  String render();
}

class Report implements Renderer {
  final String title;

  Report(this.title) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Başlık boş olamaz');
    }
  }

  @override
  String render() => title;
}

class FramedReport extends Report {
  final String border;

  FramedReport(super.title, this.border);

  @override
  String render() => '$border${super.render()}$border';
}

class PlainReport extends Report {
  PlainReport(String text) : super(text);
}

void show(Renderer renderer) {
  print(renderer.render());
}

void main() {
  final List<Report> reports = [
    Report('Dart'),
    FramedReport('Dart', '*'),
    PlainReport('Dart'),
  ];
  for (final report in reports) {
    show(report);
  }
}
