import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fastpay/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('FastPay dashboard renders core sections', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    expect(find.text('FASTPAY'), findsOneWidget);
    expect(find.text('WALLET BALANCE'), findsOneWidget);
    expect(find.text('Recent activity'), findsOneWidget);
  });

  testWidgets('Money Lab is available from navigation', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Money Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Small steps.\nSmarter money habits.'), findsOneWidget);
    expect(find.text('Your missions'), findsOneWidget);
  });
}
