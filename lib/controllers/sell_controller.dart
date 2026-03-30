import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../models/crop_listing_model.dart';
import '../services/mongodb_service.dart';
import '../core/theme.dart';
import 'market_controller.dart';

class SellController extends GetxController with WidgetsBindingObserver {
  // Form fields
  final selectedCropType = 'Wheat'.obs;
  final selectedQualityGrade = 'Premium'.obs;
  final varietyController = TextEditingController();
  final quantityController = TextEditingController();
  final priceController = TextEditingController();

  // Image
  final Rxn<File> selectedImage = Rxn<File>();
  final ImagePicker _imagePicker = ImagePicker();

  // Location
  final currentLocation = Rxn<LocationData>();
  final isLoadingLocation = false.obs;

  // Saving state
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initializeMongoDB();
    _getCurrentLocation();
  }
  
  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    varietyController.dispose();
    quantityController.dispose();
    priceController.dispose();
    super.onClose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // When app resumes (e.g., from settings), retry location if not available
      if (currentLocation.value == null && !isLoadingLocation.value) {
        print('App resumed - retrying location');
        Future.delayed(const Duration(milliseconds: 500), () {
          _getCurrentLocation();
        });
      }
    }
  }

  Future<void> _initializeMongoDB() async {
    try {
      // Check if already connected
      if (MongoDBService.collection != null) {
        print('MongoDB already connected');
        return;
      }
      
      await MongoDBService.connect();
      print('MongoDB connected successfully in SellController');
    } catch (e) {
      print('Database connection error in SellController: $e');
      Get.snackbar(
        'Database Connection Error',
        'Unable to connect to database. Please check your internet connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      isLoadingLocation.value = true;

      // First check and request permission
      var permissionStatus = await Permission.location.status;
      
      print('Initial permission status: $permissionStatus');
      
      // If denied, request permission
      if (permissionStatus.isDenied || permissionStatus.isRestricted) {
        permissionStatus = await Permission.location.request();
        print('After request permission status: $permissionStatus');
      }

      // Handle permission permanently denied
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

      // If still denied after request
      if (permissionStatus.isDenied) {
        isLoadingLocation.value = false;
        Get.snackbar(
          'Permission Denied',
          'Location permission is required to list crops for sale',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      // Permission is granted, now check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      print('Location service enabled: $serviceEnabled');
      
      if (!serviceEnabled) {
        isLoadingLocation.value = false;
        
        // Try to open location settings
        Get.snackbar(
          'Location Service Disabled',
          'Please enable location services in your device settings',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
          mainButton: TextButton(
            onPressed: () async {
              // Try to open location settings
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
      
      // Get current position with timeout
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

  Future<void> refreshLocation() async {
    print('Refreshing location...');
    await _getCurrentLocation();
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
        'Location Required',
        'Location is mandatory to list crops. Please enable location services and grant permission.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
      return false;
    }

    return true;
  }

  Future<void> submitListing() async {
    if (!_validateForm()) return;

    try {
      isSaving.value = true;

      // Ensure MongoDB is connected
      if (MongoDBService.collection == null) {
        await MongoDBService.connect();
      }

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

      // Refresh marketplace data if MarketController is active
      if (Get.isRegistered<MarketController>()) {
        try {
          final marketController = Get.find<MarketController>();
          await marketController.refreshListings();
          print('Marketplace data refreshed after new listing');
        } catch (e) {
          print('Failed to refresh marketplace: $e');
        }
      }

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
      print('Error submitting listing: $e');
      Get.snackbar(
        'Error',
        'Failed to list crop. Please check your internet connection and try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> pickImage() async {
    try {
      // Show bottom sheet to choose between camera and gallery
      final result = await Get.bottomSheet<ImageSource>(
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Choose Image Source',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: Icon(Icons.camera_alt, color: AppColors.primary),
                  title: const Text('Camera'),
                  subtitle: const Text('Take a new photo'),
                  onTap: () => Get.back(result: ImageSource.camera),
                ),
                ListTile(
                  leading: Icon(Icons.photo_library, color: AppColors.primary),
                  title: const Text('Gallery'),
                  subtitle: const Text('Choose from existing photos'),
                  onTap: () => Get.back(result: ImageSource.gallery),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        isDismissible: true,
      );

      if (result == null) return;

      // Pick image from selected source
      final XFile? image = await _imagePicker.pickImage(
        source: result,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        selectedImage.value = File(image.path);
        Get.snackbar(
          'Success',
          'Image selected successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      print('Error picking image: $e');
      Get.snackbar(
        'Error',
        'Failed to pick image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _clearForm() {
    varietyController.clear();
    quantityController.clear();
    priceController.clear();
    selectedCropType.value = 'Wheat';
    selectedQualityGrade.value = 'Premium';
    selectedImage.value = null;
  }
}
