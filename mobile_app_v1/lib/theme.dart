import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// BagSense v5 "white-first sunset" palette (matches FigCraft v5 white).
class BS {
  // Background / surfaces
  static const Color bgTop = Color(0xFFFFFCF8);
  static const Color bgMid = Color(0xFFFFF8F1);
  static const Color bgLow = Color(0xFFFFF4EB);
  static const Color paper = Color(0xFFFFFCF8);

  // Ink
  static const Color ink = Color(0xFF3A1F0F);
  static const Color ink2 = Color(0xFF8A6A55);
  static const Color inkMuted = Color(0xFFA08B7C);
  static const Color footer = Color(0xFFA98874);

  // Brand
  static const Color kicker = Color(0xFFB36B45);
  static const Color coral = Color(0xFFE64B2E);
  static const Color coralSoft = Color(0xFFF27267);
  static const Color accent = Color(0xFFD2462C);
  static const Color ring = Color(0xFFE8502F);
  static const Color olive = Color(0xFF4F7B3A);
  static const Color alert = Color(0xFFC0361C);

  // Cards / lines
  static const Color card = Color(0xEBFFFFFF);
  static const Color cardSoft = Color(0xE6FFFFFF);
  static const Color line = Color(0xFFF3E2D6);
  static const Color chip = Color(0xFFF7EDE6);
  static const Color chipBorder = Color(0xFFF0DACD);
  static const Color buttonBorder = Color(0xFFF5D8CA);
  static const Color divider = Color(0x124A2A14);
  static const Color navBg = Color(0xF2FFFBF6);
  static const Color navInactive = Color(0xFFA08B7C);

  // Tints
  static const Color greenTint = Color(0xFFE8F0DA);
  static const Color greenInk = Color(0xFF3F6F33);
  static const Color alertTint = Color(0xFFFDE3DA);
  static const Color warnTint = Color(0xFFFDF0D5);
  static const Color peach = Color(0xFFFFE7D8);
  static const Color switchOff = Color(0xFFEADDD4);
  static const Color greyPill = Color(0xFFEFE9E3);
  static const Color greyPillInk = Color(0xFF8A7B6F);

  static const Color shadowWarm = Color(0x1FB06A3A);
  static const Color textOnPrimary = Color(0xFFFFFBF4);
}

/// FigCraft stores colours as RGBA hex (#RRGGBBAA). Keep a helper so the
/// constant values from the design translate without mistakes:
/// `rgba(0xFFE7D5, 0xB3)` -> 0xB3FFE7D5.
Color rgba(int rrggbb, int alpha) => Color((alpha << 24) | (rrggbb & 0xFFFFFF));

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

/// Full-screen gradient with the soft warm FigCraft blob haze.
/// [bottom] is pinned below the safe area (used for the 4-tab nav bar).
class BgScaffold extends StatelessWidget {
  const BgScaffold({super.key, required this.child, this.bottom, this.padTop = true});

  final Widget child;
  final Widget? bottom;
  final bool padTop;

  @override
  Widget build(BuildContext context) {
    final Widget safe = padTop
        ? SafeArea(bottom: false, child: child)
        : MediaQuery.removePadding(context: context, removeTop: true, child: child);
    return Scaffold(
      backgroundColor: BS.bgTop,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[BS.bgTop, BS.bgMid, BS.bgLow],
            stops: <double>[0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _BlobPainter())),
            ),
            Positioned.fill(child: safe),
          ],
        ),
      ),
      bottomNavigationBar: bottom,
    );
  }
}

class _BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 390.0;
    final double sy = size.height / 844.0;

    void oval(double x, double y, double w, double h, int rgb, int alpha, double blur) {
      final Paint p = Paint()
        ..color = rgba(rgb, alpha)
        ..maskFilter = ui.MaskFilter.blur(BlurStyle.normal, blur * 0.42);
      canvas.drawOval(Rect.fromLTWH(x * sx, y * sy, w * sx, h * sy), p);
    }

    // Rotated warm rectangle near the header.
    canvas.save();
    canvas.translate(-49.2 * sx, 77.1 * sy);
    canvas.rotate(32.0 * math.pi / 180.0);
    final Paint rect = Paint()
      ..color = rgba(0xFFE7D4, 0xB3)
      ..maskFilter = const ui.MaskFilter.blur(BlurStyle.normal, 70 * 0.42);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, 620 * sx, 150 * sy), const Radius.circular(60)),
      rect,
    );
    canvas.restore();

    oval(274, -120, 280, 280, 0xFFD5BD, 0xA6, 95); // peach top-right
    oval(144, 30, 240, 240, 0xFFD3DF, 0xA6, 100); // pink top
    oval(-116, 600, 280, 280, 0xFFC7AE, 0xA6, 95); // peach bottom-left
    oval(-36, 760, 220, 220, 0xFFD3DF, 0x99, 85); // pink bottom
    oval(234, 370, 260, 260, 0xFFF2E4, 0xE6, 100); // cream softener
    oval(334, 650, 190, 190, 0xFFE3CC, 0xA6, 90); // peach bottom-right
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Two 4-point sparkles (top-right large, bottom-left small) or the splash
/// variant (big top-left, small right).
class Sparkles extends StatelessWidget {
  const Sparkles({super.key, this.splash = false});

