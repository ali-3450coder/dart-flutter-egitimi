import 'parser.dart';
import 'request.dart';

const usage =
    'Usage: logscope --input <path> [--level info|warning|error]\n'
    '       logscope --help\n';

Future<int> runCli(
  List<String> args, {
  required void Function(String) writeOut,
  required void Function(String) writeError,
  required Future<int> Function(AnalyzeRequest) analyze,
}) async {
  final AnalyzeRequest? request;
  try {
    request = parseArgs(args);
  } on UsageError {
    writeError('USAGE\n');
    return 2;
  }
  if (request == null) {
    writeOut(usage);
    return 0;
  }
  return await analyze(request);
}
