import 'package:flutter/material.dart';

class AppSizes {
  static late MediaQueryData mediaQuery;
  static late double screenWidth;
  static late double screenHeight;

  static void init(BuildContext context) {
    mediaQuery = MediaQuery.of(context);

    screenWidth = mediaQuery.size.width;
    screenHeight = mediaQuery.size.height;
  }
}
