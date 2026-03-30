import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/insights_model.dart';
import 'device_service.dart';

class GroqService {
  static const String _apiKey = '';
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.3-70b-versatile';

  /// Fetches insights data for a specific location
  /// 
  /// [latitude] - Location latitude
  /// [longitude] - Location longitude
  /// [address] - Human-readable address
  static Future<InsightsData> fetchInsightsForLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    try {
      print('🌾 Fetching insights for: $address ($latitude, $longitude)');

      // Get current date
      final now = DateTime.now();
      final formattedDate = '${now.day}-${now.month}-${now.year}';
      final dayOfWeek = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][now.weekday - 1];

      // Create the prompt
      final prompt = '''
You are an agricultural insights AI. Based on the following location details, provide farming insights in EXACT JSON format.

IMPORTANT: Provide data based on TODAY'S DATE ONLY.

Current Date Information:
- Today's Date: $dayOfWeek, $formattedDate
- Current Day: Day ${now.day} of ${now.month}/${now.year}

Location Details:
- Coordinates: $latitude° N, $longitude° W
- Address: $address

Provide response ONLY as a JSON object with these EXACT fields (no additional text):
{
  "soilMoisture": "percentage value like 18%",
  "soilMoistureChange": "change value like -4% WoW (Week over Week from last 7 days)",
  "isSoilMoistureLow": true or false,
  "soilMoistureRecommendation": "brief recommendation about irrigation based on current conditions",
  "yieldProjection": "numeric value like 64.2",
  "yieldUnit": "unit like bu/acre or tonnes/hectare",
  "yieldComparison": "comparison with average for this time of year",
  "urgentAlert": "urgent weather alert for next 24-48 hours if any, or null",
  "alertDescription": "description of alert if any, or null"
}

CRITICAL REQUIREMENTS:
1. Base ALL data on TODAY'S date: $formattedDate
2. Weather alerts should be for the NEXT 24-48 hours from today
3. Soil moisture should reflect CURRENT conditions
4. Use REALISTIC values appropriate for the location and current season
5. Return ONLY the JSON object, no additional text or explanation
''';

