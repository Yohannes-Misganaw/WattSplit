import 'package:flutter/material.dart';

import '../theme.dart';

class WattSplitLogo extends StatelessWidget {
  const WattSplitLogo({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  static const List<Offset> _bolt = <Offset>[
    Offset(0.545, 0.05),
    Offset(0.235, 0.55),
    Offset(0.455, 0.55),
    Offset(0.415, 0.95),
    Offset(0.775, 0.42),
    Offset(0.545, 0.42),
  ];
  static const double _midX = 0.505;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final Rect full = Offset.zero & size;

    final RRect bg =
        RRect.fromRectAndRadius(full, Radius.circular(s * 0.26));
    final Paint bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFF10B981), Color(0xFF047857)],
      ).createShader(full);
    canvas.drawRRect(bg, bgPaint);

    const double frac = 0.60;
    final double box = s * frac;
    final double left = (s - box) / 2;
    final double top = left * 0.92;
    final Path bolt = Path();
    for (int i = 0; i < _bolt.length; i++) {
      final double dx = left + _bolt[i].dx * box;
      final double dy = top + _bolt[i].dy * box;
      i == 0 ? bolt.moveTo(dx, dy) : bolt.lineTo(dx, dy);
    }
    bolt.close();

    canvas.saveLayer(full, Paint());
    canvas.clipPath(bolt);
    canvas.drawRect(full, Paint()..color = Colors.white);
    final double midX = left + _midX * box;
    canvas.drawRect(
      Rect.fromLTRB(midX, 0, s, s),
      Paint()..color = const Color.fromRGBO(3, 94, 68, 0.22),
    );
    final double gw = s * 0.018;
    canvas.drawRect(
      Rect.fromLTRB(midX - gw, 0, midX + gw, s),
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WattSplitWordmark extends StatelessWidget {
  const WattSplitWordmark({super.key, this.fontSize = 20});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: const <TextSpan>[
          TextSpan(
            text: 'Watt',
            style: TextStyle(color: AppColors.slate900),
          ),
          TextSpan(
            text: 'Split',
            style: TextStyle(color: AppColors.emerald700),
          ),
        ],
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class WattSplitLockup extends StatelessWidget {
  const WattSplitLockup({super.key, this.logoSize = 26, this.fontSize = 19});

  final double logoSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        WattSplitLogo(size: logoSize),
        const SizedBox(width: 9),
        WattSplitWordmark(fontSize: fontSize),
      ],
    );
  }
}
