import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;

class SplashScreen extends StatefulWidget {
  final Widget nextScreen;

  const SplashScreen({super.key, required this.nextScreen});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _zoomController;
  late AnimationController _backlightController;
  late AnimationController _sparkleController;
  late AnimationController _doodleController;
  
  late Animation<double> _zoomAnimation;
  late Animation<double> _backlightAnimation;

  @override
  void initState() {
    super.initState();

    // Zoom in/out breathing effect
    _zoomController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _zoomAnimation = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(
        parent: _zoomController,
        curve: Curves.easeInOut,
      ),
    );

    // Backlight glow from behind
    _backlightController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _backlightAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _backlightController,
        curve: Curves.easeInOut,
      ),
    );

    // Sparkles effect
    _sparkleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();

    // Doodle lines animation
    _doodleController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat();

    // Navigate after 3 seconds
    Timer(const Duration(milliseconds: 3000), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                widget.nextScreen,
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _zoomController.dispose();
    _backlightController.dispose();
    _sparkleController.dispose();
    _doodleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFF87CEEB), // Light blue background
        ),
        child: Stack(
          children: [
            // Animated doodle lines in background
            AnimatedBuilder(
              animation: _doodleController,
              builder: (context, child) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: DoodleLinesPainter(_doodleController.value),
                );
              },
            ),

            // Main logo with all effects
            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _zoomAnimation,
                  _backlightAnimation,
                  _sparkleController,
                ]),
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Backlight glow from behind (largest)
                      Transform.scale(
                        scale: _zoomAnimation.value * 1.2,
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.85,
                          height: MediaQuery.of(context).size.width * 0.85,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.white.withOpacity(_backlightAnimation.value * 0.8),
                                Colors.yellow.withOpacity(_backlightAnimation.value * 0.4),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Secondary backlight layer
                      Transform.scale(
                        scale: _zoomAnimation.value * 1.1,
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.8,
                          height: MediaQuery.of(context).size.width * 0.8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(_backlightAnimation.value * 0.6),
                                blurRadius: 60,
                                spreadRadius: 30,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // The logo with zoom breathing
                      Transform.scale(
                        scale: _zoomAnimation.value,
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.75,
                          height: MediaQuery.of(context).size.width * 0.75,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(50),
                            child: Image.asset(
                              'assets/images/logo-removebg.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),

                      // Sparkles overlay
                      Transform.scale(
                        scale: _zoomAnimation.value,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.85,
                          height: MediaQuery.of(context).size.width * 0.85,
                          child: CustomPaint(
                            painter: SparklesPainter(
                              _sparkleController.value,
                              MediaQuery.of(context).size.width * 0.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Sparkles painter
class SparklesPainter extends CustomPainter {
  final double animationValue;
  final double radius;

  SparklesPainter(this.animationValue, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    
    // Create 8 sparkles around the logo
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) + (animationValue * math.pi * 2);
      final distance = radius * (0.9 + (math.sin(animationValue * math.pi * 4 + i) * 0.1));
      
      final x = center.dx + math.cos(angle) * distance;
      final y = center.dy + math.sin(angle) * distance;

      // Sparkle opacity pulses
      final opacity = (math.sin(animationValue * math.pi * 4 + i) + 1) / 2;
      paint.color = Colors.white.withOpacity(opacity * 0.8);

      // Draw sparkle as a star
      _drawStar(canvas, paint, Offset(x, y), 8 + (opacity * 4));
    }
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double size) {
    final path = Path();
    
    // 4-point star
    path.moveTo(center.dx, center.dy - size);
    path.lineTo(center.dx + size * 0.3, center.dy - size * 0.3);
    path.lineTo(center.dx + size, center.dy);
    path.lineTo(center.dx + size * 0.3, center.dy + size * 0.3);
    path.lineTo(center.dx, center.dy + size);
    path.lineTo(center.dx - size * 0.3, center.dy + size * 0.3);
    path.lineTo(center.dx - size, center.dy);
    path.lineTo(center.dx - size * 0.3, center.dy - size * 0.3);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SparklesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

// Doodle lines painter (lightning/connection lines around brain)
class DoodleLinesPainter extends CustomPainter {
  final double animationValue;

  DoodleLinesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width * 0.25;

    // Draw 6 animated doodle lines
    for (int i = 0; i < 6; i++) {
      final startAngle = (i * math.pi / 3) + (animationValue * math.pi / 4);
      final progress = ((animationValue + (i * 0.15)) % 1.0);
      
      // Line opacity pulses
      final opacity = math.sin(progress * math.pi);
      paint.color = Colors.white.withOpacity(opacity * 0.6);

      // Start point on circle
      final startX = center.dx + math.cos(startAngle) * baseRadius;
      final startY = center.dy + math.sin(startAngle) * baseRadius;

      // Create a squiggly line going outward
      final path = Path();
      path.moveTo(startX, startY);

      final segments = 5;
      for (int j = 1; j <= segments; j++) {
        final t = j / segments * progress;
        final distance = baseRadius + (t * baseRadius * 0.8);
        
        // Add some wiggle to the line
        final wiggle = math.sin(t * math.pi * 4 + animationValue * math.pi * 2) * 15;
        final angle = startAngle + (wiggle * 0.01);
        
        final x = center.dx + math.cos(angle) * distance;
        final y = center.dy + math.sin(angle) * distance;

        path.lineTo(x, y);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(DoodleLinesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}