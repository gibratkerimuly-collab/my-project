import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../providers/app_state.dart';
import '../buttons/buttons.dart';

/// Status-bar height, used so custom app bars reserve the right space.
double statusBarHeight() {
  final views = WidgetsBinding.instance.platformDispatcher.views;
  if (views.isEmpty) return 0;
  final v = views.first;
  return v.padding.top / v.devicePixelRatio;
}

const kScreenPad = EdgeInsets.symmetric(horizontal: 20);
const kCardRadius = 24.0;
const kSoftShadow = [BoxShadow(color: WColors.shadow, blurRadius: 24, offset: Offset(0, 8))];

// ---------------------------------------------------------------------------
// App bar — "‹  Title            icon"
// ---------------------------------------------------------------------------
class WAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final IconData? trailing;
  final VoidCallback? onTrailing;
  final bool showBack;
  final Widget? bottom;
  final double bottomHeight;

  const WAppBar(this.title,
      {super.key, this.trailing, this.onTrailing, this.showBack = true, this.bottom, this.bottomHeight = 0});

  @override
  Size get preferredSize => Size.fromHeight(statusBarHeight() + 64 + bottomHeight);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WColors.white,
      child: SafeArea(
        bottom: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            height: 64,
            child: Row(children: [
              const SizedBox(width: 8),
              if (showBack)
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: WColors.deepBlue),
                  tooltip: context.t('common.back'),
                )
              else
                const SizedBox(width: 12),
              Expanded(
                child: Text(title,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.h2.copyWith(fontWeight: FontWeight.w600)),
              ),
              if (trailing != null)
                IconButton(onPressed: onTrailing, icon: Icon(trailing, color: WColors.deepBlue, size: 26)),
              const SizedBox(width: 8),
            ]),
          ),
          if (bottom != null) SizedBox(height: bottomHeight, child: bottom),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Typography helpers
// ---------------------------------------------------------------------------
class Overline extends StatelessWidget {
  final String text;
  final Color color;
  const Overline(this.text, {super.key, this.color = WColors.deepBlue});
  @override
  Widget build(BuildContext context) => Text(upper(text), style: WText.caption.copyWith(color: color, fontSize: 13));
}

/// Coral overline + H1 + subtitle block used at the top of most screens.
class ScreenIntro extends StatelessWidget {
  final String overline;
  final String title;
  final String? subtitle;
  final bool display;
  final Color overlineColor;
  const ScreenIntro(
      {super.key, required this.overline, required this.title, this.subtitle, this.display = false, this.overlineColor = WColors.coral});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Overline(overline, color: overlineColor),
      const SizedBox(height: 8),
      Text(display ? upper(title) : title, style: display ? WText.display : WText.h1.copyWith(fontSize: 30, height: 1.15)),
      if (subtitle != null) ...[
        const SizedBox(height: 6),
        Text(subtitle!, style: WText.body.copyWith(fontSize: 16)),
      ],
    ]);
  }
}

class SectionHeader extends StatelessWidget {
  final String? overline;
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final bool arrowButton;
  const SectionHeader(
      {super.key, this.overline, required this.title, this.action, this.onAction, this.arrowButton = false});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (overline != null) ...[Overline(overline!), const SizedBox(height: 4)],
          Text(title, style: WText.h2),
        ]),
      ),
      if (arrowButton)
        Material(
          color: WColors.white,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onAction,
            child: const SizedBox(width: 36, height: 36, child: Icon(Icons.arrow_forward, size: 18, color: WColors.deepBlue)),
          ),
        )
      else if (action != null)
        InkWell(
          onTap: onAction,
          child: Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 4),
            child: Text(action!, style: WText.label),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Chips, tags, badges
// ---------------------------------------------------------------------------
class WChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool check;
  final double height;
  const WChip(this.label, {super.key, this.selected = false, this.onTap, this.check = true, this.height = 40});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? WColors.deepBlue : WColors.softGray,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (selected && check) ...[const Icon(Icons.check, size: 18, color: WColors.white), const SizedBox(width: 8)],
            Text(label,
                style: WText.body.copyWith(
                    fontSize: 15, color: selected ? WColors.white : WColors.deepBlue, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

/// Horizontally scrolling chip row.
class ChipRow extends StatelessWidget {
  final List<String> labels;
  final int? selected;
  final ValueChanged<int> onSelect;
  final EdgeInsets padding;
  const ChipRow({super.key, required this.labels, required this.selected, required this.onSelect, this.padding = kScreenPad});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: labels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => WChip(labels[i], selected: selected == i, onTap: () => onSelect(i)),
      ),
    );
  }
}

class TagPill extends StatelessWidget {
  final String text;
  final Color background;
  final Color color;
  final double fontSize;
  final EdgeInsets padding;
  const TagPill(this.text,
      {super.key,
      this.background = WColors.sand,
      this.color = WColors.deepBlue,
      this.fontSize = 13,
      this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7)});

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: WText.label.copyWith(fontSize: fontSize, color: color)),
      );
}

