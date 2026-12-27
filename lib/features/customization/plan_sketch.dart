import 'dart:convert';

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

/// Freehand interior plan, same idea as section 8 of the paper fiche.
class PlanSketchPad extends StatefulWidget {
  const PlanSketchPad({
    super.key,
    required this.strokes,
    required this.onChanged,
  });

  final List<List<Offset>> strokes;
  final ValueChanged<List<List<Offset>>> onChanged;

  @override
  State<PlanSketchPad> createState() => _PlanSketchPadState();
}

class _PlanSketchPadState extends State<PlanSketchPad> {
  void _start(Offset point) {
    widget.onChanged([
      ...widget.strokes,
      [point],
    ]);
  }

  void _extend(Offset point) {
    if (widget.strokes.isEmpty) return;
    final next = [
      for (var i = 0; i < widget.strokes.length; i++)
        if (i == widget.strokes.length - 1)
          [...widget.strokes[i], point]
        else
          widget.strokes[i],
    ];
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Dessinez l\'aménagement intérieur souhaité.',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 4 / 3,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(constraints.maxWidth, constraints.maxHeight);
                  Offset norm(Offset p) => Offset(
                        size.width == 0 ? 0 : p.dx / size.width,
                        size.height == 0 ? 0 : p.dy / size.height,
                      );
                  return GestureDetector(
                    onPanStart: (d) => _start(norm(d.localPosition)),
                    onPanUpdate: (d) => _extend(norm(d.localPosition)),
                    child: CustomPaint(
                      painter: _SketchPainter(widget.strokes, normalized: true),
                      size: size,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: widget.strokes.isEmpty
                ? null
                : () => widget.onChanged(const []),
            child: const Text('Effacer le plan'),
          ),
        ),
      ],
    );
  }
}

class PlanSketchView extends StatelessWidget {
  const PlanSketchView({super.key, required this.encoded});

  final String encoded;

  @override
  Widget build(BuildContext context) {
    final strokes = decodeSketch(encoded);
    if (strokes.isEmpty) return const SizedBox.shrink();
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: CustomPaint(painter: _SketchPainter(strokes, normalized: true)),
      ),
    );
  }
}

class _SketchPainter extends CustomPainter {
  _SketchPainter(this.strokes, {this.normalized = false});

  final List<List<Offset>> strokes;
  final bool normalized;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.brandGrey
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      final path = Path();
      final first = _point(stroke.first, size);
      path.moveTo(first.dx, first.dy);
      for (final point in stroke.skip(1)) {
        final p = _point(point, size);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  Offset _point(Offset point, Size size) {
    if (!normalized) return point;
    return Offset(point.dx * size.width, point.dy * size.height);
  }

  @override
  bool shouldRepaint(covariant _SketchPainter oldDelegate) => true;
}

String encodeSketch(List<List<Offset>> strokes) {
  final data = [
    for (final stroke in strokes)
      [
        for (final p in stroke) [p.dx, p.dy],
      ],
  ];
  return jsonEncode(data);
}

List<List<Offset>> decodeSketch(String encoded) {
  if (encoded.isEmpty) return const [];
  try {
    final raw = jsonDecode(encoded) as List<dynamic>;
    return [
      for (final stroke in raw)
        [
          for (final p in stroke as List<dynamic>)
            Offset((p[0] as num).toDouble(), (p[1] as num).toDouble()),
        ],
    ];
  } catch (_) {
    return const [];
  }
}
