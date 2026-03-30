import 'package:get/get.dart';
import '../models/crop_listing_model.dart';
import '../services/mongodb_service.dart';

class HomeController extends GetxController {
  // Observable list of crop listings
  final cropListings = <CropListing>[].obs;
  
  // Loading state
  final isLoading = false.obs;
  
  // Error message
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCropListings();
  }

  Future<void> fetchCropListings() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      // Fetch data from MongoDB
      final listings = await MongoDBService.fetchCropListings();
      cropListings.value = listings;
      
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Failed to load crop listings: $e';
      
      Get.snackbar(
        'Error',
        'Failed to load crop listings',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> refreshListings() async {
    await fetchCropListings();
  }
}
