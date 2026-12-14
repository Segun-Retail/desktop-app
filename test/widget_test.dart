
import 'package:flutter_test/flutter_test.dart';

import 'package:retail_shop/core/constants/api_config.dart';
import 'package:retail_shop/main.dart';

void main() {
  test('ApiConfig has hosted backend default', () {
    expect(ApiConfig.baseUrl, 'https://backend-6doy.onrender.com');
    expect(ApiConfig.uri('/users/login/').toString(),
        'https://backend-6doy.onrender.com/api/users/login/');
  });

  testWidgets('login screen renders and validates', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Retail Shop'), findsOneWidget);
    expect(find.text('Sign In'), findsNWidgets(2));
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.tap(find.text('Sign In').last);
    await tester.pump();

    expect(find.text('Please enter your username'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
