import 'package:flutter_test/flutter_test.dart';
import 'package:klasstrack/main.dart';

void main() {
  testWidgets('KlassTrack App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KlassTrackApp());
    expect(find.text('KlassTrack'), findsOneWidget);
  });
}
