class SettingsState {
  const SettingsState({
    this.darkMode = false,
    this.defaultFilter = 'All',
    this.photoPath,
  });

  final bool darkMode;
  final String defaultFilter;
  final String? photoPath;

  factory SettingsState.fromJson(Map<String, dynamic> json) => SettingsState(
    darkMode: json['darkMode'] as bool? ?? false,
    defaultFilter: json['defaultFilter'] as String? ?? 'All',
    photoPath: json['photoPath'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'darkMode': darkMode,
    'defaultFilter': defaultFilter,
    'photoPath': photoPath,
  };

  SettingsState copyWith({
    bool? darkMode,
    String? defaultFilter,
    String? photoPath,
    bool clearPhotoPath = false,
  }) => SettingsState(
    darkMode: darkMode ?? this.darkMode,
    defaultFilter: defaultFilter ?? this.defaultFilter,
    photoPath: clearPhotoPath ? null : photoPath ?? this.photoPath,
  );
}
