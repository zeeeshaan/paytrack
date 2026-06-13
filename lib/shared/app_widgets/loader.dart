import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';
import '../../core/responsive/app_responsive.dart';

enum LoaderType {
  circular,
  linear,
  dots,
  pulse,
  wave,
}

class AppLoader extends StatelessWidget {
  final LoaderType type;
  final double? size;
  final Color? color;
  final double strokeWidth;
  final String? label;
  final bool fullScreen;
  final Color? backgroundColor;

  const AppLoader({
    super.key,
    this.type = LoaderType.circular,
    this.size,
    this.color,
    this.strokeWidth = 4,
    this.label,
    this.fullScreen = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final loaderColor = color ?? AppColors.primaryBlue;

    Widget loader = _buildLoader(sizes, loaderColor);

    if (label != null && label!.isNotEmpty) {
      loader = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          loader,
          SizedBox(height: sizes.paddingMedium),
          Text(
            label!,
            style: TextStyle(
              fontSize: sizes.fontSmall,
              color: loaderColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    if (fullScreen) {
      return Container(
        color: backgroundColor ?? Colors.black.withOpacity(0.3),
        child: Center(child: loader),
      );
    }

    return Center(child: loader);
  }

  Widget _buildLoader(ResponsiveSizes sizes, Color color) {
    final loaderSize = size ?? sizes.scale(48, tabletSize: 56);

    switch (type) {
      case LoaderType.circular:
        return SizedBox(
          width: loaderSize,
          height: loaderSize,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(color),
            strokeWidth: strokeWidth,
          ),
        );
      case LoaderType.linear:
        return SizedBox(
          width: loaderSize * 2,
          child: LinearProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: strokeWidth,
          ),
        );
      case LoaderType.dots:
        return _buildDotsLoader(loaderSize, color);
      case LoaderType.pulse:
        return _buildPulseLoader(loaderSize, color);
      case LoaderType.wave:
        return _buildWaveLoader(loaderSize, color);
    }
  }

  Widget _buildDotsLoader(double size, Color color) {
    return SizedBox(
      width: size,
      height: size / 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (index) {
          return _AnimatedDot(color: color, index: index);
        }),
      ),
    );
  }

  Widget _buildPulseLoader(double size, Color color) {
    return SizedBox(
      width: size,
      height: size,
      child: _PulseLoader(color: color),
    );
  }

  Widget _buildWaveLoader(double size, Color color) {
    return SizedBox(
      width: size * 2,
      height: size,
      child: _WaveLoader(color: color),
    );
  }
}

class _AnimatedDot extends StatefulWidget {
  final Color color;
  final int index;

  const _AnimatedDot({
    Key? key,
    required this.color,
    required this.index,
  }) : super(key: key);

  @override
  State<_AnimatedDot> createState() => _AnimatedDotState();
}

class _AnimatedDotState extends State<_AnimatedDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    Future.delayed(Duration(milliseconds: widget.index * 150));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 10,
        height: 10,
        margin: EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _PulseLoader extends StatefulWidget {
  final Color color;

  const _PulseLoader({required this.color});

  @override
  State<_PulseLoader> createState() => _PulseLoaderState();
}

class _PulseLoaderState extends State<_PulseLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _animation,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WaveLoader extends StatefulWidget {
  final Color color;

  const _WaveLoader({required this.color});

  @override
  State<_WaveLoader> createState() => _WaveLoaderState();
}

class _WaveLoaderState extends State<_WaveLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1000),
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final offset = (_controller.value * 5) - index;
            final height = 20 + (20 * (1 - (offset.abs() % 1.0)));
            return Container(
              width: 6,
              height: height,
              margin: EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        );
      },
    );
  }
}

class AppLoadingDialog extends StatelessWidget {
  final String message;
  final bool dismissible;

  const AppLoadingDialog({
    Key? key,
    required this.message,
    this.dismissible = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return WillPopScope(
      onWillPop: () async => dismissible,
      child: Dialog(
        backgroundColor: AppColors.cardBgDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: EdgeInsets.all(sizes.paddingXLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLoader(
                type: LoaderType.circular,
                size: sizes.scale(48, tabletSize: 56),
              ),
              SizedBox(height: sizes.paddingXLarge),
              Text(
                message,
                style: TextStyle(
                  fontSize: sizes.fontMedium,
                  color: AppColors.white,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}