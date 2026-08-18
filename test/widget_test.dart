import 'package:flutter_test/flutter_test.dart';

import 'package:carteirinha_multivix/main.dart';

void main() {
  testWidgets('App inicia exibindo a splash MULTIVIX', (tester) async {
    await tester.pumpWidget(const CarteirinhaApp());
    expect(find.text('MULTIVIX'), findsOneWidget);
  });
}
