import 'main.dart';

typedef Trace = ({Outcome outcome, int attempts});

Trace readSummaryWithTrace(
  String? cached,
  String? Function() fetch,
  int limit,
) {
  var attempts = 0;
  final outcome = readSummary(cached, () {
    attempts++;
    return fetch();
  }, limit);
  return (outcome: outcome, attempts: attempts);
}

void main() {
  var upstream = 0;
  final degraded = readSummaryWithTrace('eski özet', () {
    upstream++;
    return upstream == 3 ? 'taze özet' : null;
  }, 5);
  print(
    '3. denemede kurtardı: ${degraded.outcome.status}, deneme: ${degraded.attempts}',
  );

  final exhausted = readSummaryWithTrace('eski özet', () => null, 5);
  print(
    'Hiç kurtaramadı: ${exhausted.outcome.status}, deneme: ${exhausted.attempts}',
  );
}
