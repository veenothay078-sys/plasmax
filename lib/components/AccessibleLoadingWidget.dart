import 'package:flutter/material.dart';

/// Production-ready, accessible loading widget with:
/// - Circular logo with pulsing animation
/// - Rotating progress ring
/// - Optional top progress bar
/// - Respects reduced-motion accessibility preferences
class AccessibleLoadingWidget extends StatefulWidget {
  /// Asset path to the logo image (e.g., 'assets/logo.png')
  final String logoAsset;

  /// Color of the rotating ring indicator
  final Color ringColor;

  /// Color of the optional top progress bar
  final Color topBarColor;

  /// Size of the logo in logical pixels
  final double logoSize;

  /// Thickness of the rotating ring
  final double ringWidth;

  /// Show the thin top linear progress bar
  final bool showTopProgress;

  /// Loading message for accessibility (screen readers)
  final String? semanticLabel;

  const AccessibleLoadingWidget({
    super.key,
    this.logoAsset = 'assets/logo.png',
    this.ringColor = const Color(0xFFD32F2F),
    this.topBarColor = const Color(0xFF2196F3),
    this.logoSize = 80.0,
    this.ringWidth = 4.0,
    this.showTopProgress = true,
    this.semanticLabel,
  });

  @override
  State<AccessibleLoadingWidget> createState() =>
      _AccessibleLoadingWidgetState();
}

class _AccessibleLoadingWidgetState extends State<AccessibleLoadingWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;
  bool _prefersReducedMotion = false;

  @override
  void initState() {
    super.initState();
    _checkReducedMotion();
    _initializeAnimations();
    _precacheImage();
  }

  /// Check if user prefers reduced motion
  void _checkReducedMotion() {
    final mediaQuery = MediaQuery.of(context);
    _prefersReducedMotion = mediaQuery.disableAnimations;
  }

  /// Initialize animation controllers
  void _initializeAnimations() {
    // Pulsing animation: 0.94 -> 1.06 -> 0.94 (1 second)
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Rotating animation: continuous 360° (1.6-1.8s linear)
    _rotateController = AnimationController(
      duration: const Duration(milliseconds: 1700),
      vsync: this,
    );

    _rotateAnimation = Tween<double>(begin: 0, end: 2 * 3.14159).animate(
      CurvedAnimation(parent: _rotateController, curve: Curves.linear),
    );

    // Start animations unless reduced motion is enabled
    if (!_prefersReducedMotion) {
      _pulseController.repeat(reverse: true);
      _rotateController.repeat();
    }
  }

  /// Pre-cache the logo image for optimal performance
  void _precacheImage() {
    precacheImage(
      AssetImage(widget.logoAsset),
      context,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final mediaQuery = MediaQuery.of(context);
    final newPrefersReducedMotion = mediaQuery.disableAnimations;

    if (newPrefersReducedMotion != _prefersReducedMotion) {
      _prefersReducedMotion = newPrefersReducedMotion;

      if (_prefersReducedMotion) {
        _pulseController.stop();
        _rotateController.stop();
      } else {
        if (!_pulseController.isAnimating) {
          _pulseController.repeat(reverse: true);
        }
        if (!_rotateController.isAnimating) {
          _rotateController.repeat();
        }
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel ?? 'Loading',
      button: false,
      enabled: false,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Optional top progress bar
          if (widget.showTopProgress)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.3, end: 0.7),
              duration: const Duration(seconds: 2),
              curve: Curves.easeInOut,
              builder: (context, value, child) {
                return ClipRRect(
                  borderRadius: BorderRadius.zero,
                  child: LinearProgressIndicator(
                    value: _prefersReducedMotion ? null : value,
                    minHeight: 2,
                    backgroundColor: widget.topBarColor.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      widget.topBarColor,
                    ),
                  ),
                );
              },
            ),
          
          // Main loading content
          Expanded(
            child: Center(
              child: SizedBox(
                width: widget.logoSize + widget.ringWidth * 4,
                height: widget.logoSize + widget.ringWidth * 4,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Rotating ring background
                    AnimatedBuilder(
                      animation: _rotateAnimation,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rotateAnimation.value,
                          child: child,
                        );
                      },
                      child: CustomPaint(
                        painter: _RotatingRingPainter(
                          color: widget.ringColor,
                          strokeWidth: widget.ringWidth,
                        ),
                        size: Size(
                          widget.logoSize + widget.ringWidth * 4,
                          widget.logoSize + widget.ringWidth * 4,
                        ),
                      ),
                    ),

                    // Pulsing logo
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: child,
                        );
                      },
                      child: Image.asset(
                        widget.logoAsset,
                        width: widget.logoSize,
                        height: widget.logoSize,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for the rotating ring indicator
class _RotatingRingPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _RotatingRingPainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - (strokeWidth / 2);

    // Draw arc (75% of circle for indeterminate look)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      2.356, // ~270 degrees
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RotatingRingPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

