import 'package:flutter/material.dart';

class TelemetryChart extends StatelessWidget {
  final List<double> cpuHistory;
  final List<double> ramHistory;

  const TelemetryChart({
    super.key,
    required this.cpuHistory,
    required this.ramHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14171A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CPU & RAM Telemetry History',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  _legendDot(const Color(0xFFA3E635), 'CPU'),
                  const SizedBox(width: 12),
                  _legendDot(const Color(0xFF38BDF8), 'RAM'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            width: double.infinity,
            child: CustomPaint(
              painter: _LineChartPainter(
                cpuPoints: cpuHistory,
                ramPoints: ramHistory,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('-40s', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
              Text('-20s', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
              Text('Live', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> cpuPoints;
  final List<double> ramPoints;

  _LineChartPainter({required this.cpuPoints, required this.ramPoints});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1;

    // Draw horizontal grid lines (0%, 50%, 100%)
    for (int i = 0; i <= 2; i++) {
      final y = size.height * (i / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    _drawSeries(canvas, size, ramPoints, const Color(0xFF38BDF8), fill: false);
    _drawSeries(canvas, size, cpuPoints, const Color(0xFFA3E635), fill: true);
  }

  void _drawSeries(
    Canvas canvas,
    Size size,
    List<double> points,
    Color color, {
    required bool fill,
  }) {
    if (points.length < 2) return;

    final path = Path();
    final stepX = size.width / (points.length - 1);

    for (int i = 0; i < points.length; i++) {
      final x = i * stepX;
      final normalized = (points[i].clamp(0, 100)) / 100.0;
      final y = size.height - (normalized * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    if (fill) {
      final fillPath = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.25), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(fillPath, fillPaint);
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    // Draw glowing dot on latest live point
    final lastX = (points.length - 1) * stepX;
    final lastY = size.height - ((points.last.clamp(0, 100)) / 100.0 * size.height);
    canvas.drawCircle(Offset(lastX, lastY), 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}
