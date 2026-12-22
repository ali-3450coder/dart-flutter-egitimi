import 'portfolio.dart';

void main() {
  try {
    readPortfolio(
      '{"jsonrpc":"2.0","id":7,"error":{"code":-32000,"message":"düğüm meşgul"}}',
      'demo-a',
      7,
    );
  } on StateError catch (error) {
    print('Gösterilen hata: ${error.message}');
  }
}
