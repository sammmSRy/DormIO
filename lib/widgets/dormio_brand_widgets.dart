import 'package:flutter/material.dart';
import '../core/theme/dormio_theme.dart';

class DormioLogoMark extends StatelessWidget {
  final double size;
  final bool showBadgeDot;

  const DormioLogoMark({
    super.key,
    this.size = 76,
    this.showBadgeDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: DormioColors.secondaryBackground,
            borderRadius: BorderRadius.circular(size * 0.24),
            border: Border.all(color: DormioColors.beige, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: DormioColors.text.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.all(size * 0.14),
          child: CustomPaint(
            painter: _DormioHousePainter(),
          ),
        ),
        if (showBadgeDot)
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: DormioColors.primaryAccent,
                shape: BoxShape.circle,
                border: Border.all(color: DormioColors.white, width: 2),
              ),
              child: Icon(
                Icons.eco_outlined,
                color: DormioColors.white,
                size: size * 0.15,
              ),
            ),
          ),
      ],
    );
  }
}

class _DormioHousePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final circlePaint = Paint()
      ..color = DormioColors.beige.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.44), w * 0.42, circlePaint);

    final roofPaint = Paint()
      ..color = DormioColors.primaryAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final roofPath = Path()
      ..moveTo(w * 0.14, h * 0.45)
      ..lineTo(w * 0.5, h * 0.20)
      ..lineTo(w * 0.86, h * 0.45);
    canvas.drawPath(roofPath, roofPaint);

    final doorPaint = Paint()
      ..color = DormioColors.text
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.39, h * 0.44, w * 0.22, h * 0.33),
        Radius.circular(w * 0.11),
      ),
      doorPaint,
    );

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.53),
      w * 0.065,
      Paint()..color = DormioColors.secondaryBackground,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'DORMIO',
        style: TextStyle(
          color: DormioColors.darkOlive,
          fontSize: w * 0.115,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset((w - textPainter.width) / 2, h * 0.80),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DormioTopAppHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;

  const DormioTopAppHeader({
    super.key,
    required this.title,
    this.onBack,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: DormioColors.primaryBackground,
        border: Border(
          bottom: BorderSide(color: DormioColors.beige.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, color: DormioColors.text),
              visualDensity: VisualDensity.compact,
            ),
          const DormioLogoMark(size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 17),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onProfileTap != null)
            InkWell(
              onTap: onProfileTap,
              borderRadius: BorderRadius.circular(20),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: DormioColors.primaryAccent,
                child: const Icon(Icons.person_outline, color: DormioColors.white, size: 18),
              ),
            ),
        ],
      ),
    );
  }
}