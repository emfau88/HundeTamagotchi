import 'package:dogtamagotchi/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots', (WidgetTester tester) async {
    await tester.pumpWidget(const DogTamagotchiApp());
    expect(find.text('DogTamagotchi bootstrap ready (Section 10.1)'), findsOneWidget);
  });
}
