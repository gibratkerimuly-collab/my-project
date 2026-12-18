import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../common/common.dart';

/// Travel card — Figma "Travel cards" (24 px outer corners, soft elevation).
class TravelCard extends StatelessWidget {
  final String image;
  final String overline;
  final String title;
  final String? subtitle;
  final String? footerLabel;
  final String? price;
  final Widget? footer;
  final String? badge;
  final bool badgeDark;
  final Widget? topRight;
  final double imageHeight;
  final double? width;
  final VoidCallback? onTap;
  final Widget? below;

  const TravelCard({
    super.key,
    required this.image,
    required this.overline,
    required this.title,
    this.subtitle,
    this.footerLabel,
    this.price,
    this.footer,
    this.badge,
    this.badgeDark = false,
    this.topRight,
    this.imageHeight = 180,
    this.width,
    this.onTap,
    this.below,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(color: WColors.white, borderRadius: BorderRadius.circular(kCardRadius), boxShadow: kSoftShadow),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(kCardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Stack(children: [
                Photo(image, height: imageHeight, width: double.infinity),
                if (badge != null)
                  Positioned(
                    left: 12,
                    top: 12,
                    child: TagPill(badge!,
                        background: badgeDark ? WColors.deepBlue : WColors.sand, color: badgeDark ? WColors.white : WColors.deepBlue),
                  ),
                if (topRight != null) Positioned(right: 10, top: 10, child: topRight!),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Overline(overline),
                  const SizedBox(height: 4),
                  Text(title, style: WText.h2.copyWith(fontSize: 22)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: WText.body.copyWith(fontSize: 15)),
                  ],
                ]),
              ),
              if (footer != null || price != null) ...[
                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: WColors.softGray)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                  child: footer ??
                      Row(children: [
                        Expanded(child: Text(footerLabel ?? '', style: WText.label)),
                        Text(price!, style: WText.price.copyWith(fontSize: 24)),
                      ]),
                ),
              ],
              if (below != null) below!,
            ]),
          ),
        ),
      ),
    );
  }
}

/// Full-bleed photo tile with Deep Blue scrim: "TOKYO / Japan".
class PhotoTile extends StatelessWidget {
  final String image;
  final String overline;
  final String title;
  final String? tag;
  final double height;
  final double? width;
  final VoidCallback? onTap;
  const PhotoTile(
      {super.key, required this.image, required this.overline, required this.title, this.tag, this.height = 200, this.width, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: WColors.sand,
          child: InkWell(
            onTap: onTap,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(image, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [WColors.scrimTop, WColors.scrimMid, WColors.scrimBottom],
                      stops: [0.35, 0.6, 1]),
                ),
              ),
              if (tag != null) Positioned(left: 14, top: 14, child: TagPill(tag!)),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(overline.toUpperCase(), style: WText.caption.copyWith(color: WColors.white, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: WText.h2.copyWith(color: WColors.white, fontSize: 24)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// "Trending destinations" card: photo + heart, name, country, rating.
class TrendingCard extends StatelessWidget {
  final String image;
  final String name;
  final String country;
  final double rating;
  final Widget heart;
  final VoidCallback? onTap;
  final double width;
  const TrendingCard(
      {super.key, required this.image, required this.name, required this.country, required this.rating, required this.heart, this.onTap, this.width = 260});

  @override
  Widget build(BuildContext context) {
    return WCard(
      onTap: onTap,
      radius: 22,
      padding: const EdgeInsets.all(10),
      shadow: true,
      child: SizedBox(
        width: width,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            Photo(image, height: 130, width: double.infinity, radius: 16),
            Positioned(right: 8, top: 8, child: heart),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.h3.copyWith(fontSize: 19)),
                Text(country, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label),
              ]),
            ),
            RatingLabel(rating),
          ]),
        ]),
      ),
    );
  }
}
