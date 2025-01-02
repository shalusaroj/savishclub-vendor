import 'package:flutter/material.dart';

class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final AppNavigator _instance = AppNavigator._internal();

  factory AppNavigator() => _instance;

  AppNavigator._internal();

  final List<Widget> _screenStack = []; // Stack to manage screens

  void push(Widget screen) {
    _screenStack.add(screen); // Add a new screen to the stack
  }

  void pop() {
    if (_screenStack.isNotEmpty) {
      _screenStack.removeLast(); // Remove the current screen
    }
  }

  Widget get currentScreen => _screenStack.isNotEmpty ? _screenStack.last : Container(); // Get the current screen

}
