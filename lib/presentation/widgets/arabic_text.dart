import 'package:flutter/material.dart';

import '../../app/theme/app_text_styles.dart';

class ArabicText extends StatelessWidget {
  const ArabicText(
    this.text, {
    super.key,
    this.textAlign = TextAlign.right,
    this.scale = 1,
    this.display = false,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextAlign textAlign;
  final double scale;
  final bool display;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: display
          ? AppTextStyles.arabicDisplay(context, scale: scale)
          : AppTextStyles.arabicBody(context, scale: scale),
    );
  }
}
