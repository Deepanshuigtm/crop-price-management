class InsightsData {
  final String? soilMoisture;
  final String? soilMoistureChange;
  final bool? isSoilMoistureLow;
  final String? soilMoistureRecommendation;
  final String? yieldProjection;
  final String? yieldUnit;
  final String? yieldComparison;
  final String? urgentAlert;
  final String? alertDescription;
  final DateTime fetchedAt;

  InsightsData({
    this.soilMoisture,
    this.soilMoistureChange,
    this.isSoilMoistureLow,
    this.soilMoistureRecommendation,
    this.yieldProjection,
    this.yieldUnit,
    this.yieldComparison,
    this.urgentAlert,
    this.alertDescription,
    required this.fetchedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'soilMoisture': soilMoisture,
      'soilMoistureChange': soilMoistureChange,
      'isSoilMoistureLow': isSoilMoistureLow,
      'soilMoistureRecommendation': soilMoistureRecommendation,
      'yieldProjection': yieldProjection,
      'yieldUnit': yieldUnit,
      'yieldComparison': yieldComparison,
      'urgentAlert': urgentAlert,
      'alertDescription': alertDescription,
      'fetchedAt': fetchedAt.toIso8601String(),
    };
  }

  factory InsightsData.fromJson(Map<String, dynamic> json) {
    return InsightsData(
      soilMoisture: json['soilMoisture'] as String?,
      soilMoistureChange: json['soilMoistureChange'] as String?,
      isSoilMoistureLow: json['isSoilMoistureLow'] as bool?,
      soilMoistureRecommendation: json['soilMoistureRecommendation'] as String?,
      yieldProjection: json['yieldProjection'] as String?,
      yieldUnit: json['yieldUnit'] as String?,
      yieldComparison: json['yieldComparison'] as String?,
      urgentAlert: json['urgentAlert'] as String?,
      alertDescription: json['alertDescription'] as String?,
      fetchedAt: json['fetchedAt'] != null 
          ? DateTime.parse(json['fetchedAt'] as String)
          : DateTime.now(),
    );
  }

  factory InsightsData.empty() {
    return InsightsData(
      soilMoisture: '18%',
      soilMoistureChange: '-4% WoW',
      isSoilMoistureLow: true,
      soilMoistureRecommendation: 'Lower than optimal (22%). Irrigation recommended within 48h.',
      yieldProjection: '64.2',
      yieldUnit: 'bu/acre',
      yieldComparison: 'Trending 5% above historical district average.',
      urgentAlert: 'Frost risk detected for Tuesday morning.',
      alertDescription: null,
      fetchedAt: DateTime.now(),
    );
  }
}

class PriceHistoryData {
  final String cropType;
  final List<PricePoint> pricePoints;
  final String currency;
  final String unit;
  final DateTime fetchedAt;

  PriceHistoryData({
    required this.cropType,
    required this.pricePoints,
    this.currency = 'INR',
    this.unit = 'Quintal',
    required this.fetchedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'cropType': cropType,
      'pricePoints': pricePoints.map((p) => p.toJson()).toList(),
      'currency': currency,
      'unit': unit,
      'fetchedAt': fetchedAt.toIso8601String(),
    };
  }

  factory PriceHistoryData.fromJson(Map<String, dynamic> json) {
    return PriceHistoryData(
      cropType: json['cropType'] as String,
      pricePoints: (json['pricePoints'] as List)
          .map((p) => PricePoint.fromJson(p as Map<String, dynamic>))
          .toList(),
      currency: json['currency'] as String? ?? 'INR',
      unit: json['unit'] as String? ?? 'Quintal',
      fetchedAt: json['fetchedAt'] != null 
          ? DateTime.parse(json['fetchedAt'] as String)
          : DateTime.now(),
    );
  }

  factory PriceHistoryData.empty(String cropType) {
    return PriceHistoryData(
      cropType: cropType,
      pricePoints: [
        PricePoint(date: 'Aug 01', price: 2100.0),
        PricePoint(date: 'Aug 15', price: 2250.0),
        PricePoint(date: 'Sep 01', price: 2400.0),
        PricePoint(date: 'Sep 15', price: 2200.0),
        PricePoint(date: 'Oct 01', price: 2550.0),
        PricePoint(date: 'Oct 15', price: 2800.0),
        PricePoint(date: 'Nov 01', price: 2650.0),
        PricePoint(date: 'Nov 15', price: 2900.0),
        PricePoint(date: 'Dec 01', price: 3100.0),
        PricePoint(date: 'Today', price: 3250.0, isHighlighted: true),
      ],
      currency: 'INR',
      unit: 'Quintal',
      fetchedAt: DateTime.now(),
    );
  }
}

class PricePoint {
  final String date;
  final double price;
  final bool isHighlighted;

  PricePoint({
    required this.date,
    required this.price,
    this.isHighlighted = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'price': price,
      'isHighlighted': isHighlighted,
    };
  }

  factory PricePoint.fromJson(Map<String, dynamic> json) {
    return PricePoint(
      date: json['date'] as String,
      price: (json['price'] as num).toDouble(),
      isHighlighted: json['isHighlighted'] as bool? ?? false,
    );
  }
}
