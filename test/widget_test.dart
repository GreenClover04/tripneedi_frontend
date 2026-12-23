import 'package:flutter_test/flutter_test.dart';

import 'package:tripneedi_frontend/auth_service.dart';
import 'package:tripneedi_frontend/main.dart';

void main() {
  testWidgets('Shows GG Login button on login page', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('GG Login'), findsOneWidget);
  });

  test('BackendUser.fromJson parses backend UserInfo response', () {
    final user = BackendUser.fromJson({
      'id': 42,
      'email': 'traveler@example.com',
      'full_name': 'Trip User',
      'alias_name': 'Trip',
      'avatar_url': 'https://example.com/avatar.png',
    });

    expect(user.id, 42);
    expect(user.email, 'traveler@example.com');
    expect(user.fullName, 'Trip User');
    expect(user.aliasName, 'Trip');
    expect(user.avatarUrl, 'https://example.com/avatar.png');
  });
}
