import 'package:flutter_test/flutter_test.dart';
import 'package:dryclean_saller_app/main.dart';

void main() {
  testWidgets('seller app starts with auth screen', (tester) async {
    await tester.pumpWidget(const SellerApp());
    expect(find.text('Store app'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });
}
