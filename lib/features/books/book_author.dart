class BookAuthor {
  const BookAuthor({required this.name, this.openLibraryKey});

  final String name;
  final String? openLibraryKey;

  BookAuthor copyWith({String? name, String? openLibraryKey}) => BookAuthor(
    name: name ?? this.name,
    openLibraryKey: openLibraryKey ?? this.openLibraryKey,
  );

  factory BookAuthor.fromJson(Map<String, dynamic> json) => BookAuthor(
    name: json['name'] as String,
    openLibraryKey: json['key'] as String?,
  );

  Map<String, dynamic> toJson() => {'name': name, 'key': openLibraryKey};
}
