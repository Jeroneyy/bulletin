import 'package:flutter_test/flutter_test.dart';
import 'package:bulletin/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const BulletinApp());
  });
}
