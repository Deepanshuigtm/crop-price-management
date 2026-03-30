# MongoDB Integration with GetX State Management

## Overview
This implementation has been successfully completed with the following features:

### ✅ Completed Tasks
1. **Converted SellView from StatefulWidget to StatelessWidget** using GetX for state management
2. **Integrated MongoDB** for storing crop listings
3. **Added GPS location tracking** to automatically capture farm location
4. **Configured permissions** for Android and iOS location access

## New Files Created

### 1. MongoDB Service (`lib/services/mongodb_service.dart`)
- Handles MongoDB connection and operations
- Connection string: `mongodb+srv://2208deepanshu_db_user:57qD-7LhZ3%409PH3@cluster0.nkxifxl.mongodb.net/crop_management_db`
- Database: `crop_management_db`
- Collection: `market_place`
- **Methods:**
  - `connect()` - Initialize MongoDB connection
  - `insertCropListing()` - Save new crop listing
  - `fetchCropListings()` - Retrieve all crop listings (sorted by newest first)

### 2. Crop Listing Model (`lib/models/crop_listing_model.dart`)
- `CropListing` class with all form fields
- `LocationData` class for GPS coordinates and address
- JSON serialization/deserialization support

### 3. GetX Controller (`lib/controllers/sell_controller.dart`)
- Manages form state reactively
- Handles GPS location fetching with permission requests
- Validates form inputs
- Saves crop listings to MongoDB
- Shows success/error feedback using GetX snackbars

### 4. Home Controller (`lib/controllers/home_controller.dart`)
- Fetches crop listings from MongoDB
- Ma🏠 Home Page (Marketplace View)
- **Real-time Data**: Fetches actual listings from MongoDB
- **Loading State**: Shows spinner while fetching data
- **Error Handling**: Displays error message with retry button
- **Empty State**: Friendly message when no listings exist
- **Grid Layout**: Beautiful card-based display of crops
- **Pull to Refresh**: Manual refresh via refresh icon
- **Auto-refresh**: Fetches data on controller initialization

### nages loading and error states
- Provides refresh functionality
- Displays real-time marketplace data

## Key Features

### 📍 GPS Location
- Automatically fetches GPS location on controller initialization
- Requires location permissions (configured for Android & iOS)
- Shows loading state while fetching location
- Allows manual refresh via "REFRESH" button
- Stores latitude, longitude, address, and location name

### 💾 Data Storage
When "List for Sale" is clicked, the following data is saved to MongoDB:
- Crop Type (Wheat, Corn, Soybeans, Rice, Barley)
- Variety (e.g., "Hard Red Winter")
- Quantity (in Metric Tons)
- Quality Grade (Premium, Standard, Feed)
- Price (per ton)
- Location (GPS coordinates, address, name)
- Created timestamp

### 🎯 State Management
- All form fields are reactive using GetX observables (`.obs`)
- UI updates automatically when state changes
- No need for `setState()` calls
- Dropdown selections are reactive
- Quality grade buttons are reactive
- Submit button shows loading state during save

### ✅ Form Validation
- Validates all required fields before submission
- Ensures quantity and price are valid numbers
- Confirms location is available
- Shows user-friendly error messages

## Dependencies Added

```yaml
get: ^4.6.6                    # State management
mongo_dart: ^0.10.3            # MongoDB driver
geolocator: ^13.0.2           # GPS location
permission_handler: ^11.3.1    # Location permissions
```

## Permissions Configured

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
```

### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to your location to determine where your crops are stored.</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>This app needs access to your location to determine where your crops are stored.</string>
```

## How It Works

1. **App Launch**: MongoDB connection is initialized in the controller
2. **Location Fetch**: GPS location is automatically requested with proper permissions
3. **Form Interaction**: All fields are reactive using GetX observables
4. **Validation**: When user clicks "List for Sale", form is validated
5. **Save**: Valid data is converted to JSON and saved to MongoDB `market_place` collection
6. **Feedback**: Success/error message shown via GetX snackbar
7. **Reset**: Form is cleared after successful submission

## Usage Example

```dart
// The controller is automatically initialized when SellView is displayed
final controller = Get.put(SellController());

// All form fields are reactive
controller.selectedCropType.value = 'Wheat';
controller.quantityController.text = '100';

// Submit the listing
await controller.submitListing();
```

## UI Features

### Reactive Elements
- **Crop Type Dropdown**: Updates reactively with `Obx()`
- **Quality Grade Buttons**: Visual feedback on selection
- **Location Display**: Shows GPS coordinates or loading/error state
- **Submit Button**: Shows loading spinner during save

### User Feedback
- ✅ Success: "Your crop has been listed successfully!"
- ❌ Error: Specific error messages for validation or database issues
- ⚠️ Warning: Location permission/service reminders

## MongoDB Document Structure

```json
{
  "cropType": "Wheat",
  "variety": "Hard Red Winter",
  "quantity": 100.0,
  "✅ **View Listings**: Display saved listings from MongoDB (COMPLETED - Home page)
2. **Image Upload**: Add functionality to capture/select crop images
3. **Geocoding**: Convert GPS coordinates to actual addresses using a geocoding service
4. **Edit Listings**: Allow users to update their existing listings
5. **Delete Listings**: Allow users to remove their listings
6. **Search & Filter**: Add search and filtering options on home page
7. **Authentication**: Add user authentication to track who listed what
8. **Detail View**: Show full listing details when tapping a card
    "longitude": -119.4179,
    "address": "Central Valley, CA",
    "name": "Current Farm Location"
  },
  "createdAt": "2026-03-28T10:30:00.000Z"
}
```

## Next Steps (Optional Enhancements)

1. **Image Upload**: Add functionality to capture/select crop images
2. **Geocoding**: Convert GPS coordinates to actual addresses using a geocoding service
3. **Edit Listings**: Allow users to update their existing listings
4. **View Listings**: Display saved listings from MongoDB
5. **Authentication**: Add user authentication to track who listed what

## Testing

To test the implementation:
1. Run the app on a physical device (GPS required)
2. Navigate to the Sell view
3. Grant location permissions when prompted
4. Fill in all form fields
5. Click "List for Sale"
6. Verify the success message appears
7. Check MongoDB database for the new document in `market_place` collection

---

**Note**: Make sure your MongoDB cluster is accessible and the connection string credentials are correct.
