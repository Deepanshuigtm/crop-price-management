import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/crop_listing_model.dart';
import '../models/insights_model.dart';
import '../services/groq_service.dart';
import '../views/pricing_view.dart';

class InsightsController extends GetxController {
  // Location
  final currentLocation = Rxn<LocationData>();
  final isLoadingLocation = false.obs;

  // Insights data
  final insightsData = Rxn<InsightsData>();
  final isLoadingInsights = false.obs;

  // Price history data
  final priceHistoryData = Rxn<PriceHistoryData>();
  final isLoadingPriceHistory = false.obs;
  final selectedCropType = 'Wheat'.obs; // Default crop type

  @override
  void onInit() {
    super.onInit();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    try {
      // First try to load from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final savedLatitude = prefs.getDouble('location_latitude');
      final savedLongitude = prefs.getDouble('location_longitude');
      final savedAddress = prefs.getString('location_address');
      final savedName = prefs.getString('location_name');

      if (savedLatitude != null && 
          savedLongitude != null && 
          savedAddress != null && 
          savedName != null) {
        print('📍 Loaded location from SharedPreferences');
        currentLocation.value = LocationData(
          latitude: savedLatitude,
          longitude: savedLongitude,
          address: savedAddress,
          name: savedName,
        );
        
        // Fetch insights with saved location
        await fetchInsights();
        await fetchPriceHistory();
      } else {
        print('📍 No saved location, fetching current location...');
        await _getCurrentLocation();
      }
    } catch (e) {
      print('Error initializing location: $e');
      await _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      isLoadingLocation.value = true;

      // Check and request permission
      var permissionStatus = await Permission.location.status;
      
      print('Initial permission status: $permissionStatus');
      
      if (permissionStatus.isDenied || permissionStatus.isRestricted) {
        permissionStatus = await Permission.location.request();
        print('After request permission status: $permissionStatus');
      }

      if (permissionStatus.isPermanentlyDenied) {
        isLoadingLocation.value = false;
        Get.snackbar(
          'Permission Required',
          'Please enable location permission in app settings',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
          mainButton: TextButton(
            onPressed: () {
              openAppSettings();
            },
            child: const Text(
              'OPEN SETTINGS',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
        return;
      }

      if (permissionStatus.isDenied) {
        isLoadingLocation.value = false;
        Get.snackbar(
          'Permission Denied',
          'Location permission is required to fetch insights',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      print('Location service enabled: $serviceEnabled');
      
      if (!serviceEnabled) {
        isLoadingLocation.value = false;
        
        Get.snackbar(
          'Location Service Disabled',
          'Please enable location services in your device settings',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
          mainButton: TextButton(
            onPressed: () async {
              await Geolocator.openLocationSettings();
            },
            child: const Text(
              'OPEN SETTINGS',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
        return;
      }

      print('Getting position...');
      
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 30),
        ),
      );

      print('Position acquired: ${position.latitude}, ${position.longitude}');

      // Get address from coordinates using reverse geocoding
      String address = 'Unknown Location';
      String placeName = 'Current Location';
      
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        print('Geocoding placemarks found: ${placemarks.length}');
        
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks.first;
          print('Place details: locality=${place.locality ?? "null"}, subLocality=${place.subLocality ?? "null"}, administrativeArea=${place.administrativeArea ?? "null"}, country=${place.country ?? "null"}');
          
          // Build a readable address
          List<String> addressParts = [];
          final subLocality = place.subLocality;
          if (subLocality != null && subLocality.isNotEmpty) {
            addressParts.add(subLocality);
          }
          final locality = place.locality;
          if (locality != null && locality.isNotEmpty) {
            addressParts.add(locality);
          }
          final administrativeArea = place.administrativeArea;
          if (administrativeArea != null && administrativeArea.isNotEmpty) {
            addressParts.add(administrativeArea);
          }
          final country = place.country;
          if (country != null && country.isNotEmpty) {
            addressParts.add(country);
          }
          
          if (addressParts.isNotEmpty) {
            address = addressParts.join(', ');
          }
          
          // Use locality or subLocality as the place name
          if (locality != null && locality.isNotEmpty) {
            placeName = locality;
          } else if (subLocality != null && subLocality.isNotEmpty) {
            placeName = subLocality;
          } else if (administrativeArea != null && administrativeArea.isNotEmpty) {
            placeName = administrativeArea;
          }
          
          print('Extracted address: $address');
          print('Extracted place name: $placeName');
        }
      } catch (e) {
        print('Geocoding error: $e');
        address = '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        placeName = 'Location';
      }

      // Create location data
      currentLocation.value = LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
        name: placeName,
      );

      // Save to SharedPreferences
      await _saveLocationToPreferences(currentLocation.value!);

      isLoadingLocation.value = false;
      
      Get.snackbar(
        'Location Acquired',
        'Your farm location has been set: $placeName',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Fetch insights with new location
      await fetchInsights();
      await fetchPriceHistory();
    } catch (e) {
      isLoadingLocation.value = false;
      currentLocation.value = null;
      print('Location error details: $e');
      
      String errorMessage = 'Failed to get location';
      if (e.toString().contains('PERMISSION')) {
        errorMessage = 'Location permission denied';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'Location request timed out. Please check GPS signal';
      }
      
      Get.snackbar(
        'Location Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }
  }

  Future<void> _saveLocationToPreferences(LocationData location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('location_latitude', location.latitude);
      await prefs.setDouble('location_longitude', location.longitude);
      await prefs.setString('location_address', location.address);
      await prefs.setString('location_name', location.name);
      print('💾 Saved location to SharedPreferences');
    } catch (e) {
      print('Error saving location to SharedPreferences: $e');
    }
  }

  Future<void> refreshLocation() async {
    print('Refreshing location...');
    await _getCurrentLocation();
  }

  Future<void> fetchInsights() async {
    if (currentLocation.value == null) {
      print('❌ Cannot fetch insights: no location available');
      return;
    }

    try {
      isLoadingInsights.value = true;

      final location = currentLocation.value!;
      final data = await GroqService.fetchInsightsWithTracking(
        latitude: location.latitude,
        longitude: location.longitude,
        address: location.address,
      );

      insightsData.value = data;
      isLoadingInsights.value = false;

      print('✅ Insights fetched successfully');
    } on UsageLimitReachedException catch (e) {
      isLoadingInsights.value = false;
      print('🚫 Usage limit reached: ${e.message}');
      
      // Show limit reached dialog
      _showLimitReachedDialog(feature: 'Field Conditions');
    } catch (e) {
      isLoadingInsights.value = false;
      print('❌ Error fetching insights: $e');
      
      Get.snackbar(
        'Insights Error',
        'Failed to fetch insights. Using default data.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      
      // Use default data
      insightsData.value = InsightsData.empty();
    }
  }

  Future<void> refreshInsights() async {
    await fetchInsights();
  }

  Future<void> fetchPriceHistory() async {
    if (currentLocation.value == null) {
      print('❌ Cannot fetch price history: no location available');
      return;
    }

    try {
      isLoadingPriceHistory.value = true;

      final location = currentLocation.value!;
      final data = await GroqService.fetchPriceHistoryWithTracking(
        cropType: selectedCropType.value,
        latitude: location.latitude,
        longitude: location.longitude,
        address: location.address,
      );

      priceHistoryData.value = data;
      isLoadingPriceHistory.value = false;

      print('✅ Price history fetched successfully for ${selectedCropType.value}');
    } on UsageLimitReachedException catch (e) {
      isLoadingPriceHistory.value = false;
      print('🚫 Usage limit reached: ${e.message}');
      
      // Show dialog and navigate to pricing page
      _showLimitReachedDialog(feature: 'Price History');
    } catch (e) {
      isLoadingPriceHistory.value = false;
      print('❌ Error fetching price history: $e');
      
      // Use default data
      priceHistoryData.value = PriceHistoryData.empty(selectedCropType.value);
    }
  }

  void _showLimitReachedDialog({required String feature}) {
    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.block, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text('Limit Reached'),
          ],
        ),
        content: Text(
          'You have reached the maximum limit for $feature requests.\n\nUpgrade your plan to continue accessing this feature.',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.to(() => const PricingView()); // Navigate to pricing page
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
            ),
            child: const Text('View Plans'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void changeCropType(String newCropType) {
    if (selectedCropType.value != newCropType) {
      selectedCropType.value = newCropType;
      fetchPriceHistory(); // Fetch new price history for the selected crop
    }
  }
}
