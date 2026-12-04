import 'package:campus_compass/features/sessions/fake_session_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('session list shows offline error and Retry loads data', (
    tester,
  ) async {
    final repository = FakeSessionRepository()..failNextRequest = true;
    await tester.pumpWidget(
      await makeApp(sessionRepository: repository, signedIn: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('My plan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('offline'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter practice'), findsOneWidget);
  });
}