  final bool splash;

  @override
  Widget build(BuildContext context) {
    if (splash) {
      return const Positioned.fill(
        child: IgnorePointer(
          child: Stack(
            children: <Widget>[
              Positioned(left: 58, top: 132, child: _Sparkle(size: 80, opacity: 0.72)),
              Positioned(left: 268, top: 610, child: _Sparkle(size: 42, opacity: 0.6)),
            ],
          ),
        ),
      );
    }
    return const Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: <Widget>[
            Positioned(top: 56, right: 40, child: _Sparkle(size: 22)),
            Positioned(bottom: 96, left: 48, child: _Sparkle(size: 15)),
          ],
        ),
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size, this.opacity = 0.65});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(size: Size.square(size), painter: _SparklePainter()),
    );
  }
}

class _SparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final Path p = Path();
    final double r = s.width / 2;
    const double k = 0.22;
    final Offset c = Offset(r, r);
    p.moveTo(c.dx, 0);
    p.quadraticBezierTo(c.dx + r * k, c.dy - r * k, s.width, c.dy);
    p.quadraticBezierTo(c.dx + r * k, c.dy + r * k, c.dx, s.height);
    p.quadraticBezierTo(c.dx - r * k, c.dy + r * k, 0, c.dy);
    p.quadraticBezierTo(c.dx - r * k, c.dy - r * k, c.dx, 0);
    p.close();
    final Paint paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFFFFE3AE), Color(0xFFFFC3A6), Color(0xFFFF9F8A)],
      ).createShader(Offset.zero & s)
      ..maskFilter = const ui.MaskFilter.blur(BlurStyle.normal, 1.2);
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Soft white glass card used for almost every block in v5.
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
        color: color ?? BS.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? Colors.white, width: 1),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: BS.shadowWarm, blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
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

/// Small uppercase kicker label (already-upcased copy is passed in).
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.color = BS.kicker});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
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

/// Round back chip (38 px) used in every sub-screen title block.
class BackChip extends StatelessWidget {
  const BackChip({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BS.cardSoft,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: BS.shadowWarm, blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(
            width: 38,
            height: 38,
            child: Icon(Icons.arrow_back_rounded, size: 18, color: BS.ink),
          ),
        ),
      ),
    );
  }
}

/// Big display title with subtitle and optional back chip.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.titleSize = 32,
    this.subtitleSize = 13,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final double titleSize;
  final double subtitleSize;

  @override
  Widget build(BuildContext context) {
    final Widget titleText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          style: TextStyle(
            fontFamily: 'SonsieOne',
            fontSize: titleSize,
            height: 1.15,
            color: BS.ink,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: subtitleSize,
              color: BS.ink2,
              letterSpacing: 0.2,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
    if (onBack == null) return titleText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        BackChip(onTap: onBack!),
        const SizedBox(width: 12),
        Expanded(child: titleText),
      ],
    );
  }
}

/// Primary (coral gradient) or secondary (white) pill button.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    this.onTap,
    this.primary = true,
    this.height,
    this.icon,
    this.busy = false,
    this.fontSize,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final double? height;
  final IconData? icon;
  final bool busy;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final double h = height ?? (primary ? 52 : 44);
    final Color fg = primary ? BS.textOnPrimary : BS.accent;
    final Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (busy)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
        if (busy) const SizedBox(width: 10),
        if (icon != null && !busy) ...<Widget>[
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize ?? (primary ? 15 : 13),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: fg,
            ),
          ),
        ),
      ],
    );
    return Opacity(
      opacity: (onTap == null && !busy) ? 0.55 : 1,
      child: Container(
        height: h,
        decoration: BoxDecoration(
          gradient: primary
              ? const LinearGradient(
                  colors: <Color>[BS.coral, BS.coralSoft],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: primary ? null : BS.cardSoft,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: primary ? const Color(0xAAFFFFFF) : BS.buttonBorder,
            width: 1,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(color: BS.shadowWarm, blurRadius: 18, offset: Offset(0, 6)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: busy ? null : onTap,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: content),
          ),
        ),
      ),
    );
  }
}

/// Small rounded status pill (`hadir`, `tiada`, `1 hilang`, ...).
class PillTag extends StatelessWidget {
  const PillTag(
    this.text, {
    super.key,
    this.bg = BS.greenTint,
    this.fg = BS.greenInk,
    this.bold = true,
    this.fontSize = 11,
  });

  /// green = present / complete
  const PillTag.ok(this.text, {super.key})
      : bg = BS.greenTint,
        fg = BS.greenInk,
        bold = true,
        fontSize = 11;

  /// red = missing / error
  const PillTag.alert(this.text, {super.key})
      : bg = BS.alertTint,
        fg = BS.alert,
        bold = true,
        fontSize = 11;

