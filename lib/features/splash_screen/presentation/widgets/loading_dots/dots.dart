import 'package:flutter/material.dart';
import '../../../../../core/responsive/app_responsive.dart';

class SplashLoadingDots extends StatefulWidget {
  const SplashLoadingDots({Key? key}) : super(key: key);

  @override
  State<SplashLoadingDots> createState() => _SplashLoadingDotsState();
}

class _SplashLoadingDotsState extends State<SplashLoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return _AnimatedDot(
          controller: _controller,
          index: index,
          size: sizes.scale(12, tabletSize: 14),
        );
      }),
    );
  }
}

class _AnimatedDot extends StatelessWidget {
  final AnimationController controller;
  final int index;
  final double size;

  const _AnimatedDot({
    Key? key,
    required this.controller,
    required this.index,
    required this.size,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: Interval(
          index * 0.2,
          0.6 + (index * 0.2),
          curve: Curves.easeInOut,
        ),
      ),
    );

    return Container(
      margin: EdgeInsets.symmetric(horizontal: size * 0.75),
      child: ScaleTransition(
        scale: animation,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Color(0xFF6B7280),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}