import 'package:flutter/material.dart';

import '../theme.dart';

/// FigCraft v5 signal bars (5 bars of 26px width, 18..50px high).
class SignalBars extends StatelessWidget {
  const SignalBars({super.key, required this.rssi, this.barWidth = 26, this.gap = 6});

  final int? rssi;
  final double barWidth;
  final double gap;

  static int levelFor(int? rssi) {
    if (rssi == null) return 0;
    if (rssi >= -50) return 4;
    if (rssi >= -60) return 3;
    if (rssi >= -70) return 2;
    return 1;
  }

  static String levelKey(int? rssi) {
    switch (levelFor(rssi)) {
      case 4:
      case 3:
        return 'find.level.near';
      case 2:
        return 'find.level.medium';
      case 1:
        return 'find.level.far';
      default:
        return 'find.level.none';
    }
  }

  @override
  Widget build(BuildContext context) {
    final int filled = levelFor(rssi);
    const List<double> heights = <double>[18, 26, 34, 42, 50];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < heights.length; i++)
          Container(
            width: barWidth,
            height: heights[i],
            margin: EdgeInsets.only(right: i == heights.length - 1 ? 0 : gap),
            decoration: BoxDecoration(
              color: i < filled ? BS.coralSoft : BS.switchOff,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
      ],
    );
  }
}

/// Simple "label ..... value" row used on detail and settings cards.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: BS.kicker),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: valueColor ?? BS.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// White note card with a kicker title and body copy (used on most screens).
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.title,
    required this.body,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 12),
  });

  final String title;
  final String body;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Kicker(title),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5)),
        ],
      ),
    );
  }
}

/// Soft 9px status dot used in pocket rows / device rows.
class Dot extends StatelessWidget {
  const Dot({super.key, this.color = BS.olive, this.size = 9, this.outline = false});

  final Color color;
  final double size;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: outline ? Colors.transparent : color,
        shape: BoxShape.circle,
        border: outline ? Border.all(color: color.withValues(alpha: 0.6), width: 1.2) : null,
      ),
    );
  }
}

/// Coral check bubble used on success screens ("2d", "5h").
class CheckBubble extends StatelessWidget {
  const CheckBubble({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[BS.coral, BS.coralSoft],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xAAFFFFFF), width: 1),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: BS.shadowWarm, blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Icon(Icons.check_rounded, color: Colors.white, size: size * 0.5),
    );
  }
}

/// Step list card used by onboarding (0b, 0d): numbered badges + 2-line rows.
class StepCard extends StatelessWidget {
  const StepCard({super.key, required this.kicker, required this.steps});

  final String kicker;
  final List<List<String>> steps; // [title, subtitle] pairs

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Kicker(kicker),
          const SizedBox(height: 8),
          for (int i = 0; i < steps.length; i++) ...<Widget>[
            if (i > 0) const Sep(margin: EdgeInsets.symmetric(vertical: 8)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                GlyphBadge(
                  '${i + 1}',
                  size: 34,
                  fontSize: 14.28,
                  bg: i == 0 ? BS.coralSoft : BS.peach,
                  fg: i == 0 ? BS.textOnPrimary : BS.ink,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        steps[i][0],
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink, height: 1.35),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        steps[i][1],
                        style: const TextStyle(fontSize: 11, color: BS.kicker, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Rounded text field styled like the FigCraft inputs (fill #FFFDFAF2, border #F1DACB).
class BsField extends StatelessWidget {
  const BsField({
    super.key,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.onChanged,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.sentences,
  });

  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      autofocus: autofocus,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w500, color: BS.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: BS.inkMuted),
        filled: true,
        fillColor: const Color(0xFFFDFAF2),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFF1DACB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFF1DACB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BS.coral, width: 1.4),
        ),
      ),
    );
  }
}
