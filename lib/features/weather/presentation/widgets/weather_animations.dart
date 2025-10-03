import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../../../core/constants/app_constants.dart';

class WeatherAnimations extends StatelessWidget {
  final String weatherMain;
  final String weatherDescription;
  final Widget child;

  const WeatherAnimations({
    super.key,
    required this.weatherMain,
    required this.weatherDescription,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background animation based on weather
        _buildWeatherAnimation(),
        // Original content on top
        child,
      ],
    );
  }

  Widget _buildWeatherAnimation() {
    final weatherType = _getWeatherType(weatherMain, weatherDescription);
    
    switch (weatherType) {
      case WeatherAnimationType.sunny:
        return const SunAnimation();
      case WeatherAnimationType.rainy:
        return const RainAnimation();
      case WeatherAnimationType.cloudy:
        return const CloudAnimation();
      case WeatherAnimationType.snowy:
        return const SnowAnimation();
      case WeatherAnimationType.stormy:
        return const StormAnimation();
      case WeatherAnimationType.foggy:
        return const FogAnimation();
    }
  }

  WeatherAnimationType _getWeatherType(String main, String description) {
    final mainLower = main.toLowerCase();
    final descLower = description.toLowerCase();

    if (mainLower.contains('rain') || 
        mainLower.contains('drizzle') ||
        descLower.contains('rain') ||
        descLower.contains('drizzle')) {
      return WeatherAnimationType.rainy;
    }
    
    if (mainLower.contains('snow') || descLower.contains('snow')) {
      return WeatherAnimationType.snowy;
    }
    
    if (mainLower.contains('thunderstorm') || 
        mainLower.contains('storm') ||
        descLower.contains('thunderstorm') ||
        descLower.contains('storm')) {
      return WeatherAnimationType.stormy;
    }
    
    if (mainLower.contains('fog') || 
        mainLower.contains('mist') ||
        mainLower.contains('haze') ||
        descLower.contains('fog') ||
        descLower.contains('mist') ||
        descLower.contains('haze')) {
      return WeatherAnimationType.foggy;
    }
    
    if (mainLower.contains('cloud') || descLower.contains('cloud')) {
      return WeatherAnimationType.cloudy;
    }
    
    if (mainLower.contains('clear') || 
        mainLower.contains('sun') ||
        descLower.contains('clear') ||
        descLower.contains('sun')) {
      return WeatherAnimationType.sunny;
    }
    
    return WeatherAnimationType.cloudy; // Default
  }
}

enum WeatherAnimationType {
  sunny,
  rainy,
  cloudy,
  snowy,
  stormy,
  foggy,
}

// Sun Animation
class SunAnimation extends StatefulWidget {
  const SunAnimation({super.key});

  @override
  State<SunAnimation> createState() => _SunAnimationState();
}

class _SunAnimationState extends State<SunAnimation>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: AppConstants.sunRotationDuration,
      vsync: this,
    )..repeat();
    
    _pulseController = AnimationController(
      duration: AppConstants.sunPulseDuration,
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: Listenable.merge([_rotationController, _pulseController]),
        builder: (context, child) {
          return CustomPaint(
            painter: OptimizedSunPainter(
              rotation: _rotationController.value * 2 * math.pi,
              pulse: _pulseController.value,
            ),
          );
        },
      ),
    );
  }
}

class OptimizedSunPainter extends CustomPainter {
  final double rotation;
  final double pulse;
  
  // Cache paint objects to avoid recreation
  static final Paint _rayPaint = Paint()
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round;
  
  static final Paint _sunPaint = Paint();

