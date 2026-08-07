import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('OptionScope launches splash then home', (tester) async {
    await tester.pumpWidget(const OptionScopeApp());
    expect(find.text('OptionScope'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();

    expect(find.text('Analyze any options chain'), findsOneWidget);
  });
}
