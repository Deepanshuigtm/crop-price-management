/// Model class representing the counter data
class CounterModel {
  final int count;

  CounterModel({required this.count});

  /// Creates a copy of this model with the given fields replaced with new values
  CounterModel copyWith({int? count}) {
    return CounterModel(
      count: count ?? this.count,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CounterModel &&
          runtimeType == other.runtimeType &&
          count == other.count;

  @override
  int get hashCode => count.hashCode;

  @override
  String toString() => 'CounterModel(count: $count)';
}
