// Proto3 Default Values for Nullable Dart Primitives

extension NullableStringExtension on String? {
  /// Proto3 default for string: ''
  String get orEmpty => this ?? '';

  /// Custom fallback value
  String or(String defaultValue) => this ?? defaultValue;
}

extension NullableIntExtension on int? {
  /// Proto3 default for int32/int64: 0
  int get orZero => this ?? 0;

  /// Custom fallback value
  int or(int defaultValue) => this ?? defaultValue;
}

extension NullableDoubleExtension on double? {
  /// Proto3 default for float/double: 0.0
  double get orZero => this ?? 0.0;

  /// Custom fallback value
  double or(double defaultValue) => this ?? defaultValue;
}

extension NullableBoolExtension on bool? {
  /// Proto3 default for bool: false
  bool get orFalse => this ?? false;

  /// Custom fallback value
  bool or(bool defaultValue) => this ?? defaultValue;
}

extension NullableListExtension<T> on List<T>? {
  /// Proto3 default for repeated fields: []
  List<T> get orEmpty => this ?? const [];

  /// Custom fallback value
  List<T> or(List<T> defaultValue) => this ?? defaultValue;
}

extension NullableMapExtension<K, V> on Map<K, V>? {
  /// Proto3 default for map fields: {}
  Map<K, V> get orEmpty => this ?? const {};

  /// Custom fallback value
  Map<K, V> or(Map<K, V> defaultValue) => this ?? defaultValue;
}

/// Generic extension applicable to any type
extension NullableGenericExtension<T> on T? {
  /// Returns the instance or the provided default value
  T or(T defaultValue) => this ?? defaultValue;
}