  OptimizedSunPainter({required this.rotation, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.8, size.height * 0.3);
    final sunRadius = 30.0 + (pulse * 5);
    
    // Only update color when needed
    _rayPaint.color = Colors.yellow.withValues(alpha: 0.3 + (pulse * 0.2));

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Optimized ray drawing
    for (int i = 0; i < AppConstants.sunRayCount; i++) {
      final angle = (i * 30) * math.pi / 180;
      final cosAngle = math.cos(angle);
      final sinAngle = math.sin(angle);
      
      final start = Offset(
        cosAngle * (sunRadius + 10),
        sinAngle * (sunRadius + 10),
      );
      final end = Offset(
        cosAngle * (sunRadius + 25),
        sinAngle * (sunRadius + 25),
      );
      canvas.drawLine(start, end, _rayPaint);
    }
    canvas.restore();

    // Sun body
    _sunPaint.shader = RadialGradient(
      colors: [
        Colors.yellow.withValues(alpha: 0.4),
        Colors.orange.withValues(alpha: 0.2),
      ],
    ).createShader(Rect.fromCircle(center: center, radius: sunRadius));

    canvas.drawCircle(center, sunRadius, _sunPaint);
  }

  @override
  bool shouldRepaint(covariant OptimizedSunPainter oldDelegate) {
    // Only repaint when values actually change
    return oldDelegate.rotation != rotation || oldDelegate.pulse != pulse;
  }
}

// Rain Animation
class RainAnimation extends StatefulWidget {
  const RainAnimation({super.key});

  @override
  State<RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<RainAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<RainDrop> rainDrops;

  @override
  void initState() {
    super.initState();
    // 60fps for smooth animation
    _animationController = AnimationController(
      duration: AppConstants.animationFrameDuration,
      vsync: this,
    );
    
    // Optimized particle count
    rainDrops = List.generate(AppConstants.maxRainDrops, (index) => RainDrop());
    
    // Update particles outside of paint method
    _animationController.addListener(_updateParticles);
    _animationController.repeat();
  }

  void _updateParticles() {
    // Move expensive updates out of paint method
    for (final drop in rainDrops) {
      drop.update();
    }
  }

  @override
  void dispose() {
    _animationController.removeListener(_updateParticles);
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return CustomPaint(
            painter: OptimizedRainPainter(rainDrops: rainDrops),
          );
        },
      ),
    );
  }
}

class RainDrop {
  double x;
  double y;
  double speed;
  double length;

  RainDrop()
      : x = math.Random().nextDouble(),
        y = math.Random().nextDouble(),
        speed = 0.01 + math.Random().nextDouble() * 0.02,
        length = 10 + math.Random().nextDouble() * 20;

  void update() {
    y += speed;
    if (y > 1.2) {
      y = -0.2;
      x = math.Random().nextDouble();
    }
  }
}

class OptimizedRainPainter extends CustomPainter {
  final List<RainDrop> rainDrops;
  
  // Cache paint object to avoid recreation
  static final Paint _rainPaint = Paint()
    ..color = Colors.blue.withValues(alpha: 0.3)
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;

  OptimizedRainPainter({required this.rainDrops});

  @override
  void paint(Canvas canvas, Size size) {
    // Particles are already updated in animation listener
    for (final drop in rainDrops) {
      final start = Offset(drop.x * size.width, drop.y * size.height);
      final end = Offset(
        start.dx - 5,
        start.dy + drop.length,
      );
      canvas.drawLine(start, end, _rainPaint);
    }
  }

  @override
  bool shouldRepaint(covariant OptimizedRainPainter oldDelegate) {
    // Always repaint for particle animations, but particles are pre-updated
    return true;
  }
}

// Cloud Animation
class CloudAnimation extends StatefulWidget {
  const CloudAnimation({super.key});

  @override
  State<CloudAnimation> createState() => _CloudAnimationState();
}

class _CloudAnimationState extends State<CloudAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Cloud> clouds;

  @override
  void initState() {
    super.initState();
    // Slower animation for better performance
    _animationController = AnimationController(
      duration: AppConstants.cloudMovementDuration,
      vsync: this,
    )..repeat();
    
    clouds = List.generate(AppConstants.maxClouds, (index) => Cloud(index));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return CustomPaint(
            painter: OptimizedCloudPainter(
              clouds: clouds,
              animation: _animationController.value,
            ),
          );
        },
      ),
    );
  }
}

class Cloud {
  final double baseX;
  final double y;
  final double size;
  final double speed;

