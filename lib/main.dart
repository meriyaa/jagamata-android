import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:app_usage/app_usage.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class LimeHighlightText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const LimeHighlightText({
    super.key,
    required this.text,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: EditorialPalette.lime,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      child: Text(text, style: style),
    );
  }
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
  bool _tooClose = false;
  bool _dismissedChomp = false;
  bool _triggeredReturnHome = false;

  @override
  void initState() {
    super.initState();
    _nibbleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..repeat(reverse: true);

    _sub = FlutterOverlayWindow.overlayListener.listen((event) {
      if (event is Map) {
        final nextSec = (event['seconds'] as int?) ?? 0;
        final nextCategory = (event['category'] as String?) ?? 'neutral';
        final nextChomp = (event['chompSec'] as int?) ?? 20;

        final shouldEatApp = nextCategory == 'algorithmic' &&
            nextSec >= nextChomp &&
            !_dismissedChomp &&
            !_triggeredReturnHome;

        if (shouldEatApp) {
          _triggeredReturnHome = true;
          SystemNavigator.pop();
        }

        setState(() {
          if (nextSec < _seconds || nextCategory != 'algorithmic') {
            _dismissedChomp = false;
            _triggeredReturnHome = false;
          }
          _seconds = nextSec;
          _warnSec = (event['warnSec'] as int?) ?? 10;
          _chompSec = nextChomp;
          _category = nextCategory;
          _appLabel = (event['appLabel'] as String?) ?? 'APP';
          _slouching = (event['slouching'] as bool?) ?? false;
          _tooClose = (event['tooClose'] as bool?) ?? false;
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
    if ((_category == 'algorithmic' && _seconds >= _warnSec) ||
        _slouching ||
        _tooClose) {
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
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: EditorialPalette.paper,
                  border: Border.all(color: EditorialPalette.lime, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          color: EditorialPalette.lime,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          child: Text('APP EATEN // $_appLabel',
                              style: EditorialTypography.microMono),
                        ),
                        AnimatedBuilder(
                          animation: _nibbleCtrl,
                          builder: (_, __) => MochiShimejiSprite(
                            state: MochiState.chomping,
                            animValue: _nibbleCtrl.value,
                            size: 56,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Mochi ate $_appLabel & sent you back.',
                        style: EditorialTypography.sectionTitle
                            .copyWith(fontSize: 22)),
                    const SizedBox(height: 8),
                    Text(
                      'Doomscroll limit (${_seconds}s) reached. Rest your eyes 20 ft away for 20s and sit tall.',
                      style: EditorialTypography.bodyCopy,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: EditorialPalette.ink,
                          foregroundColor: EditorialPalette.lime,
                          shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero),
                        ),
                        onPressed: () {
                          setState(() {
                            _dismissedChomp = true;
                            _triggeredReturnHome = false;
                          });
                        },
                        child: Text('BREAK DONE // DISMISS CHOMP',
                            style: EditorialTypography.microMono
                                .copyWith(color: EditorialPalette.lime)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final isNibbling = state == MochiState.nibbling;
    final isSleeping = state == MochiState.sleeping;
    final postureAlertLabel = _slouching
        ? 'SLOUCHING! *NIBBLE*'
        : (_tooClose ? 'TOO CLOSE! *NIBBLE*' : 'DOOMSCROLL! *NIBBLE*');
    final headline = isSleeping
        ? 'STUDY MODE — MOCHI ASLEEP'
        : (isNibbling ? postureAlertLabel : '$_appLabel · ${_seconds}s');

    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.centerRight,
        child: AnimatedBuilder(
          animation: _nibbleCtrl,
          builder: (context, _) {
            final dx = isNibbling ? -(_nibbleCtrl.value * 16.0) : 0.0;
            return Transform.translate(
              offset: Offset(dx, 0),
              child: Container(
                width: 224,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isNibbling
                      ? EditorialPalette.lime
                      : EditorialPalette.paper,
                  border: Border.all(color: EditorialPalette.ink, width: 1.5),
                ),
                child: Row(
                  children: [
                    MochiShimejiSprite(
                      state: state,
                      animValue: _nibbleCtrl.value,
                      size: 48,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('JAGAMATA // ${state.name.toUpperCase()}',
                              style: EditorialTypography.microMono.copyWith(
                                  fontSize: 9,
                                  color: EditorialPalette.mutedInk)),
                          const SizedBox(height: 2),
                          Text(
                            headline,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: EditorialTypography.microMono.copyWith(
                                fontSize: 10, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class JagaMataApp extends StatelessWidget {
  const JagaMataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JagaMata',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: EditorialPalette.paper),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _productivePkgs = {
    'com.google.android.apps.docs': 'GOOGLE DOCS',
    'com.microsoft.office.word': 'MS WORD',
    'notion.id': 'NOTION',
    'com.adobe.reader': 'PDF READER',
    'com.google.android.apps.classroom': 'CLASSROOM',
  };

  static const _algorithmicPkgs = {
    'com.instagram.android': 'INSTAGRAM',
    'com.zhiliaoapp.musically': 'TIKTOK',
    'com.ss.android.ugc.trill': 'TIKTOK',
    'com.google.android.youtube': 'YOUTUBE',
    'com.twitter.android': 'X / TWITTER',
    'com.reddit.frontpage': 'REDDIT',
  };

  final FaceDetector _detector = FaceDetector(
    options: FaceDetectorOptions(
      enableTracking: true,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  CameraController? _camController;
  bool _isBusyFrame = false;
  Timer? _loopTimer;
  bool _guardianActive = false;
  bool _demoFastMode = true;
  int _doomscrollSeconds = 0;

  // Smoothed posture & proximity metrics + user calibration baseline
  double? _baselinePitch;
  double? _baselineRatio;
  double _smoothPitch = 0;
  double _smoothRatio = 0;
  int _badPostureFrames = 0;

  String _appLabel = 'STANDBY';
  AppCategory _category = AppCategory.neutral;
  bool _isSlouching = false;
  bool _isTooClose = false;
  String _postureMsg = 'CAMERA STANDBY';
  String? _bannerError;

  int get _warnSec => _demoFastMode ? 10 : 600;
  int get _chompSec => _demoFastMode ? 20 : 1200;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        setState(() => _postureMsg = 'NO CAMERA FOUND');
        return;
      }
      final front = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cams.first,
      );
      final ctrl = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _camController = ctrl;
        _postureMsg = 'FRONT CAMERA ACTIVE';
      });
      await ctrl.startImageStream((CameraImage img) async {
        if (_isBusyFrame || !mounted) return;
        _isBusyFrame = true;
        try {
          final sensorDeg = ctrl.description.sensorOrientation;
          final rot = InputImageRotation.values.firstWhere(
            (r) => r.rawValue == sensorDeg,
            orElse: () => InputImageRotation.rotation270deg,
          );
          final fmt = InputImageFormatValue.fromRawValue(img.format.raw);
          if (fmt != null && img.planes.isNotEmpty) {
            final buf = WriteBuffer();
            for (final p in img.planes) {
              buf.putUint8List(p.bytes);
            }
            final input = InputImage.fromBytes(
              bytes: buf.done().buffer.asUint8List(),
              metadata: InputImageMetadata(
                size: Size(img.width.toDouble(), img.height.toDouble()),
                rotation: rot,
                format: fmt,
                bytesPerRow: img.planes.first.bytesPerRow,
              ),
            );
            final faces = await _detector.processImage(input);
            if (!mounted) return;

            if (faces.isEmpty) {
              _badPostureFrames = 0;
              setState(() {
                _isSlouching = false;
                _isTooClose = false;
                _postureMsg = 'NO FACE IN FRAME';
              });
              return;
            }

            final f = faces.first;
            final rawPitch = f.headEulerAngleX ?? 0;
            // Use the longer frame dimension for stable orientation-independent ratio
            final maxDim = math.max(img.width.toDouble(), img.height.toDouble());
            final rawRatio = maxDim <= 0
                ? 0.0
                : (f.boundingBox.width / maxDim).clamp(0.0, 1.0);

            _baselinePitch ??= rawPitch;
            _baselineRatio ??= rawRatio;

            // Exponential moving average so single-frame jitter doesn't cause false alarms
            _smoothPitch = (_smoothPitch * 0.7) + (rawPitch * 0.3);
            _smoothRatio = (_smoothRatio * 0.7) + (rawRatio * 0.3);

            final pitchDrop = _smoothPitch - _baselinePitch!;
            final ratioGain = _smoothRatio - _baselineRatio!;

            final rawBad = (pitchDrop < -11.0) ||
                (_smoothPitch < -18.0) ||
                (ratioGain > 0.14) ||
                (_smoothRatio > 0.48);

            if (rawBad) {
              _badPostureFrames++;
            } else {
              _badPostureFrames = math.max(0, _badPostureFrames - 1);
            }

            final confirmedBad = _badPostureFrames >= 4;
            final slouchNow = confirmedBad &&
                (pitchDrop < -11.0 || _smoothPitch < -18.0);
            final closeNow = confirmedBad &&
                (ratioGain > 0.14 || _smoothRatio > 0.48);

            setState(() {
              _isSlouching = slouchNow;
              _isTooClose = closeNow;
              if (slouchNow && closeNow) {
                _postureMsg = 'SLOUCH + TOO CLOSE // SIT UPRIGHT';
              } else if (slouchNow) {
                _postureMsg = 'TECH-NECK ALERT // SIT UPRIGHT';
              } else if (closeNow) {
                _postureMsg = 'SCREEN TOO CLOSE // PULL BACK';
              } else {
                _postureMsg = 'POSTURE NOMINAL';
              }
            });
          }
        } catch (e) {
          if (mounted) setState(() => _bannerError = 'Camera stream: $e');
        } finally {
          _isBusyFrame = false;
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _postureMsg = 'CAMERA UNAVAILABLE';
          _bannerError = 'Camera init: $e';
        });
      }
    }
  }

  void _recalibratePosture() {
    setState(() {
      _baselinePitch = _smoothPitch == 0 ? null : _smoothPitch;
      _baselineRatio = _smoothRatio == 0 ? null : _smoothRatio;
      _badPostureFrames = 0;
      _isSlouching = false;
      _isTooClose = false;
      _postureMsg = 'BASELINE CALIBRATED TO CURRENT POSTURE';
    });
  }

  Future<void> _pollApp() async {
    try {
      final now = DateTime.now();
      final stats = await AppUsage()
          .getAppUsage(now.subtract(const Duration(seconds: 20)), now);
      if (stats.isEmpty) {
        _category = AppCategory.neutral;
        _appLabel = 'JAGAMATA IDLE';
        return;
      }
      stats.sort((a, b) => b.endDate.compareTo(a.endDate));
      final pkg = stats.first.packageName;
      if (_productivePkgs.containsKey(pkg)) {
        _category = AppCategory.productive;
        _appLabel = _productivePkgs[pkg]!;
        _doomscrollSeconds = 0;
      } else if (_algorithmicPkgs.containsKey(pkg)) {
        _category = AppCategory.algorithmic;
        _appLabel = _algorithmicPkgs[pkg]!;
        _doomscrollSeconds++;
      } else {
        _category = AppCategory.neutral;
        _appLabel = pkg.split('.').last.toUpperCase();
      }
    } catch (_) {
      _category = AppCategory.neutral;
      _appLabel = 'USAGE ACCESS NEEDED';
      _bannerError = 'Enable Usage Access & Display Over Other Apps in Settings.';
    }
  }

  Future<void> _toggleGuardian() async {
    if (_guardianActive) {
      _loopTimer?.cancel();
      await FlutterOverlayWindow.closeOverlay();
      setState(() {
        _guardianActive = false;
        _doomscrollSeconds = 0;
      });
      return;
    }

    try {
      final granted = await FlutterOverlayWindow.isPermissionGranted() ?? false;
      if (!granted) await FlutterOverlayWindow.requestPermission();

      await FlutterOverlayWindow.showOverlay(
        enableDrag: true,
        overlayTitle: 'JagaMata Mochi',
        overlayContent: 'Parallel posture & anti-doomscroll guard',
        flag: OverlayFlag.defaultFlag,
        visibility: NotificationVisibility.visibilityPublic,
        positionGravity: PositionGravity.right,
        height: 150,
        width: WindowSize.matchParent,
      );

      setState(() => _guardianActive = true);

      _loopTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
        await _pollApp();
        await FlutterOverlayWindow.shareData({
          'seconds': _doomscrollSeconds,
          'warnSec': _warnSec,
          'chompSec': _chompSec,
          'category': _category.name,
          'appLabel': _appLabel,
          'slouching': _isSlouching,
          'tooClose': _isTooClose,
        });
        if (mounted) setState(() {});
      });
    } catch (e) {
      setState(() => _bannerError = 'Overlay error: $e');
    }
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _camController?.dispose();
    _detector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PixelGridBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('JAGAMATA // EDITORIAL v1.2',
                      style: EditorialTypography.microMono),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: _guardianActive
                          ? EditorialPalette.lime
                          : EditorialPalette.paper,
                      border: Border.all(color: EditorialPalette.hairline),
                    ),
                    child: Text(
                      _guardianActive ? 'GUARD: ACTIVE' : 'GUARD: STANDBY',
                      style: EditorialTypography.microMono.copyWith(fontSize: 9),
                    ),
                  ),
                ],
              ),
              const Divider(color: EditorialPalette.hairline, height: 18),
              Wrap(
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('An ', style: EditorialTypography.displayHero),
                  LimeHighlightText(
                    text: 'anti-doomscroll',
                    style: EditorialTypography.displayHero,
                  ),
                  Text(' & ', style: EditorialTypography.displayHero),
                  LimeHighlightText(
                    text: 'posture guard',
                    style: EditorialTypography.displayHero,
                  ),
                  Text(' for real apps.',
                      style: EditorialTypography.displayHero),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Separates study tools from algorithmic feeds, watches neck tilt & eye distance, and chomps over-scrolling apps.',
                style: EditorialTypography.bodyCopy,
              ),
              const SizedBox(height: 14),
              if (_bannerError != null) ...[
                BrutalistBox(
                  backgroundColor: EditorialPalette.lime,
                  padding: const EdgeInsets.all(10),
                  child: Text('NOTE // $_bannerError',
                      style: EditorialTypography.microMono),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: BrutalistBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ACTIVE CONTEXT',
                              style: EditorialTypography.microMono.copyWith(
                                  fontSize: 9,
                                  color: EditorialPalette.mutedInk)),
                          const SizedBox(height: 4),
                          Text(
                            _appLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EditorialTypography.sectionTitle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'CLASS: ${_category.name.toUpperCase()}',
                            style: EditorialTypography.microMono.copyWith(
                              fontSize: 9.5,
                              color: _category == AppCategory.productive
                                  ? EditorialPalette.safeGreen
                                  : EditorialPalette.alertOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BrutalistBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SCROLL TIMER',
                              style: EditorialTypography.microMono.copyWith(
                                  fontSize: 9,
                                  color: EditorialPalette.mutedInk)),
                          const SizedBox(height: 4),
                          Text(
                            '${_doomscrollSeconds}s / ${_chompSec}s',
                            style: EditorialTypography.sectionTitle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'NIBBLE @ ${_warnSec}s · EAT @ ${_chompSec}s',
                            style: EditorialTypography.microMono
                                .copyWith(fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              BrutalistBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('POSTURE & EYE DISTANCE',
                            style: EditorialTypography.microMono.copyWith(
                                fontSize: 9,
                                color: EditorialPalette.mutedInk)),
                        TextButton(
                          onPressed: _recalibratePosture,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            backgroundColor: EditorialPalette.lime,
                            shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero),
                          ),
                          child: Text('CALIBRATE GOOD POSTURE',
                              style: EditorialTypography.microMono
                                  .copyWith(fontSize: 9)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(_postureMsg, style: EditorialTypography.bodyCopy),
                    const SizedBox(height: 4),
                    Text(
                      'PITCH: ${_smoothPitch.toStringAsFixed(1)}°  //  EYE RATIO: ${(_smoothRatio * 100).toStringAsFixed(0)}%',
                      style: EditorialTypography.microMono
                          .copyWith(color: EditorialPalette.mutedInk),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              BrutalistBox(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DEMO SPEED (10S / 20S)',
                            style: EditorialTypography.microMono),
                        Text(
                          _demoFastMode
                              ? 'Fast mode: Nibble 10s, Eat app 20s'
                              : 'Standard mode: Nibble 10m, Eat app 20m',
                          style: EditorialTypography.microMono.copyWith(
                              fontSize: 9, color: EditorialPalette.mutedInk),
                        ),
                      ],
                    ),
                    Switch(
                      value: _demoFastMode,
                      activeTrackColor: EditorialPalette.lime,
                      thumbColor:
                          const WidgetStatePropertyAll(EditorialPalette.ink),
                      onChanged: (v) => setState(() => _demoFastMode = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _guardianActive
                        ? EditorialPalette.paper
                        : EditorialPalette.ink,
                    foregroundColor: _guardianActive
                        ? EditorialPalette.ink
                        : EditorialPalette.lime,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                      side: BorderSide(
                          color: EditorialPalette.hairline, width: 1.5),
                    ),
                  ),
                  onPressed: _toggleGuardian,
                  child: Text(
                    _guardianActive
                        ? 'STOP MOCHI OVERLAY'
                        : 'LAUNCH MOCHI OVERLAY',
                    style: EditorialTypography.microMono.copyWith(
                        color: _guardianActive
                            ? EditorialPalette.ink
                            : EditorialPalette.lime,
                        fontSize: 11,
                        fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
