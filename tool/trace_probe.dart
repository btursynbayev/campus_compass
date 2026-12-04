import 'dart:io';

import 'package:campus_compass/features/books/book.dart';

void main() {
  try {
    Book.fromJson({'key': 42});
  } on TypeError catch (error, stackTrace) {
    stderr.writeln('Malformed catalogue item reached the Book parser.');
    stderr.writeln(error);
    stderr.writeln(stackTrace);
  }
}
