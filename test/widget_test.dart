import 'package:flutter_test/flutter_test.dart';
import 'package:fastpay/main.dart';

void main() {
  testWidgets('FastPay dashboard renders core sections', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    expect(find.text('FASTPAY'), findsOneWidget);
    expect(find.text('WALLET BALANCE'), findsOneWidget);
    expect(find.text('Recent activity'), findsOneWidget);
  });
}