class RatingLabel extends StatelessWidget {
  final double rating;
  final int? reviews;
  final double size;
  const RatingLabel(this.rating, {super.key, this.reviews, this.size = 18});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.star_border_rounded, color: WColors.coral, size: size + 4),
        const SizedBox(width: 4),
        Text(rating.toStringAsFixed(1), style: WText.h3.copyWith(fontSize: size, fontWeight: FontWeight.w700)),
        if (reviews != null) ...[
          const SizedBox(width: 6),
          Text('(${context.plural(reviews!, 'review')})', style: WText.label),
        ],
      ]);
}

// ---------------------------------------------------------------------------
// Containers
// ---------------------------------------------------------------------------
class WCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final VoidCallback? onTap;
  final bool shadow;
  final BoxBorder? border;
  const WCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(20),
      this.radius = 20,
      this.color = WColors.white,
      this.onTap,
      this.shadow = false,
      this.border});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? kSoftShadow : null,
        border: border,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

class Photo extends StatelessWidget {
  final String asset;
  final double? height;
  final double? width;
  final double radius;
  final BorderRadius? borderRadius;
  const Photo(this.asset, {super.key, this.height, this.width, this.radius = 18, this.borderRadius});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(radius),
        child: Image.asset(asset,
            height: height,
            width: width,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(height: height, width: width, color: WColors.sand)),
      );
}

/// White bottom bar that hosts the main call to action.
class BottomBar extends StatelessWidget {
  final Widget child;
  const BottomBar({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        color: WColors.white,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
        child: SafeArea(top: false, child: child),
      );
}

/// "$1,790 USD / per guest      [Book cruise]"
class PriceCtaBar extends StatelessWidget {
  final String price;
  final String caption;
  final String action;
  final VoidCallback? onPressed;
  const PriceCtaBar({super.key, required this.price, required this.caption, required this.action, this.onPressed});
  @override
  Widget build(BuildContext context) => BottomBar(
        child: Row(children: [
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(fit: BoxFit.scaleDown, child: Text(price, style: WText.h2.copyWith(fontSize: 24))),
              Text(caption, style: WText.label.copyWith(fontSize: 14, color: WColors.muted)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: PrimaryButton(action, onPressed: onPressed)),
        ]),
      );
}

// ---------------------------------------------------------------------------
// Step progress (Solo Travel / Checkout)
// ---------------------------------------------------------------------------
class StepProgress extends StatelessWidget {
  final List<String> labels;
  final int current;
  final bool numbered;
  const StepProgress({super.key, required this.labels, required this.current, this.numbered = false});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < labels.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 6,
              decoration: BoxDecoration(
                  color: i <= current ? WColors.coral : WColors.softGray, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (numbered && i < current) ...[
                const Icon(Icons.check, size: 16, color: WColors.deepBlue),
                const SizedBox(width: 4),
              ] else if (numbered) ...[
                Text('0${i + 1} ', style: WText.label.copyWith(fontSize: 14, color: i == current ? WColors.coral : WColors.deepBlue)),
              ],
              Flexible(
                child: Text(labels[i],
                    textAlign: TextAlign.center, maxLines: 2, style: WText.label.copyWith(fontSize: 14)),
              ),
            ]),
          ]),
        ),
      ],
    ]);
  }
}

// ---------------------------------------------------------------------------
// Form fields (16 px corners)
// ---------------------------------------------------------------------------
InputDecoration wInputDecoration(String hint, {Widget? suffix, Widget? prefix}) {
  OutlineInputBorder b(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    hintText: hint,
    hintStyle: WText.body.copyWith(color: WColors.muted, fontSize: 16),
    filled: true,
    fillColor: WColors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    suffixIcon: suffix,
    prefixIcon: prefix,
    enabledBorder: b(WColors.border),
    focusedBorder: b(WColors.deepBlue, 1.2),
    errorBorder: b(WColors.coral),
    focusedErrorBorder: b(WColors.coral, 1.2),
    errorStyle: WText.label.copyWith(color: WColors.deepBlue, fontSize: 12),
    errorMaxLines: 2,
  );
}

class WField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboard;
  final bool obscure;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? formatters;
  final TextCapitalization capitalization;
  final String? initialValue;
  const WField(
      {super.key,
      required this.label,
      required this.hint,
      this.controller,
      this.validator,
      this.keyboard,
      this.obscure = false,
      this.suffix,
      this.onChanged,
      this.formatters,
      this.capitalization = TextCapitalization.none,
      this.initialValue});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: WText.label.copyWith(fontSize: 14)),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        initialValue: initialValue,
        validator: validator,
        keyboardType: keyboard,
        obscureText: obscure,
        onChanged: onChanged,
        inputFormatters: formatters,
        textCapitalization: capitalization,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        style: WText.body.copyWith(fontSize: 16),
        decoration: wInputDecoration(hint, suffix: suffix),
      ),
    ]);
  }
}

