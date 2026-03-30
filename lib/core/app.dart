import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import '../viewmodels/counter_viewmodel.dart';
import '../views/main_scaffold.dart';
import 'theme.dart';

/// Root application widget with Provider setup and routing
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Register all ViewModels here
        ChangeNotifierProvider(create: (_) => CounterViewModel()),
      ],
      child: GetMaterialApp(
        title: 'Crop Management',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // Use MainScaffold as home to keep bottom nav persistent
        home: const MainScaffold(initialIndex: 0),
      ),
    );
  }
}
