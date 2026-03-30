class User {
  final String deviceId;
  final Map<String, int> usageData;
  final DateTime createdAt;
  final DateTime? updatedAt;

  User({
    required this.deviceId,
    required this.usageData,
    required this.createdAt,
    this.updatedAt,
  });

  // Convert User to JSON for MongoDB
  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'usageData': usageData,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create User from MongoDB JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      deviceId: json['deviceId'] as String,
      usageData: Map<String, int>.from(json['usageData'] as Map),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt'] as String) 
          : null,
    );
  }

  // Create a copy with updated fields
  User copyWith({
    String? deviceId,
    Map<String, int>? usageData,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      deviceId: deviceId ?? this.deviceId,
      usageData: usageData ?? this.usageData,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Create default usage data
  static Map<String, int> defaultUsageData() {
    return {
      'price-history': 0,
      'field-conditions': 0,
      'price-predictions': 0,
      'max-limit': 30,
    };
  }
}
