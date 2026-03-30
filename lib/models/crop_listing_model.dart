class CropListing {
  final String cropType;
  final String variety;
  final double quantity;
  final String qualityGrade;
  final double price;
  final String? imageUrl;
  final LocationData location;
  final DateTime createdAt;

  CropListing({
    required this.cropType,
    required this.variety,
    required this.quantity,
    required this.qualityGrade,
    required this.price,
    this.imageUrl,
    required this.location,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'cropType': cropType,
      'variety': variety,
      'quantity': quantity,
      'qualityGrade': qualityGrade,
      'price': price,
      'imageUrl': imageUrl,
      'location': location.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CropListing.fromJson(Map<String, dynamic> json) {
    return CropListing(
      cropType: json['cropType'] as String,
      variety: json['variety'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      qualityGrade: json['qualityGrade'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      location: LocationData.fromJson(json['location'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class LocationData {
  final double latitude;
  final double longitude;
  final String address;
  final String name;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'name': name,
    };
  }

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String,
      name: json['name'] as String,
    );
  }

  String get coordinates => '$latitude° N, $longitude° W';
}
