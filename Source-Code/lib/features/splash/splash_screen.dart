import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../core/widgets/notifyloop_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _initialGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppTheme.background, Color(0xFFEDEAFF), Color(0xFFFCE8F4)],
  );

  static const _finalGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFFEDEAFF), Color(0xFFFCE8F4), AppTheme.background],
  );

  late final AnimationController _controller;
  late final CurvedAnimation _entrance;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    )..addStatusListener(_handleAnimationStatus);
    _entrance = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.35, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onComplete();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final gradient = LinearGradient.lerp(
          _initialGradient,
          _finalGradient,
          _controller.value,
        )!;

        return DecoratedBox(
          decoration: BoxDecoration(gradient: gradient),
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: _entrance,
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.92,
                        end: 1,
                      ).animate(_entrance),
                      child: const NotifyloopLogo(markSize: 76, fontSize: 34),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeTransition(
                    opacity: _entrance,
                    child: Text(
                      'Bookings, payments & reminders',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.navy.withValues(alpha: 0.72),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: 88,
                    child: LinearProgressIndicator(
                      value: _controller.value,
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(3),
                      backgroundColor: AppTheme.purple.withValues(alpha: 0.12),
                      color: AppTheme.purple,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
