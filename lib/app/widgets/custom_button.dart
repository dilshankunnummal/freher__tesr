import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:muhammed_dilshan_k/app/utils/app_color.dart';

enum ButtonStyleType { blue, gold }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double width;
  final double height;
  final ButtonStyleType styleType;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = 350,
    this.height = 50,
    this.styleType = ButtonStyleType.blue,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    // Pick colors based on styleType or override with custom colors
    final bg = backgroundColor ??
        (styleType == ButtonStyleType.blue
            ? AppColors.primaryBlue
            : AppColors.gold);
    final txtColor = textColor ??
        (styleType == ButtonStyleType.blue
            ? AppColors.white
            : AppColors.white);

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: txtColor,
          ),
        ),
      ),
    );
  }
}
