import 'package:mongo_dart/mongo_dart.dart';
import '../models/crop_listing_model.dart';
import '../models/user_model.dart';

class MongoDBService {
  static const String connectionString =
      'mongodb+srv://2208deepanshu_db_user:57qD-7LhZ3%409PH3@cluster0.nkxifxl.mongodb.net/crop_management_db';
  static const String databaseName = 'crop_management_db';
  static const String devicesCollectionName = 'market_place';
  static const String usersCollectionName = 'users';

  static Db? _db;
  static DbCollection? _collection;
  static DbCollection? _usersCollection;

  static Future<void> connect() async {
    try {
      _db = await Db.create(connectionString);
      await _db!.open();
      _collection = _db!.collection(devicesCollectionName);
      _usersCollection = _db!.collection(usersCollectionName);
      print('Connected to MongoDB successfully');
    } catch (e) {
      print('Error connecting to MongoDB: $e');
      rethrow;
    }
  }

  static DbCollection? get collection => _collection;
  static DbCollection? get usersCollection => _usersCollection;

  static Future<void> insertCropListing(Map<String, dynamic> data) async {
    try {
      if (_collection == null) {
        await connect();
      }
      await _collection!.insertOne(data);
      print('Crop listing inserted successfully');
    } catch (e) {
      print('Error inserting crop listing: $e');
      rethrow;
    }
  }

  static Future<List<CropListing>> fetchCropListings() async {
    try {
      if (_collection == null) {
        await connect();
      }
      
      // Fetch all documents, sorted by creation date (newest first)
      final documents = await _collection!
          .find(where.sortBy('createdAt', descending: true))
          .toList();
      
      // Convert documents to CropListing objects
      final listings = documents.map((doc) {
        try {
          return CropListing.fromJson(doc);
        } catch (e) {
          print('Error parsing crop listing: $e');
          return null;
        }
      }).whereType<CropListing>().toList();
      
      print('Fetched ${listings.length} crop listings');
      return listings;
    } catch (e) {
      print('Error fetching crop listings: $e');
      rethrow;
    }
  }

  // User-related methods
  static Future<User?> getUserByDeviceId(String deviceId) async {
    try {
      if (_usersCollection == null) {
        await connect();
      }
      
      final document = await _usersCollection!.findOne(where.eq('deviceId', deviceId));
      
      if (document != null) {
        print('User found for device ID: $deviceId');
        return User.fromJson(document);
      }
      
      print('No user found for device ID: $deviceId');
      return null;
    } catch (e) {
      print('Error fetching user by device ID: $e');
      rethrow;
    }
  }

  static Future<void> insertUser(User user) async {
    try {
      if (_usersCollection == null) {
        await connect();
      }
      
      await _usersCollection!.insertOne(user.toJson());
      print('User inserted successfully for device ID: ${user.deviceId}');
    } catch (e) {
      print('Error inserting user: $e');
      rethrow;
    }
  }

  static Future<void> updateUserUsageData(String deviceId, Map<String, int> usageData) async {
    try {
      if (_usersCollection == null) {
        await connect();
      }
      
      await _usersCollection!.updateOne(
        where.eq('deviceId', deviceId),
        modify.set('usageData', usageData).set('updatedAt', DateTime.now().toIso8601String()),
      );
      print('User usage data updated for device ID: $deviceId');
    } catch (e) {
      print('Error updating user usage data: $e');
      rethrow;
    }
  }

  static Future<void> close() async {
    await _db?.close();
  }
}
