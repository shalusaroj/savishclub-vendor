import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  // Add state variables and methods here.
  String _sampleState = "Initial Value";

  String get sampleState => _sampleState;

  void updateState(String newValue) {
    _sampleState = newValue;
    notifyListeners();
  }
}
