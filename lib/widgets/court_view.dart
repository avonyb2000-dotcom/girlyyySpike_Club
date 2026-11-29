import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';

/// Draws half a volleyball court with the players and the ball.
/// When the step changes, the players slide to their new spots.
class CourtView extends StatelessWidget {
  final PlayStep step;
  final double width;
  final bool small;

  const CourtView({super.key, required this.step, required this.width, this.small = false});

  @override
  Widget build(BuildContext context) {
    final height = width * 300 / 342;
    final dot = small ? 12.0 : 38.0;
    final ball = small ? 8.0 : 18.0;

    double clamp(double v, double max) => v.clamp(0.0, max).toDouble();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.court,
        border: Border(
          top: BorderSide(color: small ? AppColors.ocean : Colors.white, width: small ? 3 : 7),
          left: BorderSide(color: small ? AppColors.ocean : Colors.white, width: small ? 1.5 : 3),
          right: BorderSide(color: small ? AppColors.ocean : Colors.white, width: small ? 1.5 : 3),
          bottom: BorderSide(color: small ? AppColors.ocean : Colors.white, width: small ? 1.5 : 3),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Attack line (3 meters from the net = one third of the half court)
          Positioned(
            top: height / 3,
            left: 0,
            right: 0,
            child: Container(height: 1.5, color: AppColors.courtLine),
          ),
          if (!small)
            const Positioned(
              right: 6,
              top: 2,
              child: Text('NET', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF7A4E10))),
            ),
          for (final entry in step.positions.entries)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              left: clamp(entry.value.dx * width - dot / 2, width - dot),
              top: clamp(entry.value.dy * height - dot / 2, height - dot),
              child: _player(entry.key, dot),
            ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            left: clamp(step.ball.dx * width - ball / 2, width - ball),
            top: clamp(step.ball.dy * height - ball / 2, height - ball),
            child: Container(
              width: ball,
              height: ball,
              decoration: BoxDecoration(
                color: const Color(0xFFFF5D47),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: small ? 1 : 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _player(String id, double size) {
    final label = id == 'OH2' ? 'OH' : id;
    Color background = AppColors.navy;
    Color textColor = Colors.white;
    if (id == 'S') {
      background = AppColors.sand;
      textColor = AppColors.navy;
    } else if (id == 'L') {
      background = Colors.white;
      textColor = AppColors.navy;
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ocean, width: small ? 1 : 2),
      ),
      child: small
          ? null
          : Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)),
    );
  }
}