  Cloud(int index)
      : baseX = 0.2 + (index * 0.3),
        y = 0.1 + (index * 0.15),
        size = 0.8 + (math.Random().nextDouble() * 0.4),
        speed = 0.1 + (math.Random().nextDouble() * 0.1);
}

class OptimizedCloudPainter extends CustomPainter {
  final List<Cloud> clouds;
  final double animation;
  
  // Cache paint object
  static final Paint _cloudPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.2);

  OptimizedCloudPainter({required this.clouds, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    for (final cloud in clouds) {
      final x = ((cloud.baseX + animation * cloud.speed) % 1.2) * size.width;
      final y = cloud.y * size.height;
      
      _drawCloud(canvas, Offset(x, y), cloud.size * 40, _cloudPaint);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double size, Paint paint) {
    // Optimized cloud drawing
    canvas.drawCircle(center, size, paint);
    canvas.drawCircle(center.translate(-size * 0.5, 0), size * 0.8, paint);
    canvas.drawCircle(center.translate(size * 0.5, 0), size * 0.8, paint);
    canvas.drawCircle(center.translate(0, -size * 0.3), size * 0.6, paint);
    canvas.drawCircle(center.translate(-size * 0.3, -size * 0.2), size * 0.5, paint);
    canvas.drawCircle(center.translate(size * 0.3, -size * 0.2), size * 0.5, paint);
  }

  @override
  bool shouldRepaint(covariant OptimizedCloudPainter oldDelegate) {
    // Only repaint when animation value changes
    return oldDelegate.animation != animation;
  }
}

// Snow Animation
class SnowAnimation extends StatefulWidget {
  const SnowAnimation({super.key});

  @override
  State<SnowAnimation> createState() => _SnowAnimationState();
}

class _SnowAnimationState extends State<SnowAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<SnowFlake> snowFlakes;

  @override
  void initState() {
    super.initState();
    // 60fps for smooth animation
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 16),
      vsync: this,
    );
    
    // Reduced particle count from 30 to 20
    snowFlakes = List.generate(20, (index) => SnowFlake());
    
    _animationController.addListener(_updateParticles);
    _animationController.repeat();
  }

  void _updateParticles() {
    for (final flake in snowFlakes) {
      flake.update();
    }
  }

  @override
  void dispose() {
    _animationController.removeListener(_updateParticles);
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return CustomPaint(
            painter: OptimizedSnowPainter(snowFlakes: snowFlakes),
          );
        },
      ),
    );
  }
}

class SnowFlake {
  double x;
  double y;
  double speed;
  double size;
  double drift;

  SnowFlake()
      : x = math.Random().nextDouble(),
        y = math.Random().nextDouble(),
        speed = 0.005 + math.Random().nextDouble() * 0.01,
        size = 2 + math.Random().nextDouble() * 4,
        drift = (math.Random().nextDouble() - 0.5) * 0.002;

  void update() {
    y += speed;
    x += drift;
    if (y > 1.1) {
      y = -0.1;
      x = math.Random().nextDouble();
    }
    if (x > 1.1) x = -0.1;
    if (x < -0.1) x = 1.1;
  }
}

class OptimizedSnowPainter extends CustomPainter {
  final List<SnowFlake> snowFlakes;
  
