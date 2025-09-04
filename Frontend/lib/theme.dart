import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- App Color Palette ---
const Color kBackgroundColor = Color(0xFF1A1A2E); // Dark Blue Gradient Start
const Color kGradientEndColor = Color(0xFF16213E); // Dark Blue Gradient End
const Color kPrimaryColor = Color(0xFF6A11CB);    // Purple Gradient Start
const Color kAccentColor = Color(0xFF2575FC);     // Blue Gradient End
const Color kCardColor = Color(0xFFFFFFFF);         // White for cards
const Color kTextColorPrimary = Color(0xFFFFFFFF);    // White for main text
const Color kTextColorSecondary = Color(0xFFB0B0B0);  // Light grey for subtitles
const Color kSuccessColor = Color(0xFFE8F5E9);      // Muted green for success box
const Color kSuccessTextColor = Color(0xFF2E7D32);  // Dark green for success text

// --- App Text Styles ---
class AppTextStyles {
  static TextStyle get headline1 => GoogleFonts.poppins(
    color: kTextColorPrimary,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static TextStyle get subtitle1 => GoogleFonts.poppins(
    color: kTextColorSecondary,
    fontSize: 16,
    fontWeight: FontWeight.normal,
  );
  
  static TextStyle get bodyText => GoogleFonts.poppins(
    color: Colors.black87,
    fontSize: 16,
  );

  static TextStyle get buttonText => GoogleFonts.poppins(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );
}