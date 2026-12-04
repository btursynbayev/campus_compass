import 'package:material_ui/material_ui.dart';
import 'package:campus_compass/features/login/login_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('first launch shows the demo sign-in form', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(onLogin: () async {})));
    expect(find.text('Study Buddy'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.textContaining('Demo sign-in'), findsOneWidget);
  });

  testWidgets('valid demo credentials open the catalogue', (tester) async {
    await tester.pumpWidget(await makeApp());
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'student@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '1234');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Discover books'), findsOneWidget);
    expect(find.text('Clean Code'), findsOneWidget);
  });
}
