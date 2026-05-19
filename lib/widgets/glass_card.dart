import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.onTap,
    this.hover = true,
    this.gradient,
    this.radius = 24,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool hover;
  final Gradient? gradient;
  final double radius;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: .10)
        : Colors.white.withValues(alpha: .74);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..translate(0.0, widget.hover && _hovered ? -6.0 : 0.0)
          ..scale(widget.hover && _hovered ? 1.006 : 1.0),
        decoration: BoxDecoration(
          gradient:
              widget.gradient ??
              LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        Colors.white.withValues(alpha: .085),
                        Colors.white.withValues(alpha: .035),
                      ]
                    : [
                        Colors.white.withValues(alpha: .92),
                        AppColors.blueSoft.withValues(alpha: .36),
                      ],
              ),
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: AppColors.blue.withValues(
                alpha: widget.hover && _hovered ? .18 : .06,
              ),
              blurRadius: widget.hover && _hovered ? 42 : 24,
              offset: const Offset(0, 18),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? .28 : .055),
              blurRadius: widget.hover && _hovered ? 34 : 18,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(widget.radius),
                child: Padding(padding: widget.padding, child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
