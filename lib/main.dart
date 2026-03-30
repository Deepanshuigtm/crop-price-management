import 'package:flutter/material.dart';
import 'core/app.dart';
import 'services/mongodb_service.dart';
import 'services/device_service.dart';

/// Entry point of the application
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize MongoDB connection
  try {
    await MongoDBService.connect();
    print('MongoDB initialized successfully');
    
    // Initialize device and sync with MongoDB
    await DeviceService.initializeDevice();
    print('Device initialized successfully');
  } catch (e) {
    print('Failed to initialize MongoDB or Device: $e');
  }
  
  runApp(const MyApp());
}
