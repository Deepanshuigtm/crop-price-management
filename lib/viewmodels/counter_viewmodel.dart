import 'package:flutter/foundation.dart';
import '../models/counter_model.dart';

/// ViewModel for the Counter functionality
/// Handles business logic and state management
class CounterViewModel extends ChangeNotifier {
  CounterModel _counterModel = CounterModel(count: 0);

  /// Current counter value
  int get count => _counterModel.count;

  /// Increment the counter
  void incrementCounter() {
    _counterModel = _counterModel.copyWith(count: _counterModel.count + 1);
    notifyListeners();
  }

  /// Decrement the counter
  void decrementCounter() {
    if (_counterModel.count > 0) {
      _counterModel = _counterModel.copyWith(count: _counterModel.count - 1);
      notifyListeners();
    }
  }

  /// Reset the counter to zero
  void resetCounter() {
    _counterModel = CounterModel(count: 0);
    notifyListeners();
  }
}
