import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_2/app.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    // Verify the welcome screen loads
    expect(find.text('NovaLingua'), findsWidgets);
  });
}
