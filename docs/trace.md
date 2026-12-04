# Parser trace walkthrough

This controlled probe passes an invalid numeric `key` to `Book.fromJson`. The parser expects a string because Open Library work keys are strings. Current output:

```text
type 'int' is not a subtype of type 'String' in type cast
#0 new Book.fromJson (package:campus_compass/features/books/book.dart:55:23)
```

The first project frame points to the cast in `lib/features/books/book.dart`, line 55, column 23. The real repository catches this cast error and turns it into `BadResponseException('books', 'field type')`, so the screen shows a readable error while debug logs name the bad field. Line numbers can change after edits; rerun the probe before quoting them.

Reproduce the trace with:

```sh
dart run tool/trace_probe.dart
```

Use the first stack frame under this project's `lib/` path as the source location. Flutter may report a different line after edits; update this note from the current output instead of memorizing a stale line number.
