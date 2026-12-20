import 'dart:ui' as ui;

import 'package:floating_snackbar/floating_snackbar.dart';
import 'package:flutter/widgets.dart';
import 'package:line_icons/line_icons.dart';

void showLiquidSuccess(
  BuildContext context, {
  required String title,
  required String message,
  Duration duration = const Duration(milliseconds: 2600),
}) {
  final mq = MediaQuery.of(context);
  const maxWidth = 520.0, radius = 20.0, padH = 16.0, padV = 12.0, leadSize = 44.0;

  final avail = mq.size.width - mq.padding.horizontal;
  final side = ((avail - maxWidth) / 2).clamp(12.0, double.infinity); 
  final cardW = avail - side * 2;
  const cardH = leadSize + padV * 2;

  FloatingSnackBar.theme = FloatingSnackBarTheme(
    textColor: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(fontSize: 12.5, height: 1.3),
    titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.4),
    borderRadius: radius,
    margin: EdgeInsets.fromLTRB(side, 12, side, 0),
    padding: const EdgeInsets.symmetric(horizontal: padH, vertical: padV),
    elevation: 0, 
    successColor: const Color(0x00000000), 
    animation: FloatingSnackBarAnimation.slide,
  );

  FloatingSnackBar.success(
    context,
    message,
    title: title,
    position: FloatingSnackBarPosition.top,
    duration: duration,
    dismissOnTap: true,
    leading: SizedBox(
      width: leadSize,
      height: leadSize,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          left: -padH,
          top: -padV,
          width: cardW,
          height: cardH,
          child: const _GlassSurface(radius: radius),
        ),
        const Center(child: _StatusDot()),
      ]),
    ),
  );
}

class _GlassSurface extends StatelessWidget {
  final double radius;
  const _GlassSurface({required this.radius});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: r,
              border: Border.all(color: const Color(0x38FFFFFF), width: 1),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xB31B2430), Color(0xA6121820)],
              ),
            ),
            child: Stack(fit: StackFit.expand, children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.9, -1.2),
                    radius: 1.1,
                    colors: [const Color(0x2EFFFFFF), const Color(0x00FFFFFF)],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(1.0, 1.4),
                    radius: 1.2,
                    colors: [const Color(0x2E3DDC97), const Color(0x003DDC97)],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0x333DDC97),
          border: Border.fromBorderSide(BorderSide(color: Color(0x803DDC97), width: 1.2)),
        ),
        child: SizedBox(width: 34, height: 34, child: Center(child: Icon(LineIcons.check, size: 18, color: Color(0xFF7CF0BE)))),
      );
}
