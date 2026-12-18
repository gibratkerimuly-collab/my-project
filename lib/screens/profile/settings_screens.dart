import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';

// ---------------------------------------------------------------------------
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _photoChannel = MethodChannel('wayfa/profile_photo');
  final _form = GlobalKey<FormState>();
  late final _name =
      TextEditingController(text: context.read<AppState>().userName);
  late final _email =
      TextEditingController(text: context.read<AppState>().userEmail);
  late final _phone =
      TextEditingController(text: context.read<AppState>().userPhone);
  bool _pickingAvatar = false;

  Future<void> _pickAvatar() async {
    setState(() => _pickingAvatar = true);
    try {
      final bytes = await _photoChannel.invokeMethod<Uint8List>('pickImage');
      if (bytes != null && mounted)
        context.read<AppState>().updateAvatar(base64Encode(bytes));
    } on PlatformException {
      if (mounted) showDemoSnack(context, context.t('profile.photoError'));
    } finally {
      if (mounted) setState(() => _pickingAvatar = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WAppBar(context.t('profile.edit')),
      bottomNavigationBar: BottomBar(
        child: PrimaryButton(context.t('common.save'), onPressed: () {
          if (!_form.currentState!.validate()) return;
          context.read<AppState>().updateProfile(
              _name.text.trim(), _email.text.trim(), _phone.text.trim());
          showDemoSnack(context, context.t('profile.saved'));
          Navigator.pop(context);
        }),
      ),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Center(
            child: Column(children: [
              GestureDetector(
                onTap: _pickingAvatar ? null : _pickAvatar,
                child: Stack(alignment: Alignment.bottomRight, children: [
                  _EditableAvatar(
                      name: _name.text,
                      encodedImage: context.watch<AppState>().userAvatar),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                        color: WColors.coral, shape: BoxShape.circle),
                    child: _pickingAvatar
                        ? const Padding(
                            padding: EdgeInsets.all(8),
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.camera_alt_outlined,
                            size: 18, color: Colors.white),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _pickingAvatar ? null : _pickAvatar,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(context.t('profile.choosePhoto')),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          WField(
              label: context.t('field.fullName'),
              hint: context.t('field.fullNameHint'),
              controller: _name,
              validator: Validators.required(context),
              capitalization: TextCapitalization.words),
          const SizedBox(height: 16),
          WField(
              label: context.t('field.email'),
              hint: 'name@example.com',
              controller: _email,
              keyboard: TextInputType.emailAddress,
              validator: Validators.email(context)),
          const SizedBox(height: 16),
          WField(
              label: context.t('checkout.phone'),
              hint: '+7 701 000 00 00',
              controller: _phone,
              keyboard: TextInputType.phone),
        ]),
      ),
    );
  }
}

class _EditableAvatar extends StatelessWidget {
  final String name;
  final String? encodedImage;
  const _EditableAvatar({required this.name, required this.encodedImage});

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final image = encodedImage;
    return CircleAvatar(
      radius: 54,
      backgroundColor: WColors.sand,
      backgroundImage: image == null ? null : MemoryImage(base64Decode(image)),
      child: image == null
          ? Text(initials.isEmpty ? '?' : initials,
              style: WText.h1.copyWith(color: WColors.deepBlue))
          : null,
    );
  }
}

// ---------------------------------------------------------------------------
class CurrencyScreen extends StatelessWidget {
  const CurrencyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: WAppBar(context.t('profile.currency')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        WCard(
          padding: EdgeInsets.zero,
          radius: 22,
          child: Column(children: [
            for (final (i, c) in AppState.rates.keys.indexed)
              ListRow(
                title: AppState.currencyNames[c]!.of(context),
                subtitle: c,
                divider: i > 0,
                trailing: s.currency == c
                    ? const Icon(Icons.check_circle, color: WColors.deepBlue)
                    : const Icon(Icons.circle_outlined,
                        color: WColors.deepBlue),
                onTap: () => s.setCurrency(c),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        Text(context.t('currency.note'),
            style: WText.label
                .copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
/// Notification inbox (bell on Home) with a link to notification settings.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final items = [
      (Icons.flight_takeoff, 'notif.m1', 'notif.m1b', 'trip'),
      (Icons.check_circle_outline, 'notif.m2', 'notif.m2b', 'booking'),
      (Icons.local_offer_outlined, 'notif.m3', 'notif.m3b', 'offers'),
    ];
    return Scaffold(
      appBar: WAppBar(context.t('profile.notifications')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        for (final it in items.where((e) => s.notifications[e.$4] ?? false))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: WCard(
              radius: 18,
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: WColors.sand,
                        borderRadius: BorderRadius.circular(12)),
                    child: Icon(it.$1)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t(it.$2), style: WText.h3),
                        const SizedBox(height: 2),
                        Text(context.t(it.$3),
                            style: WText.label
                                .copyWith(fontWeight: FontWeight.w400)),
                      ]),
                ),
              ]),
            ),
          ),
        if (!items.any((e) => s.notifications[e.$4] ?? false))
          EmptyState(
              icon: Icons.notifications_off_outlined,
              title: context.t('notif.none')),
        const SizedBox(height: 10),
        Text(context.t('profile.notifications'), style: WText.h2),
        const SizedBox(height: 10),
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
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});
  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final _q = TextEditingController();
  int? _open;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = List.generate(5, (i) => i);
    final q = _q.text.trim().toLowerCase();
    final list = all
        .where((i) =>
            q.isEmpty ||
            context.t('help.q$i').toLowerCase().contains(q) ||
            context.t('help.a$i').toLowerCase().contains(q))
        .toList();
    return Scaffold(
      appBar: WAppBar(context.t('profile.helpCenter'),
          trailing: Icons.help_outline),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        TextField(
          controller: _q,
          onChanged: (_) => setState(() {}),
          decoration: wInputDecoration(context.t('help.search'),
              prefix: const Icon(Icons.search)),
        ),
        const SizedBox(height: 16),
        if (list.isEmpty)
          EmptyState(icon: Icons.search_off, title: context.t('search.none')),
        for (final i in list)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
                color: WColors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => setState(() => _open = _open == i ? null : i),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Expanded(
                        child: Text(context.t('help.q$i'),
                            style: WText.h3.copyWith(fontSize: 16))),
                    Icon(_open == i ? Icons.remove : Icons.add),
                  ]),
                ),
              ),
              if (_open == i)
                Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(context.t('help.a$i'), style: WText.body))),
            ]),
          ),
        const SizedBox(height: 10),
        OutlinePillButton(context.t('profile.support'),
            icon: Icons.headset_mic_outlined,
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SupportScreen()))),
      ]),
    );
  }
}

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _msg = TextEditingController();

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WAppBar(context.t('profile.support'),
          trailing: Icons.headset_mic_outlined),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(context.t('support.sub'),
            style: WText.body.copyWith(fontSize: 17)),
        const SizedBox(height: 16),
        WCard(
          padding: EdgeInsets.zero,
          radius: 22,
          child: Column(children: [
            ListRow(
                icon: Icons.mail_outline,
                title: 'support@wayfa.example',
                subtitle: context.t('support.email')),
            ListRow(
                icon: Icons.phone_outlined,
                title: '+7 700 000 00 00',
                subtitle: context.t('support.hours'),
                divider: true),
          ]),
        ),
        const SizedBox(height: 16),
        TextField(
            controller: _msg,
            minLines: 4,
            maxLines: 6,
            decoration: wInputDecoration(context.t('support.hint'))),
        const SizedBox(height: 14),
        PrimaryButton(context.t('support.send'), onPressed: () {
          if (_msg.text.trim().isEmpty) {
            showDemoSnack(context, context.t('val.required'));
            return;
          }
          showDemoSnack(context, context.t('support.sent'));
          Navigator.pop(context);
        }),
      ]),
    );
  }
}

class TravelBuddyPrefsScreen extends StatelessWidget {
  const TravelBuddyPrefsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar:
          WAppBar(context.t('profile.buddy'), trailing: Icons.group_outlined),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(context.t('buddy.sub'), style: WText.body.copyWith(fontSize: 17)),
        const SizedBox(height: 16),
        WCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          radius: 22,
          child: Column(children: [
            for (final (i, k) in ['match', 'sameGender', 'shareRoom'].indexed)
              ListRow(
                title: context.t('buddy.$k'),
                subtitle: context.t('buddy.$k.sub'),
                divider: i > 0,
                trailing: Switch(
                    value: s.buddyPrefs[k] ?? false,
                    onChanged: (_) => s.toggleBuddyPref(k)),
                onTap: () => s.toggleBuddyPref(k),
              ),
          ]),
        ),
      ]),
    );
  }
}
