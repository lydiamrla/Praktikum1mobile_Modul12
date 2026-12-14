import 'package:flutter_test/flutter_test.dart';
import 'package:sipustaka_mobile_707012400127/main.dart';
import 'package:sipustaka_mobile_707012400127/services/api_service.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(api: ApiService()));
    expect(find.text('SiPustaka'), findsNothing);
  });
}
