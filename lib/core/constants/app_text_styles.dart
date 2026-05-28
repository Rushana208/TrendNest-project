import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  static TextStyle poppinsSemiBold18 = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle poppinsSemiBold18Secondary = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.secondary,
  );

  static TextStyle interSemiBold11 = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  static TextStyle inter11 = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w400,
  );
}
