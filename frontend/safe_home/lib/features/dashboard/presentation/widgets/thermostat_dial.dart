import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Molette radiale du thermostat : arc de 270° dont la portion active
/// (dégradé bleu ciel → cobalt) représente la consigne.
class ThermostatDial extends StatelessWidget {
  const ThermostatDial({
    super.key,
    required this.target,
    required this.min,
    required this.max,
    required this.statusLabel,
    this.active = true,
    this.size = 240,
  });

  final double target;
  final double min;
  final double max;
  final String statusLabel;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final progress = ((target - min) / (max - min)).clamp(0.0, 1.0);
    final valueColor = active ? AppColors.primary : AppColors.outline;

    return Semantics(
      label: 'Consigne ${target.toStringAsFixed(1)} degrés, $statusLabel',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _DialPainter(progress: progress, active: active),
          // La valeur se réduit pour toujours tenir à l'intérieur de l'arc.
          child: Padding(
            padding: EdgeInsets.all(size * 0.17),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'CONSIGNE',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                      letterSpacing: 1,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        target.toStringAsFixed(1),
                        style: AppTextStyles.numericalDisplay.copyWith(
                          fontSize: 52,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          color: valueColor,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '°C',
                          style: AppTextStyles.headlineMd.copyWith(
                            color: valueColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active
                            ? Icons.local_fire_department_outlined
                            : Icons.power_settings_new,
                        size: 16,
                        color: active ? AppColors.secondary : AppColors.outline,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: AppTextStyles.bodyMd.copyWith(
                          color: active ? AppColors.primary : AppColors.outline,
                        ),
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

class _DialPainter extends CustomPainter {
  const _DialPainter({required this.progress, required this.active});

  static const double _startAngle = math.pi * 0.75;
  static const double _sweep = math.pi * 1.5;
  static const double _stroke = 18;

  final double progress;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - _stroke;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _startAngle, _sweep, false, track);

    if (progress <= 0) return;
    final sweep = _sweep * progress;
    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: _startAngle,
        endAngle: _startAngle + _sweep,
        colors: active
            ? const [AppColors.accent, AppColors.primaryContainer]
            : const [AppColors.outlineVariant, AppColors.outline],
        transform: const GradientRotation(0),
      ).createShader(rect);
    canvas.drawArc(rect, _startAngle, sweep, false, activePaint);

    final angle = _startAngle + sweep;
    final knob = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas
      ..drawCircle(knob, 11, Paint()..color = AppColors.surfaceLowest)
      ..drawCircle(
        knob,
        11,
        Paint()
          ..color = AppColors.primaryContainer
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.active != active;
}