/// Read-only field that opens a picker ("16 May 2027 ✓").
class SelectField extends StatelessWidget {
  final String? label;
  final String value;
  final VoidCallback? onTap;
  final bool done;
  final IconData? icon;
  final Color fill;
  const SelectField(
      {super.key, this.label, required this.value, this.onTap, this.done = true, this.icon, this.fill = WColors.white});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      if (label != null) ...[Text(label!, style: WText.label.copyWith(fontSize: 14)), const SizedBox(height: 8)],
      Material(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: fill == WColors.white ? WColors.border : Colors.transparent)),
            child: Row(children: [
              if (icon != null) ...[Icon(icon, size: 20, color: WColors.deepBlue), const SizedBox(width: 10)],
              Expanded(
                child: Text(value,
                    style: WText.body.copyWith(fontSize: 16, color: done ? WColors.deepBlue : WColors.muted)),
              ),
              if (done) const Icon(Icons.check, size: 20, color: WColors.deepBlue),
            ]),
          ),
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Validators
// ---------------------------------------------------------------------------
class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  static String? Function(String?) required(BuildContext c) =>
      (v) => (v == null || v.trim().isEmpty) ? c.t('val.required') : null;

  static String? Function(String?) email(BuildContext c) =>
      (v) => (v == null || !_email.hasMatch(v.trim())) ? c.t('val.email') : null;

  static String? Function(String?) password(BuildContext c) =>
      (v) => (v == null || v.length < 8) ? c.t('val.password') : null;
}

// ---------------------------------------------------------------------------
// Misc
// ---------------------------------------------------------------------------
/// Itinerary row with a sand "DAY 01" badge.
class DayCard extends StatelessWidget {
  final int day;
  final String title;
  final String detail;
  final EdgeInsets padding;
  const DayCard({super.key, required this.day, required this.title, required this.detail, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) {
    return WCard(
      padding: padding,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 52,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: WColors.sand, borderRadius: BorderRadius.circular(10)),
          child: Column(children: [
            Text(context.t('common.day'), style: WText.caption.copyWith(fontSize: 11)),
            Text(day.toString().padLeft(2, '0'), style: WText.h2.copyWith(fontSize: 20)),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: WText.h3.copyWith(fontSize: 19)),
            const SizedBox(height: 4),
            Text(detail, style: WText.label.copyWith(fontSize: 14, fontWeight: FontWeight.w400)),
          ]),
        ),
      ]),
    );
  }
}

class HeartButton extends StatelessWidget {
  final String favId;
  final double size;
  const HeartButton(this.favId, {super.key, this.size = 40});
  @override
  Widget build(BuildContext context) {
    final fav = context.select<AppState, bool>((s) => s.isFav(favId));
    return CircleIconButton(
      fav ? Icons.favorite : Icons.favorite_border,
      size: size,
      color: fav ? WColors.coral : WColors.deepBlue,
      onPressed: () => context.read<AppState>().toggleFav(favId),
    );
  }
}

/// Quantity stepper (− 1 +).
class QtyStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  const QtyStepper({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 9});

  Widget _btn(IconData i, bool enabled, VoidCallback f) => Material(
        color: enabled ? WColors.white : WColors.softGray,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? f : null,
          child: SizedBox(width: 40, height: 40, child: Icon(i, size: 20, color: enabled ? WColors.deepBlue : WColors.muted)),
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: WColors.ivory, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _btn(Icons.remove, value > min, () => onChanged(value - 1)),
          SizedBox(width: 36, child: Text('$value', textAlign: TextAlign.center, style: WText.h3)),
          _btn(Icons.add, value < max, () => onChanged(value + 1)),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  const EmptyState({super.key, required this.icon, required this.title, this.body});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: WColors.sand, shape: BoxShape.circle),
            child: Icon(icon, color: WColors.deepBlue, size: 30),
          ),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: WText.h3),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(body!, textAlign: TextAlign.center, style: WText.bodyMuted),
          ],
        ]),
      );
}

/// Row inside a white grouped list (settings, tickets, documents).
class ListRow extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool divider;
  const ListRow({super.key, this.icon, required this.title, this.subtitle, this.trailing, this.onTap, this.divider = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: divider ? const BoxDecoration(border: Border(top: BorderSide(color: WColors.softGray))) : null,
        child: Row(children: [
          if (icon != null) ...[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: WColors.ivory, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: WColors.deepBlue),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: WText.body.copyWith(fontSize: 17)),
              if (subtitle != null) Text(subtitle!, style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
            ]),
          ),
          trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: WColors.deepBlue) : const SizedBox()),
        ]),
      ),
    );
  }
}

void showDemoSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
