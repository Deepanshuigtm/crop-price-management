import 'package:get/get.dart';
import '../models/crop_listing_model.dart';
import '../services/mongodb_service.dart';

class MarketController extends GetxController {
  final RxList<CropListing> cropListings = <CropListing>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _ensureMongoDBConnection();
  }

  Future<void> _ensureMongoDBConnection() async {
    try {
      // Check if already connected
      if (MongoDBService.collection == null) {
        print('MongoDB not connected, attempting to connect...');
        await MongoDBService.connect();
      }
      await fetchMarketListings();
    } catch (e) {
      print('Failed to initialize MongoDB in MarketController: $e');
      errorMessage.value = 'Database connection failed. Please check your internet connection.';
      isLoading.value = false;
    }
  }

  Future<void> fetchMarketListings() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final listings = await MongoDBService.fetchCropListings();
      cropListings.value = listings;
      
      if (listings.isEmpty) {
        errorMessage.value = 'No listings available';
      }
    } catch (e) {
      errorMessage.value = 'Failed to load listings: $e';
      print('Error in MarketController: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshListings() async {
    await fetchMarketListings();
  }

  String formatPrice(double price) {
    return '\$${price.toStringAsFixed(2)}';
  }

  String formatQuantity(double quantity) {
    if (quantity >= 1000) {
      return '${(quantity / 1000).toStringAsFixed(1)} MT';
    }
    return '${quantity.toStringAsFixed(0)} kg';
  }

  String getCropDisplayName(CropListing listing) {
    if (listing.variety.isNotEmpty) {
      return '${listing.variety} ${listing.cropType}';
    }
    return listing.cropType;
  }
}
