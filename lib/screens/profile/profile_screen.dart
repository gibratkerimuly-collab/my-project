import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/demo_data.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';
import 'settings_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final top = MediaQuery.paddingOf(context).top;

    Widget title(String k) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Text(context.t(k), style: WText.h1.copyWith(fontSize: 26)),
        );

    return Column(children: [
      Container(
        color: WColors.white,
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(20, top + 16, 20, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.t('profile.title'),
              style: WText.h1.copyWith(fontSize: 32)),
          Text(context.t('profile.sub'),
              style: WText.body.copyWith(color: WColors.muted)),
        ]),
      ),
      Expanded(
        child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              WCard(
                radius: 22,
                padding: const EdgeInsets.all(14),
                onTap: () => push(context, const EditProfileScreen()),
                child: Row(children: [
                  _ProfileAvatar(
                      name: s.userName, encodedImage: s.userAvatar, size: 68),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.userName, style: WText.h2),
                          Text(s.userEmail,
                              style: WText.label.copyWith(
                                  color: WColors.muted,
                                  fontWeight: FontWeight.w400)),
                        ]),
                  ),
                  const Icon(Icons.chevron_right),
                ]),
              ),
              title('profile.language'),
              WCard(
                padding: const EdgeInsets.all(8),
                radius: 22,
                child: Column(children: [
                  for (var i = 0; i < kLanguageNames.length; i++)
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => s.setLang(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                            color: s.lang == i
                                ? WColors.ivory
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14)),
                        child: Row(children: [
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(kLanguageNames[i],
                                      style: WText.body.copyWith(fontSize: 18)),
                                  Text(kLanguageCodes[i],
                                      style: WText.label.copyWith(
                                          color: WColors.muted,
                                          fontWeight: FontWeight.w400)),
                                ]),
                          ),
                          s.lang == i
                              ? Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                      color: WColors.deepBlue,
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.check,
                                      size: 18, color: WColors.white))
                              : Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border:
                                          Border.all(color: WColors.deepBlue))),
                        ]),
                      ),
                    ),
                ]),
              ),
              title('profile.currency'),
              WCard(
                padding: EdgeInsets.zero,
                radius: 22,
                child: ListRow(
                  icon: Icons.attach_money,
                  title: AppState.currencyNames[s.currency]!.of(context),
                  subtitle: s.currency,
                  onTap: () => push(context, const CurrencyScreen()),
                ),
              ),
              title('profile.notifications'),
              WCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                radius: 22,
                child: Column(children: [
                  for (final (i, k) in ['trip', 'booking', 'offers'].indexed)
                    ListRow(
                      title: context.t('notif.$k'),
                      divider: i > 0,
                      trailing: Switch(
                          value: s.notifications[k] ?? false,
                          onChanged: (_) => s.toggleNotification(k)),
                      onTap: () => s.toggleNotification(k),
                    ),
                ]),
              ),
              title('profile.help'),
              WCard(
                padding: EdgeInsets.zero,
                radius: 22,
                child: Column(children: [
                  ListRow(
                      icon: Icons.help_outline,
                      title: context.t('profile.helpCenter'),
                      onTap: () => push(context, const HelpCenterScreen())),
                  ListRow(
                      icon: Icons.headset_mic_outlined,
                      title: context.t('profile.support'),
                      divider: true,
                      onTap: () => push(context, const SupportScreen())),
                  ListRow(
                      icon: Icons.group_outlined,
                      title: context.t('profile.buddy'),
                      divider: true,
                      onTap: () =>
                          push(context, const TravelBuddyPrefsScreen())),
                ]),
              ),
              const SizedBox(height: 18),
              OutlinePillButton(context.t('profile.logout'),
                  onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: WColors.white,
                    title: Text(ctx.t('profile.logout'), style: WText.h2),
                    content:
                        Text(ctx.t('profile.logoutConfirm'), style: WText.body),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(ctx.t('common.cancel'))),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(ctx.t('profile.logout'),
                              style: const TextStyle(color: WColors.coral))),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  s.logOut();
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(Routes.login, (_) => false);
                }
              }),
            ]),
      ),
    ]);
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String name;
  final String? encodedImage;
  final double size;
  const _ProfileAvatar(
      {required this.name, required this.encodedImage, required this.size});

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: WColors.sand,
      backgroundImage: encodedImage == null
          ? null
          : MemoryImage(base64Decode(encodedImage!)),
      child: encodedImage != null
          ? null
          : Text(initials.isEmpty ? '?' : initials,
              style: WText.h2
                  .copyWith(fontSize: size * .34, color: WColors.deepBlue)),
    );
  }
}
