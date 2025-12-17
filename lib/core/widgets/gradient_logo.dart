import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GradientLogo extends StatelessWidget {
  final double fontSize;
  final FontWeight fontWeight;

  const GradientLogo({
    super.key,
    this.fontSize = 36,
    this.fontWeight = FontWeight.w800,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => AppTheme.brandGradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(
        'ReadLess',
        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontSize: fontSize,
              fontWeight: fontWeight,
              color: Colors.white,
              letterSpacing: -0.8,
            ),
      ),
    );
  }
}


