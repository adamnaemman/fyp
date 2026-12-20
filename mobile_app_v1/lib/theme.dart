import 'dart:math' as math;

import 'package:flutter/material.dart';

/// BagSense v5 "white-first sunset" palette.
class BS {
  static const Color bgTop = Color(0xFFFFFCF8);
  static const Color bgMid = Color(0xFFFFF8F1);
  static const Color bgLow = Color(0xFFFFF4EB);
  static const Color ink = Color(0xFF3A1F0F);
  static const Color ink2 = Color(0xFF8A6A55);
  static const Color kicker = Color(0xFFB36B45);
  static const Color coral = Color(0xFFE64B2E);
  static const Color coralSoft = Color(0xFFF27267);
  static const Color accent = Color(0xFFD2462C);
  static const Color olive = Color(0xFF4F7B3A);
  static const Color alert = Color(0xFFC0361C);
  static const Color card = Color(0xFFFDFBF8);
  static const Color line = Color(0xFFF3E2D6);
  static const Color chip = Color(0xFFF7EDE6);
  static const Color greenTint = Color(0xFFE8F0DA);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: BS.coral, surface: BS.bgTop),
    scaffoldBackgroundColor: BS.bgTop,
    fontFamily: 'Poppins',
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontFamily: 'Poppins', color: BS.ink, fontSize: 14),
      bodySmall: TextStyle(fontFamily: 'Poppins', color: BS.ink2, fontSize: 12),
    ),
    splashFactory: InkSparkle.splashFactory,
  );
}

/// Full-screen gradient with soft warm blobs, like the FigCraft background.
class BgScaffold extends StatelessWidget {
  const BgScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [BS.bgTop, BS.bgMid, BS.bgLow],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _BlobPainter()),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);
    p.color = const Color(0x33FFD9C2);
    canvas.drawCircle(Offset(size.width * 0.92, size.height * 0.08), size.width * 0.42, p);
    p.color = const Color(0x2EFFC5AE);
    canvas.drawCircle(Offset(size.width * 0.04, size.height * 0.38), size.width * 0.36, p);
    p.color = const Color(0x24FFE3AE);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.72), size.width * 0.38, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Soft glass card used for almost every block in v5.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.radius = 26,
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final Widget box = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? BS.card.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? Colors.white, width: 1),
        boxShadow: const [
          BoxShadow(color: Color(0x1FB06A3A), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    return box;
  }
}

/// Kicker text (small caps label above titles / cards).
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.color = BS.kicker});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        color: color,
      ),
    );
  }
}

/// Big page title with optional subtitle and a back chip.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.large = true,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final Widget titleText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'SonsieOne',
            fontSize: large ? 34 : 24,
            height: 1.1,
            color: BS.ink,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: const TextStyle(fontSize: 13, color: BS.ink2)),
        ],
      ],
    );
    if (onBack == null) return titleText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _BackChip(onTap: onBack!),
        const SizedBox(width: 12),
        Expanded(child: titleText),
      ],
    );
  }
}

class _BackChip extends StatelessWidget {
  const _BackChip({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      radius: 19,
      onTap: onTap,
      child: const SizedBox(
        width: 38,
        height: 38,
        child: Icon(Icons.arrow_back_rounded, size: 20, color: BS.ink),
      ),
    );
  }
}

/// Coral gradient primary button; also secondary (white) variant.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    this.onTap,
    this.primary = true,
    this.height = 52,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final double height;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
        if (busy) const SizedBox(width: 10),
        if (icon != null && !busy) ...[
          Icon(icon, size: 18, color: primary ? const Color(0xFFFFFBF4) : BS.accent),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
              color: primary ? const Color(0xFFFFFBF4) : BS.accent,
            ),
          ),
        ),
      ],
    );
    return Opacity(
      opacity: (onTap == null && !busy) ? 0.6 : 1,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: primary
              ? const LinearGradient(
                  colors: [Color(0xFFE64B2E), Color(0xFFF27267)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: primary ? null : const Color(0xE6FFFFFF),
          borderRadius: BorderRadius.circular(height / 2),
          border: primary ? Border.all(color: const Color(0xAAFFFFFF)) : Border.all(color: const Color(0xFFF5D8CA)),
          boxShadow: const [
            BoxShadow(color: Color(0x1FB06A3A), blurRadius: 18, offset: Offset(0, 6)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(height / 2),
            onTap: busy ? null : onTap,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: content),
          ),
        ),
      ),
    );
  }
}

/// Small rounded chip / badge.
class PillTag extends StatelessWidget {
  const PillTag(this.text, {super.key, this.bg = BS.greenTint, this.fg = BS.olive, this.bold = true});

  final String text;
  final Color bg;
  final Color fg;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: bold ? FontWeight.w600 : FontWeight.w500, color: fg),
      ),
    );
  }
}

/// Circular icon badge for list rows.
class RoundIcon extends StatelessWidget {
  const RoundIcon({super.key, required this.icon, this.bg = BS.chip, this.fg = BS.ink, this.size = 36});

  final IconData icon;
  final Color bg;
  final Color fg;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}

/// Two-tone wordmark "BagSense" (Bag = coral, Sense = ink).
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.fontSize = 34});
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(fontFamily: 'SonsieOne', fontSize: fontSize, height: 1.05),
        children: const [
          TextSpan(text: 'Bag', style: TextStyle(color: BS.coral)),
          TextSpan(text: 'Sense', style: TextStyle(color: BS.ink)),
        ],
      ),
    );
  }
}

/// Small map illustration for the last-seen screens (no map SDK needed).
class MiniMapCard extends StatelessWidget {
  const MiniMapCard({super.key, this.height = 190});
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter())),
            const Center(child: _MapPin()),
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xF2FFFDF9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF2E2D6)),
                ),
                child: const Text('±15 m', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: BS.ink2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: BS.coral,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x55B06A3A), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 26),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF4EBDD));
    // park / field patches
    final Paint park = Paint()..color = const Color(0xFFDDE9C8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.58, size.height * 0.08, size.width * 0.34, size.height * 0.36), const Radius.circular(18)),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.05, size.height * 0.62, size.width * 0.3, size.height * 0.3), const Radius.circular(16)),
      park,
    );
    // water
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.08, size.height * 0.12, size.width * 0.22, size.height * 0.24), const Radius.circular(14)),
      Paint()..color = const Color(0xFFCDE3EE),
    );
    // roads
    final Paint road = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, size.height * 0.48), Offset(size.width, size.height * 0.42), road);
    canvas.drawLine(Offset(size.width * 0.42, 0), Offset(size.width * 0.5, size.height), road);
    canvas.drawLine(Offset(0, size.height * 0.82), Offset(size.width, size.height * 0.88), road);
    final Paint small = Paint()
      ..color = const Color(0xFFFAF6EF)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * 0.68, 0), Offset(size.width * 0.64, size.height * 0.55), small);
    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.3), Offset(size.width * 0.34, size.height * 0.34), small);
    // accuracy ring
    final Paint ring = Paint()
      ..color = const Color(0x33E64B2E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.5), math.min(size.width, size.height) * 0.26, ring);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Orange/red soft alert strip.
class AlertCard extends StatelessWidget {
  const AlertCard({super.key, required this.title, required this.body, this.icon = Icons.warning_amber_rounded});
  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBEBE4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2C9B8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoundIcon(icon: icon, bg: const Color(0xFFF7D2C2), fg: BS.alert, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.alert)),
                const SizedBox(height: 2),
                Text(body, style: const TextStyle(fontSize: 12.5, color: BS.ink2, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
