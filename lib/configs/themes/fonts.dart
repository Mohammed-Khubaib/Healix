import 'package:flutter/material.dart';

TextTheme getAppTextTheme(double screenWidth, double screenHeight) {
  print("🚀 Screen Width = $screenWidth");
  // print("🚀 Screen Height = $screenHeight");
  double scaleFactor = screenWidth / 400; // Adjust 375 as the base width
  (screenWidth >= 990)
      ? scaleFactor = screenWidth / screenWidth - 100
      : (screenWidth >= 580 && screenWidth < 990)
      ? screenWidth / screenWidth - 100
      : (screenWidth >= 410 && screenWidth < 580)
      ? scaleFactor = screenWidth / 375
      : (screenWidth >= 370 && screenWidth < 410)
      ? scaleFactor = screenWidth / 380
      : (screenWidth >= 360 && screenWidth < 370)
      ? scaleFactor = screenWidth / 390
      : scaleFactor = screenWidth / 400;
  return TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 28 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    displayMedium: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 24 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    displaySmall: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 20 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 16 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 14 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 11 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 10 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    bodySmall: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 9 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    labelLarge: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 8 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    labelSmall: TextStyle(
      fontFamily: 'MPLUSRounded1c',
      fontSize: 7 * scaleFactor,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
  );
}
