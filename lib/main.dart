import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:app_usage/app_usage.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

enum AppCategory { productive, algorithmic, neutral }

enum MochiState { sleeping, peeking, nibbling, chomping }

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HamsterOverlayWidget(),
  ));
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JagaMataApp());
}

class EditorialPalette {
  static const Color paper = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF0A0A0A);
  static const Color mutedInk = Color(0xFF555555);
  static const Color hairline = Color(0xFF141414);
  static const Color lime = Color(0xFFD9FF43);
  static const Color pixelCyan = Color(0xFF23C4D8);
  static const Color alertOrange = Color(0xFFFF6B1A);
  static const Color safeGreen = Color(0xFF16A34A);
}

class EditorialTypography {
  static const String monoFont = 'monospace';

  static TextStyle get microMono => const TextStyle(
        fontFamily: monoFont,
        fontSize: 10,
        height: 1.25,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w600,
        color: EditorialPalette.ink,
      );

  static TextStyle get displayHero => const TextStyle(
        fontSize: 34,
        height: 1.04,
        letterSpacing: -1.2,
        fontWeight: FontWeight.w800,
        color: EditorialPalette.ink,
      );

  static TextStyle get sectionTitle => const TextStyle(
        fontSize: 18,
        height: 1.15,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w800,
        color: EditorialPalette.ink,
      );

  static TextStyle get bodyCopy => const TextStyle(
        fontSize: 13.5,
        height: 1.4,
        letterSpacing: -0.1,
        fontWeight: FontWeight.w500,
        color: EditorialPalette.ink,
      );
}

class PixelGridBackdrop extends StatelessWidget {
  final Widget child;
  final double opacity;

  const PixelGridBackdrop({super.key, required this.child, this.opacity = 0.22});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PixelGridPainter(opacity: opacity),
      child: child,
    );
  }
}

class _PixelGridPainter extends CustomPainter {
  final double opacity;
  _PixelGridPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    const double step = 12.0;
    final paint = Paint()..style = PaintingStyle.fill;

    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        final wave = math.sin(x * 0.014) * math.cos(y * 0.011);
        if (wave > 0.15) {
          final radius = ((wave - 0.15) * 3.2).clamp(0.9, 2.5);
          paint.color = (x + y).toInt() % 24 == 0
              ? EditorialPalette.lime.withOpacity((opacity * 1.4).clamp(0, 1))
              : EditorialPalette.pixelCyan.withOpacity(opacity);
          canvas.drawCircle(Offset(x, y), radius, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelGridPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

class BrutalistBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;

  const BrutalistBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.backgroundColor = EditorialPalette.paper,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: EditorialPalette.hairline, width: 1.2),
      ),
      child: child,
    );
  }
}

class MochiShimejiSprite extends StatelessWidget {
  final MochiState state;
  final double animValue;
  final double size;

  const MochiShimejiSprite({
    super.key,
    required this.state,
    required this.animValue,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MochiPainter(state: state, animValue: animValue),
      ),
    );
  }
}

class _MochiPainter extends CustomPainter {
  final MochiState state;
  final double animValue;
  _MochiPainter({required this.state, required this.animValue});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = EditorialPalette.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final furCream = Paint()..color = const Color(0xFFFFF8EB);
    final furGolden = Paint()..color = const Color(0xFFF5B041);
    final earInner = Paint()..color = const Color(0xFFFF9AA2);
    final cheekLime = Paint()..color = EditorialPalette.lime;
    final whiteFill = Paint()..color = Colors.white;
    final inkFill = Paint()..color = EditorialPalette.ink;

    final bobY = state == MochiState.sleeping
        ? animValue * 1.5
        : (state == MochiState.nibbling ? -animValue * 3.0 : animValue * 2.0);

    canvas.save();
    canvas.translate(0, bobY);

