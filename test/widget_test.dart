import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fastpay/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('FastPay dashboard renders the redesigned home sections', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    expect(find.text('FASTPAY'), findsOneWidget);
    expect(find.text('People'), findsOneWidget);
    expect(find.text('Business and bills'), findsOneWidget);
    expect(find.text('Recent activity'), findsOneWidget);
  });

  testWidgets('Activity screen shows filters and demo summary', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity').first);
    await tester.pumpAndSettle();
    expect(find.text('Your money, at a glance'), findsOneWidget);
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
  });

  testWidgets('Rewards screen shows sample offers', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rewards').first);
    await tester.pumpAndSettle();
    expect(find.text('Little joys.\nLovely surprises.'), findsOneWidget);
    expect(find.text('A coffee break'), findsOneWidget);
  });

  testWidgets('Profile screen exposes saved preferences', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').first);
    await tester.pumpAndSettle();
    expect(find.text('FastPay User'), findsOneWidget);
    expect(find.text('Dark appearance'), findsOneWidget);
    expect(find.text('App language'), findsOneWidget);
  });

  testWidgets('Money Lab is available from navigation', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Money Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Small steps.\nSmarter money habits.'), findsOneWidget);
    expect(find.text('Your missions'), findsOneWidget);
  });

  testWidgets('New payment opens sample contact selection', (tester) async {
    await tester.pumpWidget(const FastPayApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Payment'));
    await tester.pumpAndSettle();
    expect(find.text('Find a person'), findsOneWidget);
    expect(find.text('Recent people'), findsOneWidget);
    expect(find.textContaining('Demo only:'), findsOneWidget);
  });
}
