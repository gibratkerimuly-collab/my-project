import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';

/// Pill button, 56 px minimum height (Figma: Controls › Buttons).
/// Coral by default ("Book now"), Deep Blue with [dark] ("View itinerary").
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool dark;
  final bool expand;
  final IconData? icon;
  final double height;
  final bool loading;

  const PrimaryButton(this.label,
      {super.key, this.onPressed, this.dark = false, this.expand = true, this.icon, this.height = 56, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final bg = dark ? WColors.deepBlue : WColors.coral;
    return SizedBox(
      width: expand ? double.infinity : null,
      height: height,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: WColors.white,
          disabledBackgroundColor: dark ? WColors.muted : WColors.coralDisabled,
          disabledForegroundColor: WColors.white,
          elevation: 0,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          textStyle: WText.button.copyWith(fontSize: height < 52 ? 16 : 20),
        ),
        child: loading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: WColors.white))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ]),
      ),
    );
  }
}

/// Outlined pill ("Save trip", "+ Add traveler", "Log out").
class OutlinePillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool expand;
  final double height;
  final IconData? icon;
  const OutlinePillButton(this.label, {super.key, this.onPressed, this.expand = true, this.height = 56, this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: expand ? double.infinity : null,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: WColors.deepBlue,
          backgroundColor: WColors.white,
          side: const BorderSide(color: WColors.deepBlue, width: 1.5),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          textStyle: WText.button.copyWith(fontSize: height < 52 ? 16 : 20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

/// Text button with trailing arrow ("See details →", "Reset →").
class ArrowTextButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final double size;
  const ArrowTextButton(this.label, {super.key, this.onPressed, this.color = WColors.deepBlue, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(label, style: WText.h3.copyWith(fontSize: size, fontWeight: FontWeight.w700, color: color))),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward, size: size + 2, color: color),
        ]),
      ),
    );
  }
}

/// Round white icon button used over photos and in headers.
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color background;
  final Color color;
  final bool showDot;
  const CircleIconButton(this.icon,
      {super.key, this.onPressed, this.size = 44, this.background = WColors.white, this.color = WColors.deepBlue, this.showDot = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(alignment: Alignment.center, children: [
            Icon(icon, size: size * 0.48, color: color),
            if (showDot)
              Positioned(
                top: size * 0.2,
                right: size * 0.22,
                child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: WColors.coral, shape: BoxShape.circle)),
              ),
          ]),
        ),
      ),
    );
  }
}
