import 'package:flutter/material.dart';

class DormioLogo extends StatelessWidget {
  const DormioLogo({
    super.key,
    this.size = 64,
    this.borderRadius = 14,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/icon/app_icon.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, _, __) => Icon(
          Icons.home_work_rounded,
          size: size * 0.75,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}