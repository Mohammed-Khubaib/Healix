import 'package:flutter/material.dart';
import 'colors.dart';
import 'fonts.dart';

class AppTheme {
  static ThemeData lightThemeMode(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return ThemeData.light(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: Clrs.appBackground,
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.transparent,
        margin: const EdgeInsets.all(0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Clrs.white),
      appBarTheme: const AppBarTheme(
        backgroundColor: Clrs.appBackground,
        centerTitle: true,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'MPLUSRounded1c',
          fontSize: 28,
          fontWeight: FontWeight.w400,
          height: 1.4,
          color: Clrs.black,
        ),
      ),
      primaryColor: Clrs.green,
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Clrs.bottomNavigation,
        selectedItemColor: Clrs.green,
        unselectedItemColor: Clrs.defaultAppIconGrey,
      ),
      cardColor: Clrs.white,
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: Clrs.green,
        circularTrackColor: Clrs.lightGreen,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: Clrs.green,
        selectionColor: Clrs.lightYellow,
        selectionHandleColor: Clrs.yellow,
      ),
      textTheme: getAppTextTheme(
        screenWidth,
        screenHeight,
      ).apply(bodyColor: Clrs.black, displayColor: Clrs.black),

      // Main input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        isDense: false,
        filled: true,
        fillColor: Clrs.white,
        isCollapsed: false,
        alignLabelWithHint: false,
        labelStyle: const TextStyle(color: Clrs.black),
        floatingLabelAlignment: FloatingLabelAlignment.start,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        floatingLabelStyle: const TextStyle(
          color: Clrs.black,
          backgroundColor: Colors.transparent,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
        hintStyle: const TextStyle(color: Clrs.grey, fontSize: 16),
        hoverColor: Clrs.lightGreen,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Clrs.black, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Clrs.black, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Clrs.green, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Clrs.grey, width: 1.5),
        ),
      ),

      // Dropdown menu theme
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: const TextStyle(
          color: Clrs.grey,
          fontSize: 16,
          fontWeight: FontWeight.normal,
        ),

        inputDecorationTheme: InputDecorationTheme(
          isDense: true,
          filled: true,
          fillColor: Clrs.white,
          isCollapsed: true,
          alignLabelWithHint: true,
          labelStyle: const TextStyle(color: Clrs.green),
          floatingLabelAlignment: FloatingLabelAlignment.start,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          floatingLabelStyle: const TextStyle(
            color: Clrs.black,
            backgroundColor: Colors.transparent,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Clrs.black, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Clrs.green, width: 1.5),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Clrs.red, width: 1.5),
          ),
        ),
        menuStyle: MenuStyle(
          alignment: Alignment.bottomLeft,
          backgroundColor: const WidgetStatePropertyAll(Clrs.white),
          shadowColor: const WidgetStatePropertyAll(Clrs.green),
          elevation: const WidgetStatePropertyAll(5),
          maximumSize: WidgetStatePropertyAll(
            Size(MediaQuery.of(context).size.width - 70, screenHeight / 3),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Clrs.green, width: 1.5),
            ),
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Clrs.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey[300]!),
        ),
      ),
    );
  }
}
