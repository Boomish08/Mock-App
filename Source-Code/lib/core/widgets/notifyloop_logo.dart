import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

class NotifyloopLogo extends StatelessWidget {
  const NotifyloopLogo({super.key, this.markSize = 48, this.fontSize = 22});

  final double markSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final wordmarkStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
      color: AppTheme.navy,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
    );

    return Semantics(
      label: 'Notifyloop',
      image: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: markSize,
            height: markSize,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.navy, AppTheme.purple],
              ),
              borderRadius: BorderRadius.circular(markSize * 0.28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x260B1B3F),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: CustomPaint(painter: _NotifyloopMarkPainter()),
          ),
          const SizedBox(width: 12),
          Text.rich(
            TextSpan(
              style: wordmarkStyle,
              children: const [
                TextSpan(text: 'Notify'),
                TextSpan(
                  text: 'loop',
                  style: TextStyle(color: AppTheme.purple),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifyloopMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final loop = Path()
      ..moveTo(size.width * 0.2, size.height * 0.5)
      ..cubicTo(
        size.width * 0.2,
        size.height * 0.2,
        size.width * 0.45,
        size.height * 0.2,
        size.width * 0.5,
        size.height * 0.5,
      )
      ..cubicTo(
        size.width * 0.55,
        size.height * 0.8,
        size.width * 0.8,
        size.height * 0.8,
        size.width * 0.8,
        size.height * 0.5,
      )
      ..cubicTo(
        size.width * 0.8,
        size.height * 0.2,
        size.width * 0.55,
        size.height * 0.2,
        size.width * 0.5,
        size.height * 0.5,
      )
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.8,
        size.width * 0.2,
        size.height * 0.8,
        size.width * 0.2,
        size.height * 0.5,
      );

    canvas.drawPath(
      loop,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.075
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final badgeCenter = Offset(size.width * 0.76, size.height * 0.25);
    canvas.drawCircle(
      badgeCenter,
      size.width * 0.105,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      badgeCenter,
      size.width * 0.075,
      Paint()..color = AppTheme.pink,
    );
  }

  @override
  bool shouldRepaint(covariant _NotifyloopMarkPainter oldDelegate) => false;
}
