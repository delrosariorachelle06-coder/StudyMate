import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

class StartupSplash extends StatefulWidget {
  const StartupSplash({super.key});

  @override
  State<StartupSplash> createState() => _StartupSplashState();
}

class _StartupSplashState extends State<StartupSplash> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _progressTimer;
  double _progress = 0;
  double _progressBase = 0;

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      setState(() {
        final elapsedSeconds = _stopwatch.elapsedMilliseconds / 1000;
        _progress =
            _progressBase +
            (0.99 - _progressBase) * (1 - math.exp(-elapsedSeconds / 12));
      });
    });
  }

  void _updateProgressFromPointer(double localX, double width) {
    if (width <= 0) return;

    setState(() {
      _progress = (localX / width).clamp(0.0, 0.99);
      _progressBase = _progress;
      _stopwatch
        ..reset()
        ..start();
    });
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final barHeight = (height * 0.005).clamp(4.0, 8.0);
          final percentage = (_progress * 100).round();

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/splash_screen.jpeg',
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
              Positioned(
                left: width * 0.333,
                width: width * 0.334,
                top: height * 0.87,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Loading StudyMate  $percentage%',
                      style: const TextStyle(
                        color: Color(0xFF69799C),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: height * 0.012),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(barHeight),
                      child: LayoutBuilder(
                        builder: (context, barConstraints) {
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (details) => _updateProgressFromPointer(
                              details.localPosition.dx,
                              barConstraints.maxWidth,
                            ),
                            onHorizontalDragUpdate: (details) =>
                                _updateProgressFromPointer(
                                  details.localPosition.dx,
                                  barConstraints.maxWidth,
                                ),
                            child: LinearProgressIndicator(
                              value: _progress,
                              minHeight: barHeight,
                              backgroundColor: const Color(0x33FFFFFF),
                              color: const Color(0xFF3976FF),
                              semanticsLabel: 'Loading StudyMate',
                              semanticsValue: '$percentage%',
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
