import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:you/themes/darkmode.dart';
import 'package:you/themes/lightmode.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeData _themeData = lightMode;

  ThemeData get themeData => _themeData;

  bool get isDarkMode => _themeData == darKMode;

  set themeData(ThemeData themeData){
    _themeData = themeData;
    notifyListeners();
  }

  void toggleTheme() {
    if (_themeData == lightMode) {
      themeData = darKMode;
    } else {
      themeData = lightMode;
    }
  }

}