  // Cache paint object
  static final Paint _snowPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.8);

  OptimizedSnowPainter({required this.snowFlakes});

  @override
  void paint(Canvas canvas, Size size) {
    // Particles are pre-updated
    for (final flake in snowFlakes) {
      canvas.drawCircle(
        Offset(flake.x * size.width, flake.y * size.height),
        flake.size,
        _snowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant OptimizedSnowPainter oldDelegate) {
    return true; // Always repaint for particle animations
  }
}

// Storm Animation
class StormAnimation extends StatefulWidget {
  const StormAnimation({super.key});

  @override
  State<StormAnimation> createState() => _StormAnimationState();
}

class _StormAnimationState extends State<StormAnimation>
    with TickerProviderStateMixin {
  late AnimationController _rainController;
  late AnimationController _lightningController;
  late List<RainDrop> rainDrops;
  bool showLightning = false;

  @override
  void initState() {
    super.initState();
    // 60fps for rain
    _rainController = AnimationController(
      duration: const Duration(milliseconds: 16),
      vsync: this,
    );
    
    _lightningController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    // Reduced particle count for storm
    rainDrops = List.generate(40, (index) => RainDrop());
    
    _rainController.addListener(_updateParticles);
    _rainController.repeat();
    _triggerLightning();
  }

  void _updateParticles() {
    for (final drop in rainDrops) {
      drop.update();
    }
  }

  void _triggerLightning() {
    Future.delayed(Duration(seconds: 3 + math.Random().nextInt(5)), () {
      if (mounted) {
        setState(() => showLightning = true);
        _lightningController.forward().then((_) {
          _lightningController.reset();
          setState(() => showLightning = false);
          _triggerLightning();
        });
      }
    });
  }

  @override
  void dispose() {
    _rainController.removeListener(_updateParticles);
    _rainController.dispose();
    _lightningController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: Listenable.merge([_rainController, _lightningController]),
        builder: (context, child) {
          return CustomPaint(
            painter: OptimizedStormPainter(
              rainDrops: rainDrops,
              showLightning: showLightning,
              lightningOpacity: _lightningController.value,
            ),
          );
        },
      ),
    );
  }
}

class OptimizedStormPainter extends CustomPainter {
  final List<RainDrop> rainDrops;
  final bool showLightning;
  final double lightningOpacity;
  
  // Cache paint objects
  static final Paint _rainPaint = Paint()
    ..color = Colors.blue.withValues(alpha: 0.5)
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round;
    
  static final Paint _lightningPaint = Paint()
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round;

  OptimizedStormPainter({
    required this.rainDrops,
    required this.showLightning,
    required this.lightningOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw heavy rain (particles are pre-updated)
    for (final drop in rainDrops) {
      final start = Offset(drop.x * size.width, drop.y * size.height);
      final end = Offset(
        start.dx - 8,
        start.dy + drop.length * 1.5,
      );
      canvas.drawLine(start, end, _rainPaint);
    }

    // Draw lightning
    if (showLightning) {
      _lightningPaint.color = Colors.white.withValues(alpha: lightningOpacity * 0.8);

      final path = Path();
      path.moveTo(size.width * 0.3, 0);
      path.lineTo(size.width * 0.35, size.height * 0.3);
      path.lineTo(size.width * 0.25, size.height * 0.3);
      path.lineTo(size.width * 0.3, size.height * 0.6);
      
      canvas.drawPath(path, _lightningPaint);
    }
  }

  @override
  bool shouldRepaint(covariant OptimizedStormPainter oldDelegate) {
    return oldDelegate.showLightning != showLightning ||
           oldDelegate.lightningOpacity != lightningOpacity;
  }
}

// Fog Animation
class FogAnimation extends StatefulWidget {
  const FogAnimation({super.key});

  @override
  State<FogAnimation> createState() => _FogAnimationState();
}

class _FogAnimationState extends State<FogAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return CustomPaint(
            painter: OptimizedFogPainter(animation: _animationController.value),
          );
        },
      ),
    );
  }
}

class OptimizedFogPainter extends CustomPainter {
  final double animation;

  OptimizedFogPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.grey.withValues(alpha: 0.1),
          Colors.grey.withValues(alpha: 0.3 + math.sin(animation * 2 * math.pi) * 0.1),
          Colors.grey.withValues(alpha: 0.2),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // Optimized fog layers
    for (int i = 0; i < AppConstants.fogLayers; i++) {
      final rect = Rect.fromLTWH(
        -size.width * 0.2 + (animation + i * 0.3) % 1.4 * size.width,
        size.height * (0.3 + i * 0.2),
        size.width * 1.4,
        size.height * 0.3,
      );
      canvas.drawOval(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant OptimizedFogPainter oldDelegate) {
    // Only repaint when animation changes significantly
    return (oldDelegate.animation - animation).abs() > 0.01;
  }
}