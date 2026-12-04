import 'package:campus_compass/features/books/fake_book_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('book list shows offline error and Retry loads data', (
    tester,
  ) async {
    final repository = FakeBookRepository()..failNextRequest = true;
    await tester.pumpWidget(
      await makeApp(bookRepository: repository, signedIn: true),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('offline'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Clean Code'), findsOneWidget);
  });

  testWidgets('book search waits for typing to pause before querying', (
    tester,
  ) async {
    final app = await makeApp(signedIn: true);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Flutter');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 399));
    expect(app.books.query, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    expect(app.books.query, 'Flutter');
    await tester.pumpAndSettle();
    expect(find.text('Flutter in Action'), findsOneWidget);
  });
}
