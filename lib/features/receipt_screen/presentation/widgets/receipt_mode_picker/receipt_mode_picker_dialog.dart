import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/receipt_mode/receipt_mode.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';

/// Premium dark picker for business / receipt type.
class ReceiptModePickerDialog extends StatefulWidget {
  const ReceiptModePickerDialog({super.key, this.current});

  final ReceiptMode? current;

  static Future<ReceiptMode?> show(
    BuildContext context, {
    ReceiptMode? current,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<ReceiptMode>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: AppStrings.receiptTypeTitle,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ReceiptModePickerDialog(current: current);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<ReceiptModePickerDialog> createState() =>
      _ReceiptModePickerDialogState();
}

class _ReceiptModePickerDialogState extends State<ReceiptModePickerDialog> {
  ReceiptMode? _pressedMode;
  ReceiptMode? _selectedMode;

  Future<void> _onSelect(ReceiptMode mode) async {
    if (_selectedMode != null) return;

    HapticFeedback.lightImpact();
    setState(() {
      _selectedMode = mode;
      _pressedMode = mode;
    });

    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    Navigator.of(context).pop(mode);
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final horizontal = sizes.paddingLarge;
    final maxWidth = sizes.isPhone ? sizes.screenWidth - horizontal * 2 : 420.0;

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF151B2E),
                        Color(0xFF0B1120),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.22),
                        blurRadius: 40,
                        spreadRadius: -4,
                        offset: const Offset(0, 16),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.55),
                        blurRadius: 32,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      sizes.paddingLarge,
                      sizes.paddingLarge,
                      sizes.paddingLarge,
                      sizes.paddingMedium,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Header(sizes: sizes)
                            .animate()
                            .fadeIn(duration: 380.ms, curve: Curves.easeOut)
                            .slideY(
                              begin: 0.15,
                              end: 0,
                              duration: 420.ms,
                              curve: Curves.easeOutCubic,
                            ),
                        SizedBox(height: sizes.paddingLarge),
                        ...ReceiptMode.values.asMap().entries.map((entry) {
                          final index = entry.key;
                          final mode = entry.value;
                          final isSelected =
                              widget.current == mode || _selectedMode == mode;

                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: sizes.paddingSmall,
                            ),
                            child: _ModeOptionCard(
                              mode: mode,
                              isSelected: isSelected,
                              isPressed: _pressedMode == mode,
                              onTap: () => _onSelect(mode),
                            )
                                .animate()
                                .fadeIn(
                                  delay: (120 + index * 90).ms,
                                  duration: 400.ms,
                                  curve: Curves.easeOut,
                                )
                                .slideY(
                                  begin: 0.2,
                                  end: 0,
                                  delay: (120 + index * 90).ms,
                                  duration: 450.ms,
                                  curve: Curves.easeOutCubic,
                                ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.sizes});

  final ResponsiveSizes sizes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        SizedBox(height: sizes.paddingMedium),
        AppText(
          AppStrings.receiptTypeTitle,
          fontSize: sizes.fontXLarge,
          fontWeight: FontWeight.w800,
          color: AppColors.white,
        ),
        SizedBox(height: sizes.paddingXSmall),
        AppText(
          AppStrings.receiptTypeSubtitle,
          fontSize: sizes.fontSmall,
          color: AppColors.white.withValues(alpha: 0.58),
        ),
      ],
    );
  }
}

class _ModeOptionCard extends StatefulWidget {
  const _ModeOptionCard({
    required this.mode,
    required this.isSelected,
    required this.isPressed,
    required this.onTap,
  });

  final ReceiptMode mode;
  final bool isSelected;
  final bool isPressed;
  final VoidCallback onTap;

  @override
  State<_ModeOptionCard> createState() => _ModeOptionCardState();
}

class _ModeOptionCardState extends State<_ModeOptionCard> {
  bool _isDown = false;

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final active = widget.isSelected || widget.isPressed;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isDown = true),
      onTapUp: (_) => setState(() => _isDown = false),
      onTapCancel: () => setState(() => _isDown = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isDown ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          padding: EdgeInsets.all(sizes.paddingMedium),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: active
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryBlue.withValues(alpha: 0.35),
                      AppColors.primaryBlue.withValues(alpha: 0.12),
                    ],
                  )
                : LinearGradient(
                    colors: [
                      AppColors.white.withValues(alpha: 0.07),
                      AppColors.white.withValues(alpha: 0.04),
                    ],
                  ),
            border: Border.all(
              color: active
                  ? AppColors.primaryBlue.withValues(alpha: 0.65)
                  : AppColors.white.withValues(alpha: 0.1),
              width: active ? 1.5 : 1,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: active
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF2563EB),
                            Color(0xFF1E40AF),
                          ],
                        )
                      : null,
                  color: active
                      ? null
                      : AppColors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.white.withValues(
                      alpha: active ? 0.2 : 0.1,
                    ),
                  ),
                ),
                child: Icon(
                  widget.mode.icon,
                  color: AppColors.white,
                  size: 22,
                ),
              ),
              SizedBox(width: sizes.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      widget.mode.title,
                      fontSize: sizes.fontRegular,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                    SizedBox(height: 4),
                    AppText(
                      widget.mode.description,
                      fontSize: sizes.fontXSmall,
                      color: AppColors.white.withValues(alpha: 0.55),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: active ? 1 : 0,
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.emeraldGreen,
                  size: sizes.fontLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
