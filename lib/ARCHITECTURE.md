# Architecture Guide

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── core/
│   └── app.dart             # Root app widget
├── models/
│   ├── counter_model.dart   # Data models
│   └── crop_listing_model.dart
├── controllers/             # GetX Controllers (for GetX state management)
│   └── sell_controller.dart
├── viewmodels/              # ViewModels (for Provider/MVVM state management)
│   └── counter_viewmodel.dart
├── services/                # Backend services (API, Database)
│   └── mongodb_service.dart
└── views/                   # UI components
    ├── home_view.dart
    └── sell_view.dart
```

## State Management Patterns

This project uses **two state management approaches**:

### 1. **MVVM with Provider** (Legacy/Counter example)
- Uses `viewmodels/` folder
- ViewModels extend `ChangeNotifier`
- Views use `context.watch<T>()` and `context.read<T>()`

### 2. **GetX Pattern** (New features like Sell View)
- Uses `controllers/` folder
- Controllers extend `GetxController`
- Views use `Get.put()` and `Obx()` for reactive updates
- **Recommended for new features**

---

## MVVM Architecture (Provider)

### 1. **Model** (`models/`)
- Represents the data structure
- Pure Dart classes with no dependencies on Flutter
- Immutable with `copyWith` methods for updates
- Example: `CounterModel`

### 2. **View** (`views/`)
- UI layer - only concerned with displaying data
- Uses `StatelessWidget` whenever possible
- Watches ViewModel via `context.watch<T>()` from Provider
- Zero business logic - delegates all actions to ViewModel
- Example: `HomeView`

### 3. **ViewModel** (`viewmodels/`)
- Business logic layer
- Extends `ChangeNotifier` for state management
- Exposes data and methods to Views
- Calls `notifyListeners()` when state changes
- Independent of UI - can be easily unit tested
- Example: `CounterViewModel`

### 4. **Core** (`core/`)
- App-wide configuration
- Sets up dependency injection with `MultiProvider`
- Registers all ViewModels
- Example: `MyApp`

## How It Works

1. **main.dart** initializes the app
2. **app.dart** sets up providers and routes
3. **Views** observe ViewModels using Provider
4. **ViewModels** manage state and business logic
5. **Models** define data structures

## Benefits of MVVM

✅ **Separation of Concerns**: UI, logic, and data are separated
✅ **Testability**: ViewModels can be tested without UI
✅ **Maintainability**: Easy to modify and extend
✅ **Reusability**: ViewModels can be shared across views
✅ **Scalability**: Clear structure for growing applications

## Adding New Features

### Step 1: Create a Model
```dart
// lib/models/crop_model.dart
class CropModel {
  final String name;
  final DateTime plantedDate;
  
  CropModel({required this.name, required this.plantedDate});
  
  CropModel copyWith({String? name, DateTime? plantedDate}) {
    return CropModel(
      name: name ?? this.name,
      plantedDate: plantedDate ?? this.plantedDate,
    );
  }
}
```

### Step 2: Create a ViewModel
```dart
// lib/viewmodels/crop_viewmodel.dart
import 'package:flutter/foundation.dart';
import '../models/crop_model.dart';

class CropViewModel extends ChangeNotifier {
  List<CropModel> _crops = [];
  
  List<CropModel> get crops => _crops;
  
  void addCrop(CropModel crop) {
    _crops.add(crop);
    notifyListeners();
  }
}
```

### Step 3: Create a View
```dart
// lib/views/crop_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/crop_viewmodel.dart';

class CropView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cropViewModel = context.watch<CropViewModel>();
    
    return Scaffold(
      body: ListView.builder(
        itemCount: cropViewModel.crops.length,
        itemBuilder: (context, index) {
          final crop = cropViewModel.crops[index];
          return ListTile(title: Text(crop.name));
        },
      ),
    );
  }
}
```

### Step 4: Register in app.dart
```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => CounterViewModel()),
    ChangeNotifierProvider(create: (_) => CropViewModel()), // Add new ViewModel
  ],
  // ...
)
```

## Running the App

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Testing ViewModels

```dart
test('increment counter increases count', () {
  final viewModel = CounterViewModel();
  viewModel.incrementCounter();
  expect(viewModel.count, 1);
});
```

---

**Note**: This architecture supports both Provider (MVVM) and GetX patterns. Use the pattern that best fits your feature.

---

## GetX Architecture Pattern (Recommended for New Features)

### Why GetX?
- 🚀 **Simpler Syntax**: Less boilerplate than Provider
- ⚡ **Reactive**: Automatic UI updates with `.obs`
- 🎯 **Better Performance**: Only rebuilds what changed
- 🔥 **Built-in Features**: Navigation, state, dependency injection, and more

### Controller Structure (`controllers/`)
Controllers in GetX:
- Extend `GetxController`
- Use `.obs` for reactive variables
- No need for `notifyListeners()`
- Automatic memory management with `onInit()` and `onClose()`

### Example: Adding a GetX Feature

#### Step 1: Create a Model (Same as MVVM)
```dart
// lib/models/crop_listing_model.dart
class CropListing {
  final String cropType;
  final double price;
  // ... other fields
  
