import 'package:flutter_test/flutter_test.dart';
import 'package:dryclean_saller_app/main.dart';

void main() {
  testWidgets('seller app starts with splash screen', (tester) async {
    await tester.pumpWidget(const SellerApp());
    expect(find.text('Mamchandi Laundry'), findsOneWidget);
  });
}
