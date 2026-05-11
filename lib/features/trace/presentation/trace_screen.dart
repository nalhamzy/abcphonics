// lib/features/trace/presentation/trace_screen.dart
//
// TraceScreen — finger-trace a letter using CustomPainter.
// Dashed guide path + real-time finger stroke.
// "Good job!" celebration overlay on successful trace.
//
// SPEC §5 Screen 3, §6 Task 5.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/tokens.dart';
import '../../../data/phonics_data.dart';

class TraceScreen extends StatefulWidget {
  final String letterKey;

  const TraceScreen({super.key, required this.letterKey});

  @override
  State<TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends State<TraceScreen>
    with SingleTickerProviderStateMixin {
  final List<Offset> _strokes = [];
  bool _showSuccess = false;

  late final PhonicsEntry? _entry;
  late final AnimationController _celebrationController;
  late final Animation<double> _celebrationScale;

  // Guide anchor points (normalised 0-1 relative to canvas size).
  // These are simplified letter outlines; ui-ux-designer refines exact paths.
  // Currently a vertical stroke as placeholder.
  // Task 5 implementation replaces with per-letter paths.
  static const List<Offset> _guidePath = [
    Offset(0.5, 0.15),
    Offset(0.5, 0.85),
  ];

  @override
  void initState() {
    super.initState();
    _entry = entryForKey(widget.letterKey);
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _celebrationScale = CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details, Size canvasSize) {
    if (_showSuccess) return;
    setState(() {
      _strokes.add(details.localPosition);
      // Circular buffer: keep last 500 points to avoid memory growth.
      if (_strokes.length > 500) _strokes.removeAt(0);
    });
    _checkTrace(canvasSize);
  }

  void _checkTrace(Size canvasSize) {
    if (_strokes.length < 20) return;
    // Compare stroke points to guide path anchors.
    // Success when average distance to nearest guide anchor < 30% of canvas width.
    final threshold = canvasSize.width * 0.30;
    double totalDist = 0;
    for (final point in _strokes) {
      double minDist = double.infinity;
      for (final anchor in _guidePath) {
        final ax = anchor.dx * canvasSize.width;
        final ay = anchor.dy * canvasSize.height;
        final d = sqrt(pow(point.dx - ax, 2) + pow(point.dy - ay, 2));
        if (d < minDist) minDist = d;
      }
      totalDist += minDist;
    }
    final avgDist = totalDist / _strokes.length;
    if (avgDist < threshold && !_showSuccess) {
      _triggerSuccess();
    }
  }

  void _triggerSuccess() {
    HapticFeedback.lightImpact();
    setState(() => _showSuccess = true);
    _celebrationController.forward();
  }

  void _reset() {
    setState(() {
      _strokes.clear();
      _showSuccess = false;
    });
    _celebrationController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    if (entry == null) {
      return const Scaffold(body: Center(child: Text('Letter not found')));
    }

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kInk),
        title: Text(
          'Trace ${entry.uppercase}',
          style: const TextStyle(
            color: kInk,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: kInkSoft),
            tooltip: 'Try again',
            onPressed: _reset,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Tracing canvas
          LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              return GestureDetector(
                onPanUpdate: (d) => _onPanUpdate(d, size),
                onPanEnd: (_) {}, // intentional no-op
                child: CustomPaint(
                  size: size,
                  painter: _TracePainter(
                    strokes: _strokes,
                    guidePath: _guidePath,
                    canvasSize: size,
                    letterLabel: entry.uppercase,
                  ),
                ),
              );
            },
          ),
          // "Good job!" celebration overlay
          if (_showSuccess) _buildCelebration(entry),
        ],
      ),
    );
  }

  Widget _buildCelebration(PhonicsEntry entry) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: ScaleTransition(
            scale: _celebrationScale,
            child: Container(
              margin: const EdgeInsets.all(kSpaceXL),
              padding: const EdgeInsets.all(kSpaceXL),
              decoration: BoxDecoration(
                color: kPanel,
                borderRadius: BorderRadius.circular(kRadiusCard * 2),
                boxShadow: [
                  BoxShadow(
                    color: kAccent.withValues(alpha: 0.3),
                    blurRadius: 32,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '🎉',
                    style: TextStyle(fontSize: 64),
                  ),
                  const SizedBox(height: kSpaceS),
                  const Text(
                    'Good job!',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: kAccent,
                    ),
                  ),
                  const SizedBox(height: kSpaceXS),
                  Text(
                    'You traced ${entry.uppercase}!',
                    style: const TextStyle(
                      fontSize: 16,
                      color: kInkSoft,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: kSpaceL),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: _reset,
                        child: const Text('Try Again'),
                      ),
                      const SizedBox(width: kSpaceM),
                      FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CustomPainter
// ---------------------------------------------------------------------------

class _TracePainter extends CustomPainter {
  final List<Offset> strokes;
  final List<Offset> guidePath;
  final Size canvasSize;
  final String letterLabel;

  _TracePainter({
    required this.strokes,
    required this.guidePath,
    required this.canvasSize,
    required this.letterLabel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // --- Draw letter label as large guide background ---
    final textPainter = TextPainter(
      text: TextSpan(
        text: letterLabel,
        style: TextStyle(
          fontSize: size.width * 0.7,
          fontWeight: FontWeight.w900,
          color: kHairline.withValues(alpha: 0.5),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ),
    );

    // --- Draw dashed guide path ---
    final guidePaint = Paint()
      ..color = kInkSoft.withValues(alpha: 0.4)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (guidePath.length >= 2) {
      final path = Path();
      final first = Offset(
        guidePath.first.dx * size.width,
        guidePath.first.dy * size.height,
      );
      path.moveTo(first.dx, first.dy);
      for (int i = 1; i < guidePath.length; i++) {
        path.lineTo(
          guidePath[i].dx * size.width,
          guidePath[i].dy * size.height,
        );
      }
      // Dash effect via path metrics
      final dashedPath = _dashPath(path, dashLength: 12, gapLength: 8);
      canvas.drawPath(dashedPath, guidePaint);
    }

    // --- Draw finger stroke ---
    if (strokes.length >= 2) {
      final strokePaint = Paint()
        ..color = kPrimary
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final strokePath = Path();
      strokePath.moveTo(strokes.first.dx, strokes.first.dy);
      for (int i = 1; i < strokes.length; i++) {
        // Smooth with quadratic bezier
        final prev = strokes[i - 1];
        final curr = strokes[i];
        strokePath.quadraticBezierTo(
          prev.dx,
          prev.dy,
          (prev.dx + curr.dx) / 2,
          (prev.dy + curr.dy) / 2,
        );
      }
      canvas.drawPath(strokePath, strokePaint);
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) =>
      old.strokes.length != strokes.length;

  /// Converts a continuous path to a dashed path.
  Path _dashPath(Path source, {double dashLength = 10, double gapLength = 6}) {
    final result = Path();
    for (final metric in source.computeMetrics()) {
      double distance = 0;
      bool draw = true;
      while (distance < metric.length) {
        final len = draw ? dashLength : gapLength;
        if (draw) {
          result.addPath(
            metric.extractPath(distance, distance + len),
            Offset.zero,
          );
        }
        distance += len;
        draw = !draw;
      }
    }
    return result;
  }
}
