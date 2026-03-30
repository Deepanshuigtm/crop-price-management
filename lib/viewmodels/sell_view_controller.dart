import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geocoding/geocoding.dart';
import '../models/crop_listing_model.dart';
import '../services/mongodb_service.dart';

class SellViewController extends GetxController {
  // Form fields
  final selectedCropType = 'Wheat'.obs;
  final selectedQualityGrade = 'Premium'.obs;
  final varietyController = TextEditingController();
  final quantityController = TextEditingController();
  final priceController = TextEditingController();

  // Location
  final currentLocation = Rxn<LocationData>();
  final isLoadingLocation = false.obs;

  // Saving state
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeMongoDB();
    _getCurrentLocation();
  }

  @override
  void onClose() {
    varietyController.dispose();
    quantityController.dispose();
    priceController.dispose();
    super.onClose();
  }

  Future<void> _initializeMongoDB() async {
    try {
      await MongoDBService.connect();
    } catch (e) {
      Get.snackbar(
        'Database Error',
        'Failed to connect to database: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      isLoadingLocation.value = true;

      // Request location permission
      final status = await Permission.location.request();
      if (!status.isGranted) {
        Get.snackbar(
          'Permission Denied',
          'Location permission is required to list crops',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        isLoadingLocation.value = false;
        return;
      }

      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          'Location Service Disabled',
          'Please enable location services',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        isLoadingLocation.value = false;
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Get address from coordinates using reverse geocoding
      String address = 'Unknown Location';
      String placeName = 'Current Location';
      
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks.first;
          
          // Build a readable address
          List<String> addressParts = [];
          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            addressParts.add(place.subLocality!);
          }
          if (place.locality != null && place.locality!.isNotEmpty) {
            addressParts.add(place.locality!);
          }
          if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
            addressParts.add(place.administrativeArea!);
          }
          if (place.country != null && place.country!.isNotEmpty) {
            addressParts.add(place.country!);
          }
          
          if (addressParts.isNotEmpty) {
            address = addressParts.join(', ');
          }
          
          // Use locality or subLocality as the place name
          if (place.locality != null && place.locality!.isNotEmpty) {
            placeName = place.locality!;
          } else if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            placeName = place.subLocality!;
          } else if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
            placeName = place.administrativeArea!;
          }
        }
      } catch (e) {
        print('Geocoding error: $e');
        // If geocoding fails, use coordinates as fallback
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

      isLoadingLocation.value = false;
    } catch (e) {
      isLoadingLocation.value = false;
      Get.snackbar(
        'Location Error',
        'Failed to get location: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> refreshLocation() async {
    await _getCurrentLocation();
  }

  bool _validateForm() {
    if (varietyController.text.trim().isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please enter crop variety',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return false;
    }

    if (quantityController.text.trim().isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please enter quantity',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return false;
    }

    if (priceController.text.trim().isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please enter price',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return false;
    }

    if (currentLocation.value == null) {
      Get.snackbar(
        'Validation Error',
        'Location not available. Please enable location services',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  Future<void> submitListing() async {
    if (!_validateForm()) return;

    try {
      isSaving.value = true;

      // Parse values
      final quantity = double.tryParse(quantityController.text.trim());
      final price = double.tryParse(priceController.text.trim());

      if (quantity == null || price == null) {
        Get.snackbar(
          'Validation Error',
          'Please enter valid numbers for quantity and price',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        isSaving.value = false;
        return;
      }

      // Create crop listing
      final cropListing = CropListing(
        cropType: selectedCropType.value,
        variety: varietyController.text.trim(),
        quantity: quantity,
        qualityGrade: selectedQualityGrade.value,
        price: price,
        location: currentLocation.value!,
        createdAt: DateTime.now(),
      );

      // Save to MongoDB
      await MongoDBService.insertCropListing(cropListing.toJson());

      // Show success message
      Get.snackbar(
        'Success',
        'Your crop has been listed successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Clear form
      _clearForm();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to list crop: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  void _clearForm() {
    varietyController.clear();
    quantityController.clear();
    priceController.clear();
    selectedCropType.value = 'Wheat';
    selectedQualityGrade.value = 'Premium';
  }
}
