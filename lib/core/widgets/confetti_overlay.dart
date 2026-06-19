import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'dart:math';

import '../theme/app_theme.dart';

/// A reusable confetti celebration overlay
class ConfettiOverlay extends StatefulWidget {
  final Widget child;
  final ConfettiController controller;

  const ConfettiOverlay({
    super.key,
    required this.child,
    required this.controller,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        // Center top confetti
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: widget.controller,
            blastDirection: pi / 2, // downward
            maxBlastForce: 5,
            minBlastForce: 2,
            emissionFrequency: 0.05,
            numberOfParticles: 20,
            gravity: 0.2,
            shouldLoop: false,
            colors: const [
              AppTheme.primaryColor,
              AppTheme.secondaryColor,
              AppTheme.successColor,
              Color(0xFF74B9FF),
              Color(0xFFFF6B6B),
              Colors.white,
            ],
            createParticlePath: _drawStar,
          ),
        ),
      ],
    );
  }

  /// Creates a star-shaped confetti particle
  Path _drawStar(Size size) {
    final path = Path();
    final random = Random();

    // Mix of stars and circles
    if (random.nextBool()) {
      // Star shape
      final centerX = size.width / 2;
      final centerY = size.height / 2;
      final outerRadius = size.width / 2;
      final innerRadius = size.width / 4;

      for (int i = 0; i < 5; i++) {
        final outerAngle = (i * 72 - 90) * (pi / 180);
        final innerAngle = ((i * 72) + 36 - 90) * (pi / 180);

        if (i == 0) {
          path.moveTo(
            centerX + outerRadius * cos(outerAngle),
            centerY + outerRadius * sin(outerAngle),
          );
        } else {
          path.lineTo(
            centerX + outerRadius * cos(outerAngle),
            centerY + outerRadius * sin(outerAngle),
          );
        }
        path.lineTo(
          centerX + innerRadius * cos(innerAngle),
          centerY + innerRadius * sin(innerAngle),
        );
      }
      path.close();
    } else {
      // Circle shape
      path.addOval(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: size.width / 2,
        ),
      );
    }

    return path;
  }
}

/// Helper class to manage confetti triggers
class ConfettiHelper {
  static final ConfettiController _controller = ConfettiController(
    duration: const Duration(seconds: 3),
  );

  static ConfettiController get controller => _controller;

  static void celebrate() {
    _controller.play();
  }

  static void dispose() {
    _controller.dispose();
  }
}
