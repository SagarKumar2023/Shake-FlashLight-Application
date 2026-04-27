import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TextWidget extends StatelessWidget {
  final String? text;
  final Color? textColor;
  final Color? textTwoColor;
  final FontWeight? fontWeight;
  final double? fontSize;
  final double? letterSpacing;
  final TextAlign textAlign;
  final TextOverflow? overflow;
  final bool? softSwap;
  final int? maxLine;
  final TextDecoration? textDecoration;
  final Color? decorationColor;
  final bool softWrap;
  final int maxLines;
  final double? height;

  const TextWidget({
    super.key,
    this.text,
    this.textColor,
    this.fontWeight,
    this.fontSize,
    this.textTwoColor,
    this.textAlign = TextAlign.start,
    this.overflow,
    this.softSwap,
    this.maxLine,
    this.textDecoration,
    this.decorationColor,
    this.softWrap = true,
    this.maxLines = 10,
    this.letterSpacing, this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      "$text",
      maxLines: maxLine,
      softWrap: softWrap,
      overflow: overflow,
      textAlign: textAlign,
      style: GoogleFonts.inter(
        textStyle: TextStyle(
          height: height,
          letterSpacing: letterSpacing,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: textColor,
          decoration: textDecoration,
          decorationColor: decorationColor ?? Colors.black.withOpacity(0.8),
        ),
      ),
    );
  }
}