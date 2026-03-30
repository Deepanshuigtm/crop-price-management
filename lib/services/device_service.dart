import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'mongodb_service.dart';

class DeviceService {
  static const String _deviceIdKey = 'device_id';
  static const String _usageDataKey = 'usage_data';

  /// Initialize device and sync with MongoDB
  /// This method checks for device ID in SharedPreferences,
  /// generates one if needed, and syncs with MongoDB
  static Future<void> initializeDevice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Check if device ID exists in SharedPreferences
      String? deviceId = prefs.getString(_deviceIdKey);
      
      if (deviceId == null || deviceId.isEmpty) {
        print('📱 No device ID found, generating new one...');
        // Generate new device ID
        deviceId = await _generateDeviceId();
        
        // Check if device ID exists in MongoDB
        final existingUser = await MongoDBService.getUserByDeviceId(deviceId);
        
        if (existingUser != null) {
          // Device exists in DB, fetch usage data
          print('✅ Device found in MongoDB, syncing usage data...');
          await _saveToSharedPreferences(deviceId, existingUser.usageData);
        } else {
          // Device doesn't exist in DB, create new user
          print('📝 Device not found in MongoDB, creating new user...');
          final usageData = User.defaultUsageData();
          
          final newUser = User(
            deviceId: deviceId,
            usageData: usageData,
            createdAt: DateTime.now(),
          );
          
          await MongoDBService.insertUser(newUser);
          await _saveToSharedPreferences(deviceId, usageData);
        }
      } else {
        print('✅ Device ID found in SharedPreferences: $deviceId');
        // Optionally sync with MongoDB to ensure consistency
        await _syncWithMongoDB(deviceId, prefs);
      }
    } catch (e) {
      print('❌ Error initializing device: $e');
      rethrow;
    }
  }

  /// Generate a unique device ID based on device information
  static Future<String> _generateDeviceId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      String deviceIdentifier = '';
      
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        // Combine device info to create unique identifier
        deviceIdentifier = '${androidInfo.id}_${androidInfo.device}_${androidInfo.model}_${androidInfo.product}';
        print('📱 Android Device Info: $deviceIdentifier');
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceIdentifier = '${iosInfo.identifierForVendor}_${iosInfo.model}_${iosInfo.systemVersion}';
        print('📱 iOS Device Info: $deviceIdentifier');
      }
      
      // Generate UUID v5 using the device identifier
      const uuid = Uuid();
      // Use a namespace UUID (can be any valid UUID, using URL namespace here)
      const namespaceUuid = 'crop-management-app-2026';
      final deviceUuid = uuid.v5(Uuid.NAMESPACE_URL, namespaceUuid + deviceIdentifier);
      
      print('✅ Generated Device UUID: $deviceUuid');
      return deviceUuid;
    } catch (e) {
      print('❌ Error generating device ID: $e');
      // Fallback to random UUID v4 if device info fails
      const uuid = Uuid();
      return uuid.v4();
    }
  }

  /// Save device ID and usage data to SharedPreferences
  static Future<void> _saveToSharedPreferences(
    String deviceId, 
    Map<String, int> usageData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_deviceIdKey, deviceId);
      
      // Convert usage data to string format for storage
      final usageDataString = usageData.entries
          .map((e) => '${e.key}:${e.value}')
          .join(',');
      await prefs.setString(_usageDataKey, usageDataString);
      
      print('💾 Saved to SharedPreferences - Device ID: $deviceId, Usage: $usageDataString');
    } catch (e) {
      print('❌ Error saving to SharedPreferences: $e');
      rethrow;
    }
  }

  /// Sync local SharedPreferences with MongoDB
  static Future<void> _syncWithMongoDB(String deviceId, SharedPreferences prefs) async {
    try {
      final user = await MongoDBService.getUserByDeviceId(deviceId);
      
      if (user != null) {
        // Update local storage with MongoDB data
        await _saveToSharedPreferences(deviceId, user.usageData);
        print('🔄 Synced usage data from MongoDB');
      } else {
        // Device ID in SharedPreferences but not in MongoDB
        // Create new user entry
        print('⚠️ Device ID in local storage but not in MongoDB, creating entry...');
        final usageDataString = prefs.getString(_usageDataKey);
        Map<String, int> usageData;
        
        if (usageDataString != null && usageDataString.isNotEmpty) {
          usageData = _parseUsageDataString(usageDataString);
        } else {
          usageData = User.defaultUsageData();
        }
        
        final newUser = User(
          deviceId: deviceId,
          usageData: usageData,
          createdAt: DateTime.now(),
        );
        
        await MongoDBService.insertUser(newUser);
      }
    } catch (e) {
      print('❌ Error syncing with MongoDB: $e');
      // Don't rethrow, allow app to continue even if sync fails
    }
  }

  /// Get current device ID from SharedPreferences
  static Future<String?> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_deviceIdKey);
  }

  /// Get usage data from SharedPreferences
  static Future<Map<String, int>> getUsageData() async {
    final prefs = await SharedPreferences.getInstance();
    final usageDataString = prefs.getString(_usageDataKey);
    
    if (usageDataString != null && usageDataString.isNotEmpty) {
      return _parseUsageDataString(usageDataString);
    }
    
    return User.defaultUsageData();
  }

  /// Update usage data for a specific feature
  static Future<void> incrementUsage(String feature) async {
    try {
      final deviceId = await getDeviceId();
      if (deviceId == null) {
        print('⚠️ No device ID found, cannot increment usage');
        return;
      }
      
      final usageData = await getUsageData();
      usageData[feature] = (usageData[feature] ?? 0) + 1;
      
      // Update both SharedPreferences and MongoDB
      await _saveToSharedPreferences(deviceId, usageData);
      await MongoDBService.updateUserUsageData(deviceId, usageData);
      
      print('📊 Incremented usage for $feature: ${usageData[feature]}');
    } catch (e) {
      print('❌ Error incrementing usage: $e');
    }
  }

  /// Check if a feature can be used (within usage limits)
  /// Returns true if feature can be used, false if limit reached
  static Future<bool> canUseFeature(String feature) async {
    try {
      final usageData = await getUsageData();
      final currentUsage = usageData[feature] ?? 0;
      final maxLimit = usageData['max-limit'] ?? 30;
      
      print('🔍 Checking limit for $feature: $currentUsage / $maxLimit');
      return currentUsage < maxLimit;
    } catch (e) {
      print('❌ Error checking feature limit: $e');
      return false;
    }
  }

  /// Get remaining usage for a specific feature
  static Future<int> getRemainingUsage(String feature) async {
    try {
      final usageData = await getUsageData();
      final currentUsage = usageData[feature] ?? 0;
      final maxLimit = usageData['max-limit'] ?? 30;
      
      return (maxLimit - currentUsage).clamp(0, maxLimit);
    } catch (e) {
      print('❌ Error getting remaining usage: $e');
      return 0;
    }
  }

  /// Parse usage data string from SharedPreferences
  static Map<String, int> _parseUsageDataString(String usageDataString) {
    try {
      final entries = usageDataString.split(',');
      final Map<String, int> usageData = {};
      
      for (final entry in entries) {
        final parts = entry.split(':');
        if (parts.length == 2) {
          usageData[parts[0]] = int.tryParse(parts[1]) ?? 0;
        }
      }
      
      return usageData;
    } catch (e) {
      print('❌ Error parsing usage data: $e');
      return User.defaultUsageData();
    }
  }
}