    for (final earX in [w * 0.28, w * 0.72]) {
      final ear = Offset(earX, h * 0.25);
      canvas.drawCircle(ear, w * 0.13, furGolden);
      canvas.drawCircle(ear, w * 0.13, outline);
      canvas.drawCircle(ear, w * 0.065, earInner);
    }

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.22, w * 0.72, h * 0.66),
      Radius.circular(w * 0.34),
    );
    canvas.drawRRect(bodyRect, furCream);

    final patchPath = Path()
      ..moveTo(w * 0.24, h * 0.32)
      ..quadraticBezierTo(w * 0.50, h * 0.18, w * 0.76, h * 0.32)
      ..quadraticBezierTo(w * 0.50, h * 0.40, w * 0.24, h * 0.32);
    canvas.drawPath(patchPath, furGolden);
    canvas.drawRRect(bodyRect, outline);

    final cheekExpand =
        (state == MochiState.nibbling || state == MochiState.chomping)
            ? animValue * 2.0
            : 0.0;
    canvas.drawCircle(
        Offset(w * 0.27, h * 0.56), w * 0.08 + cheekExpand, cheekLime);
    canvas.drawCircle(
        Offset(w * 0.73, h * 0.56), w * 0.08 + cheekExpand, cheekLime);

    if (state == MochiState.sleeping) {
      for (final startX in [w * 0.30, w * 0.58]) {
        final arc = Path()
          ..moveTo(startX, h * 0.46)
          ..quadraticBezierTo(
              startX + w * 0.06, h * 0.51, startX + w * 0.12, h * 0.46);
        canvas.drawPath(arc, outline);
      }
    } else {
      canvas.drawCircle(Offset(w * 0.36, h * 0.455), w * 0.052, inkFill);
      canvas.drawCircle(Offset(w * 0.64, h * 0.455), w * 0.052, inkFill);
      canvas.drawCircle(Offset(w * 0.345, h * 0.44), w * 0.018, whiteFill);
      canvas.drawCircle(Offset(w * 0.625, h * 0.44), w * 0.018, whiteFill);
      if (state == MochiState.nibbling || state == MochiState.chomping) {
        canvas.drawLine(
            Offset(w * 0.29, h * 0.37), Offset(w * 0.42, h * 0.40), outline);
        canvas.drawLine(
            Offset(w * 0.71, h * 0.37), Offset(w * 0.58, h * 0.40), outline);
      }
    }

    canvas.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.03, earInner);

    if (state == MochiState.nibbling || state == MochiState.chomping) {
      final mouthOpen = 4.0 + (animValue * 6.0);
      final mouthRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.63),
            width: w * 0.20,
            height: mouthOpen),
        const Radius.circular(4),
      );
      canvas.drawRRect(mouthRect, earInner);
      canvas.drawRRect(mouthRect, outline);
    } else {
      final mouthPath = Path()
        ..moveTo(w * 0.43, h * 0.58)
        ..quadraticBezierTo(w * 0.465, h * 0.62, w * 0.50, h * 0.58)
        ..quadraticBezierTo(w * 0.535, h * 0.62, w * 0.57, h * 0.58);
      canvas.drawPath(mouthPath, outline);
    }

    final pawShift = state == MochiState.nibbling ? animValue * 3.0 : 0.0;
    for (final entry in [
      (w * 0.26, h * 0.74 - pawShift),
      (w * 0.59, h * 0.74 + pawShift),
    ]) {
      final paw = RRect.fromRectAndRadius(
        Rect.fromLTWH(entry.$1, entry.$2, w * 0.15, h * 0.14),
        const Radius.circular(8),
      );
      canvas.drawRRect(paw, furCream);
      canvas.drawRRect(paw, outline);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MochiPainter oldDelegate) =>
      oldDelegate.state != state || oldDelegate.animValue != animValue;
}

class HamsterOverlayWidget extends StatefulWidget {
  const HamsterOverlayWidget({super.key});

  @override
  State<HamsterOverlayWidget> createState() => _HamsterOverlayWidgetState();
}

class _HamsterOverlayWidgetState extends State<HamsterOverlayWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _nibbleCtrl;
  StreamSubscription? _sub;

  int _seconds = 0;
  int _warnSec = 10;
  int _chompSec = 20;
  String _category = 'neutral';
  String _appLabel = 'STANDBY';
  bool _slouching = false;
  bool _dismissedChomp = false;

  @override
  void initState() {
    super.initState();
    _nibbleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..repeat(reverse: true);

    _sub = FlutterOverlayWindow.overlayListener.listen((event) {
      if (event is Map) {
        setState(() {
          final nextSec = (event['seconds'] as int?) ?? 0;
          if (nextSec < _seconds) _dismissedChomp = false;
          _seconds = nextSec;
          _warnSec = (event['warnSec'] as int?) ?? 10;
          _chompSec = (event['chompSec'] as int?) ?? 20;
          _category = (event['category'] as String?) ?? 'neutral';
          _appLabel = (event['appLabel'] as String?) ?? 'APP';
          _slouching = (event['slouching'] as bool?) ?? false;
        });
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _nibbleCtrl.dispose();
    super.dispose();
  }

  MochiState get _mochiState {
    if (_category == 'productive') return MochiState.sleeping;
    if (_category == 'algorithmic' &&
        _seconds >= _chompSec &&
        !_dismissedChomp) {
      return MochiState.chomping;
    }
    if ((_category == 'algorithmic' && _seconds >= _warnSec) || _slouching) {
      return MochiState.nibbling;
    }
    return MochiState.peeking;
  }

  @override
  Widget build(BuildContext context) {
    final state = _mochiState;

    if (state == MochiState.chomping) {
      return Material(
        color: EditorialPalette.ink.withOpacity(0.94),
        child: SafeArea(
          child: Padding(
            
