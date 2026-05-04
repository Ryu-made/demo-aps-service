import 'package:flutter/material.dart';
import '../../domain/models/schedule_entry.dart';
import '../../../resources/domain/models/equipment.dart';

const double kHourWidth = 60.0;
const double kRowHeight = 56.0;
const double kTimeAxisHeight = 40.0;

const _blockColors = [
  Color(0xFF1E88E5),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFF00897B),
];

class GanttPainter extends CustomPainter {
  const GanttPainter({
    required this.entries,
    required this.equipments,
    required this.date,
  });

  final List<ScheduleEntry> entries;
  final List<Equipment> equipments;
  final DateTime date;

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    _drawTimeAxis(canvas);
    _drawBlocks(canvas);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0x1FFFFFFF)
      ..strokeWidth = 1;

    for (int i = 0; i <= equipments.length; i++) {
      final y = kTimeAxisHeight + i * kRowHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    for (int h = 0; h <= 24; h++) {
      final x = h * kHourWidth;
      canvas.drawLine(Offset(x, kTimeAxisHeight), Offset(x, size.height), linePaint);
    }
  }

  void _drawTimeAxis(Canvas canvas) {
    final tickPaint = Paint()
      ..color = const Color(0x61FFFFFF)
      ..strokeWidth = 1;

    for (int h = 0; h <= 23; h++) {
      final x = h * kHourWidth;

      canvas.drawLine(
        Offset(x, kTimeAxisHeight - 6),
        Offset(x, kTimeAxisHeight),
        tickPaint,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '${h.toString().padLeft(2, '0')}:00',
          style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x + 2, kTimeAxisHeight - 22));
    }
  }

  void _drawBlocks(Canvas canvas) {
    const blockPad = 8.0;
    const blockH = kRowHeight - blockPad * 2;

    for (final entry in entries) {
      final eqIndex = equipments.indexWhere((e) => e.id == entry.equipmentId);
      if (eqIndex < 0) continue;

      final startMin = entry.startTime.hour * 60 + entry.startTime.minute;
      final endMin = entry.endTime.hour * 60 + entry.endTime.minute;
      final x = startMin.toDouble();
      final w = (endMin - startMin).toDouble();
      final y = kTimeAxisHeight + eqIndex * kRowHeight + blockPad;

      final colorIdx = entry.orderId.hashCode.abs() % _blockColors.length;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, blockH),
          const Radius.circular(4),
        ),
        Paint()
          ..color = _blockColors[colorIdx]
          ..style = PaintingStyle.fill,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: entry.orderId,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: w - 10);
      tp.paint(canvas, Offset(x + 6, y + (blockH - tp.height) / 2));
    }
  }

  @override
  bool shouldRepaint(GanttPainter old) =>
      entries != old.entries ||
      equipments != old.equipments ||
      date != old.date;
}