  /// warm = medium / kicker
  const PillTag.warn(this.text, {super.key})
      : bg = BS.warnTint,
        fg = BS.kicker,
        bold = true,
        fontSize = 11;

  /// grey = inactive / missing reading
  const PillTag.grey(this.text, {super.key})
      : bg = BS.greyPill,
        fg = BS.greyPillInk,
        bold = true,
        fontSize = 11;

  /// neutral chip pill
  const PillTag.chip(this.text, {super.key})
      : bg = BS.chip,
        fg = BS.ink2,
        bold = false,
        fontSize = 11;

  final String text;
  final Color bg;
  final Color fg;
  final bool bold;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
          color: fg,
          height: 1.5,
        ),
      ),
    );
  }
}

/// Circular icon badge.
class RoundIcon extends StatelessWidget {
  const RoundIcon({
    super.key,
    required this.icon,
    this.bg = BS.chip,
    this.fg = BS.ink,
    this.size = 36,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xE6FFFFFF), width: 1),
      ),
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}

/// Text glyph badge (e.g. "BT", "GPS", "C") in a filled circle.
class GlyphBadge extends StatelessWidget {
  const GlyphBadge(
    this.text, {
    super.key,
    this.size = 42,
    this.bg = BS.coralSoft,
    this.fg = BS.textOnPrimary,
    this.fontSize = 17.64,
  });

  final String text;
  final double size;
  final Color bg;
  final Color fg;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xE6FFFFFF), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: fg,
          height: 1.2,
        ),
      ),
    );
  }
}

/// Two-tone wordmark "BagSense" — v5 splash uses the ink glyphs with a warm glow.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.fontSize = 34, this.twoTone = false});

  final double fontSize;
  final bool twoTone;

  @override
  Widget build(BuildContext context) {
    if (twoTone) {
      return Text.rich(
        TextSpan(
          style: TextStyle(fontFamily: 'SonsieOne', fontSize: fontSize, height: 1.05),
          children: const <TextSpan>[
            TextSpan(text: 'Bag', style: TextStyle(color: BS.coral)),
            TextSpan(text: 'Sense', style: TextStyle(color: BS.ink)),
          ],
        ),
      );
    }
    return Text(
      'BagSense',
      style: TextStyle(
        fontFamily: 'SonsieOne',
        fontSize: fontSize,
        height: 1.15,
        letterSpacing: 0.5,
        color: BS.ink,
        shadows: const <Shadow>[
          Shadow(color: Color(0x66F27267), blurRadius: 24),
          Shadow(color: Color(0x80F7C6AC), blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
    );
  }
}

/// GPS map panel: soft green-cream gradient + accuracy ring + coral pin.
class MapCard extends StatelessWidget {
  const MapCard({super.key, this.height = 104, this.ring = 88, this.pin = 36});

  final double height;
  final double ring;
  final double pin;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFEAF2E1), Color(0xFFE3EDDC), Color(0xFFF5EDE0)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xCCFFFFFF), width: 1),
      ),
      child: Center(
        child: Container(
          width: ring,
          height: ring,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0x26F27267),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x99E8502F), width: 1),
          ),
          child: Container(
            width: pin,
            height: pin,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[BS.coral, BS.coralSoft],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const <BoxShadow>[
                BoxShadow(color: BS.shadowWarm, blurRadius: 18, offset: Offset(0, 6)),
              ],
            ),
            child: Container(
              width: pin * 0.32,
              height: pin * 0.32,
              decoration: const BoxDecoration(color: BS.textOnPrimary, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }
}

/// The v5 pill switch (40x24, coral when on).
class BSSwitch extends StatelessWidget {
  const BSSwitch({super.key, required this.value, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: Container(
        width: 40,
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 3),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? BS.coralSoft : BS.switchOff,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(color: Color(0x337A4A2A), blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Selectable pill chip (category / pocket / filter rows).
class SelChip extends StatelessWidget {
  const SelChip(
    this.label, {
    super.key,
    this.selected = false,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
    this.fontSize = 12,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: selected ? BS.accent : BS.cardSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? Colors.white : BS.chipBorder, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: selected ? BS.textOnPrimary : BS.ink2,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

/// 1px hairline separator used inside cards.
class Sep extends StatelessWidget {
  const Sep({super.key, this.margin = EdgeInsets.zero});
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      height: 1,
      color: BS.divider,
    );
  }
}

/// Soft alert strip (orange/red).
class AlertCard extends StatelessWidget {
  const AlertCard({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.warning_amber_rounded,
    this.actionHint,
  });

  final String title;
  final String body;
  final IconData icon;
  final String? actionHint;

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
        children: <Widget>[
          RoundIcon(icon: icon, bg: const Color(0xFFF7D2C2), fg: BS.alert, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.alert)),
                const SizedBox(height: 2),
                Text(body, style: const TextStyle(fontSize: 12.5, color: BS.ink2, height: 1.35)),
                if (actionHint != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(actionHint!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.accent)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
