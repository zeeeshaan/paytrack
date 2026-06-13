import 'package:flutter/material.dart';
import '../../../../../core/responsive/app_responsive.dart';

class SplashTagline extends StatefulWidget {
  final String _tagline;

  const SplashTagline({
    Key? key,
    required String tagline,
  })  : _tagline = tagline,
        super(key: key);

  String get tagline => _tagline;

  @override
  State<SplashTagline> createState() => _SplashTaglineState();
}

class _SplashTaglineState extends State<SplashTagline>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Text(
          widget.tagline,
          style: TextStyle(
            fontSize: sizes.scale(14, tabletSize: 18),
            fontWeight: FontWeight.w400,
            color: Color(0xFF9CA3AF),
            letterSpacing: 2.5,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}