      // Make API request
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 1,
          'max_completion_tokens': 300,
          'top_p': 1,
          'stream': false,
        }),
      );

      print('📡 API Response Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        
        // Extract the content from the response
        final content = responseData['choices']?[0]?['message']?['content'] as String?;
        
        if (content == null) {
          print('❌ No content in API response');
          return InsightsData.empty();
        }

        print('📄 Raw API Content: $content');

        // Parse the JSON content
        try {
          // Remove any markdown code blocks if present
          String cleanedContent = content.trim();
          if (cleanedContent.startsWith('```json')) {
            cleanedContent = cleanedContent.substring(7);
          }
          if (cleanedContent.startsWith('```')) {
            cleanedContent = cleanedContent.substring(3);
          }
          if (cleanedContent.endsWith('```')) {
            cleanedContent = cleanedContent.substring(0, cleanedContent.length - 3);
          }
          cleanedContent = cleanedContent.trim();

          final Map<String, dynamic> insightsJson = jsonDecode(cleanedContent);
          
          print('✅ Successfully parsed insights data');
          
          return InsightsData.fromJson(insightsJson);
        } catch (e) {
          print('❌ Error parsing insights JSON: $e');
          print('Content was: $content');
          return InsightsData.empty();
        }
      } else {
        print('❌ API Error: ${response.statusCode} - ${response.body}');
        return InsightsData.empty();
      }
    } catch (e) {
      print('❌ Error fetching insights: $e');
      return InsightsData.empty();
    }
  }

  /// Fetches price history for a specific crop type and location
  /// 
  /// [cropType] - Type of crop (e.g., "Wheat", "Rice", "Corn")
  /// [latitude] - Location latitude
  /// [longitude] - Location longitude
  /// [address] - Human-readable address
  static Future<PriceHistoryData> fetchPriceHistoryForCrop({
    required String cropType,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    try {
      print('📊 Fetching price history for $cropType at: $address');

      // Get current date
      final now = DateTime.now();
      final formattedDate = '${now.day}-${now.month}-${now.year}';

      // Create the prompt
      final prompt = '''
You are an agricultural market data AI. Provide 90-day price history for the specified crop.

IMPORTANT: Provide data based on TODAY'S DATE: $formattedDate

Crop Information:
- Crop Type: $cropType
- Location: $address
- Coordinates: $latitude° N, $longitude° W

Provide response ONLY as a JSON object with EXACTLY 10-12 price points covering the last 90 days:
{
  "pricePoints": [
    {"date": "Aug 01", "price": 2100.0, "isHighlighted": false},
    {"date": "Aug 15", "price": 2250.0, "isHighlighted": false},
    {"date": "Sep 01", "price": 2400.0, "isHighlighted": false},
    {"date": "Sep 15", "price": 2200.0, "isHighlighted": false},
    {"date": "Oct 01", "price": 2550.0, "isHighlighted": false},
    {"date": "Oct 15", "price": 2800.0, "isHighlighted": false},
    {"date": "Nov 01", "price": 2650.0, "isHighlighted": false},
    {"date": "Nov 15", "price": 2900.0, "isHighlighted": false},
    {"date": "Dec 01", "price": 3100.0, "isHighlighted": false},
    {"date": "Today", "price": 3250.0, "isHighlighted": true}
  ]
}

CRITICAL REQUIREMENTS:
1. Prices should be in INR (Indian Rupees) per Quintal
2. Last price point MUST have date "Today" and isHighlighted: true
3. Provide realistic market prices for $cropType in the $address region
4. Dates should go backwards from today covering approximately 90 days
5. Show realistic price fluctuations based on seasonal patterns
6. Return ONLY the JSON object with pricePoints array, no additional text
''';

      // Make API request
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 0.8,
          'max_completion_tokens': 500,
          'top_p': 1,
          'stream': false,
        }),
      );

      print('📡 Price History API Response Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        
        // Extract the content from the response
        final content = responseData['choices']?[0]?['message']?['content'] as String?;
        
        if (content == null) {
          print('❌ No content in price history API response');
          return PriceHistoryData.empty(cropType);
        }

        print('📄 Raw Price History Content: $content');

        // Parse the JSON content
        try {
          // Remove any markdown code blocks if present
          String cleanedContent = content.trim();
          if (cleanedContent.startsWith('```json')) {
            cleanedContent = cleanedContent.substring(7);
          }
          if (cleanedContent.startsWith('```')) {
            cleanedContent = cleanedContent.substring(3);
          }
          if (cleanedContent.endsWith('```')) {
            cleanedContent = cleanedContent.substring(0, cleanedContent.length - 3);
          }
          cleanedContent = cleanedContent.trim();

          final Map<String, dynamic> priceJson = jsonDecode(cleanedContent);
          
          print('✅ Successfully parsed price history data');
          
          return PriceHistoryData(
            cropType: cropType,
            pricePoints: (priceJson['pricePoints'] as List)
                .map((p) => PricePoint.fromJson(p as Map<String, dynamic>))
                .toList(),
            currency: 'INR',
            unit: 'Quintal',
            fetchedAt: DateTime.now(),
          );
        } catch (e) {
          print('❌ Error parsing price history JSON: $e');
          print('Content was: $content');
          return PriceHistoryData.empty(cropType);
        }
      } else {
        print('❌ Price History API Error: ${response.statusCode} - ${response.body}');
        return PriceHistoryData.empty(cropType);
      }
    } catch (e) {
      print('❌ Error fetching price history: $e');
      return PriceHistoryData.empty(cropType);
    }
  }

  /// Fetch insights with usage tracking and limit checking
  /// Throws [UsageLimitReachedException] if limit is reached
  static Future<InsightsData> fetchInsightsWithTracking({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    // Check if user can use this feature
    final canUse = await DeviceService.canUseFeature('field-conditions');
    
    if (!canUse) {
      final remaining = await DeviceService.getRemainingUsage('field-conditions');
      print('🚫 Field conditions limit reached. Remaining: $remaining');
      throw UsageLimitReachedException(
        feature: 'field-conditions',
        message: 'You have reached the maximum limit for field conditions requests.',
      );
    }

    // Proceed with fetching insights
    try {
      final insightsData = await fetchInsightsForLocation(
        latitude: latitude,
        longitude: longitude,
        address: address,
      );

      // Increment usage only on success (not empty data)
      if (insightsData.soilMoisture.isNotEmpty) {
        await DeviceService.incrementUsage('field-conditions');
        print('✅ Field conditions fetched successfully. Usage incremented.');
      }

      return insightsData;
    } catch (e) {
      print('❌ Error in fetchInsightsWithTracking: $e');
      rethrow;
    }
  }

  /// Fetch price history with usage tracking and limit checking
  /// Throws [UsageLimitReachedException] if limit is reached
  static Future<PriceHistoryData> fetchPriceHistoryWithTracking({
    required String cropType,
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    // Check if user can use this feature
    final canUse = await DeviceService.canUseFeature('price-history');
    
    if (!canUse) {
      final remaining = await DeviceService.getRemainingUsage('price-history');
      print('🚫 Price history limit reached. Remaining: $remaining');
      throw UsageLimitReachedException(
        feature: 'price-history',
        message: 'You have reached the maximum limit for price history requests.',
      );
    }

    // Proceed with fetching price history
    try {
      final priceHistoryData = await fetchPriceHistoryForCrop(
        cropType: cropType,
        latitude: latitude,
        longitude: longitude,
        address: address,
      );

      // Increment usage only on success (not empty data)
      if (priceHistoryData.pricePoints.isNotEmpty) {
        await DeviceService.incrementUsage('price-history');
        print('✅ Price history fetched successfully. Usage incremented.');
      }

      return priceHistoryData;
    } catch (e) {
      print('❌ Error in fetchPriceHistoryWithTracking: $e');
      rethrow;
    }
  }
}

/// Exception thrown when usage limit is reached
class UsageLimitReachedException implements Exception {
  final String feature;
  final String message;

  UsageLimitReachedException({
    required this.feature,
    required this.message,
  });

  @override
  String toString() => 'UsageLimitReachedException: $message (Feature: $feature)';
}