  Map<String, dynamic> toJson() { /* ... */ }
  factory CropListing.fromJson(Map<String, dynamic> json) { /* ... */ }
}
```

#### Step 2: Create a Controller (NOT ViewModel)
```dart
// lib/controllers/sell_controller.dart
import 'package:get/get.dart';

class SellController extends GetxController {
  // Reactive variables with .obs
  final selectedCropType = 'Wheat'.obs;
  final isSaving = false.obs;
  final priceController = TextEditingController();
  
  @override
  void onInit() {
    super.onInit();
    // Initialize resources
  }
  
  @override
  void onClose() {
    // Clean up resources
    priceController.dispose();
    super.onClose();
  }
  
  Future<void> submitListing() async {
    isSaving.value = true;
    // Business logic
    isSaving.value = false;
  }
}
```

#### Step 3: Create a View with GetX
```dart
// lib/views/sell_view.dart
import 'package:get/get.dart';
import '../controllers/sell_controller.dart';

class SellView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final controller = Get.put(SellController());
    
    return Scaffold(
      body: Obx(() => 
        // Wraps reactive UI parts
        Text(controller.selectedCropType.value)
      ),
    );
  }
}
```

#### Step 4: Update app.dart to use GetMaterialApp
```dart
// lib/core/app.dart
import 'package:get/get.dart';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(  // Changed from MaterialApp
      home: MainScaffold(),
    );
  }
}
```

### GetX Key Concepts

#### 1. Reactive Variables
```dart
// Observable variable
final count = 0.obs;

// Update value
count.value++;

// In UI
Obx(() => Text('${count.value}'))
```

#### 2. Controller Lifecycle
```dart
class MyController extends GetxController {
  @override
  void onInit() {
    // Called when controller is created
    super.onInit();
  }
  
  @override
  void onClose() {
    // Called when controller is removed
    super.onClose();
  }
}
```

#### 3. Dependency Injection
```dart
// Put (create and register)
Get.put(SellController());

// LazyPut (create only when needed)
Get.lazyPut(() => SellController());

// Get instance
final controller = Get.find<SellController>();
```

#### 4. State Management Widgets
```dart
// Obx - Reactive wrapper
Obx(() => Text('${controller.value}'))

// GetBuilder - Manual rebuild
GetBuilder<SellController>(
  builder: (controller) => Text('${controller.value}')
)
```

### Comparison: Provider vs GetX

| Feature | Provider (MVVM) | GetX |
|---------|----------------|------|
| **Folder** | `viewmodels/` | `controllers/` |
| **Base Class** | `ChangeNotifier` | `GetxController` |
| **State Update** | `notifyListeners()` | `.value = newValue` |
| **UI Reactive** | `context.watch<T>()` | `Obx(() => ...)` |
| **Dependency Injection** | `MultiProvider` | `Get.put()` |
| **Boilerplate** | More | Less |
| **Performance** | Good | Better |

### When to Use Each?

**Use Provider (MVVM):**
- Counter example and legacy code
- When you prefer explicit context
- Team is familiar with Provider

**Use GetX:**
- ✅ New features (like SellView)
- ✅ Forms with multiple reactive fields
- ✅ Real-time data updates
- ✅ Need built-in navigation/dialogs
- ✅ Want less boilerplate

### Folder Structure Summary

```
lib/
├── controllers/        ← GetX Controllers (NEW FEATURES)
│   └── sell_controller.dart
├── viewmodels/        ← Provider ViewModels (LEGACY)
│   └── counter_viewmodel.dart
├── models/            ← Data models (SHARED)
│   ├── counter_model.dart
│   └── crop_listing_model.dart
├── services/          ← Backend services (SHARED)
│   └── mongodb_service.dart
└── views/             ← UI components (SHARED)
    ├── home_view.dart (uses Provider)
    └── sell_view.dart (uses GetX)
```

---

## Best Practices

1. **Controllers** go in `lib/controllers/` (GetX)
2. **ViewModels** go in `lib/viewmodels/` (Provider)
3. **Never mix both patterns** in the same view
4. Use GetX for new features going forward
5. Keep business logic out of views
6. Use models for data structure
