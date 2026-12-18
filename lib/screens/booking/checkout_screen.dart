import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';
import 'confirmation_screen.dart';

/// Checkout: 01 Traveler → 02 Summary → 03 Payment.
///
/// Demo only: card fields are validated for format and then discarded. Card
/// data is never stored, logged or sent anywhere.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0;
  final _travelerForm = GlobalKey<FormState>();
  final _payForm = GlobalKey<FormState>();
  final List<Traveler> _travelers = [Traveler()];
  final _promo = TextEditingController();
  String? _promoError;
  String _wallet = 'apple'; // apple | google | card
  bool _paying = false;

  // Card controllers live only while the screen is open.
  final _cardName = TextEditingController();
  final _cardNumber = TextEditingController();
  final _cardExp = TextEditingController();
  final _cardCvc = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    final d = s.draft;
    if (d != null && d.travelers > 1) {
      _travelers
        ..clear()
        ..addAll(List.generate(d.travelers, (_) => Traveler()));
    }
    _travelers.first
      ..email = s.userEmail
      ..phone = s.userPhone;
    _promo.text = d?.promo ?? '';
  }

  @override
  void dispose() {
    _promo.dispose();
    _cardName.dispose();
    _cardNumber.dispose();
    _cardExp.dispose();
    _cardCvc.dispose();
    super.dispose();
  }

  String? _dobValidator(String? v) {
    final m = RegExp(r'^(\d{2})\s*/\s*(\d{2})\s*/\s*(\d{4})$').firstMatch((v ?? '').trim());
    if (m == null) return context.t('val.dob');
    final d = int.parse(m.group(1)!), mo = int.parse(m.group(2)!), y = int.parse(m.group(3)!);
    final dt = DateTime(y, mo, d);
    if (dt.day != d || dt.month != mo || y < 1900 || dt.isAfter(DateTime.now())) return context.t('val.dob');
    return null;
  }

  void _next() {
    final s = context.read<AppState>();
    if (_step == 0) {
      if (!_travelerForm.currentState!.validate()) return;
      s.setDraftTravelers(_travelers.length);
      setState(() => _step = 1);
    } else if (_step == 1) {
      setState(() => _step = 2);
    } else {
      _pay();
    }
  }

  Future<void> _pay() async {
    if (_wallet == 'card' && !_payForm.currentState!.validate()) return;
    setState(() => _paying = true);
    await Future.delayed(const Duration(milliseconds: 1400)); // simulated processing
    if (!mounted) return;
    final b = context.read<AppState>().confirmBooking();
    _cardNumber.clear();
    _cardCvc.clear();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ConfirmationScreen(booking: b)));
  }

  void _back() {
    if (_step == 0) {
      Navigator.pop(context);
    } else {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final d = s.draft;
    if (d == null) return Scaffold(appBar: WAppBar(context.t('checkout.title')), body: EmptyState(icon: Icons.luggage_outlined, title: context.t('checkout.empty')));

    final labels = [context.t('checkout.traveler'), context.t('checkout.summary'), context.t('checkout.payment')];
    final ctaKeys = ['checkout.toSummary', 'checkout.toPayment', ''];

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: _CheckoutBar(title: context.t('checkout.title'), step: _step, labels: labels, onBack: _back),
        bottomNavigationBar: BottomBar(
          child: PrimaryButton(
            _step == 2 ? context.tp('checkout.pay', {'t': s.money(d.total, code: true)}) : context.t(ctaKeys[_step]),
            loading: _paying,
            onPressed: _next,
          ),
        ),
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
          Overline('${context.t('solo.stepWord')} 0${_step + 1} / 03', color: WColors.coral),
          const SizedBox(height: 8),
          Text(context.t(['checkout.travelerInfo', 'checkout.bookingSummary', 'checkout.payment'][_step]), style: WText.h1.copyWith(fontSize: 32)),
          const SizedBox(height: 6),
          Text(context.t(['checkout.travelerSub', 'checkout.summarySub', 'checkout.paymentSub'][_step]), style: WText.body.copyWith(fontSize: 17)),
          const SizedBox(height: 18),
          if (_step == 0) _travelerStep(),
          if (_step == 1) _summaryStep(s, d),
          if (_step == 2) _paymentStep(),
        ]),
      ),
    );
  }

  // --- Step 1 ---------------------------------------------------------------
  Widget _travelerStep() {
    return Column(children: [
      Form(
        key: _travelerForm,
        child: Column(children: [
          for (var i = 0; i < _travelers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: WCard(
                radius: 24,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('${context.t('checkout.travelerN')} ${i + 1}', style: WText.h2)),
                    if (_travelers.length > 1)
                      IconButton(onPressed: () => setState(() => _travelers.removeAt(i)), icon: const Icon(Icons.close), tooltip: context.t('common.remove')),
                  ]),
                  const SizedBox(height: 8),
                  WField(
                    key: ValueKey('n$i${_travelers.length}'),
                    label: context.t('field.fullName'),
                    hint: context.t('checkout.asPassport'),
                    initialValue: _travelers[i].name,
                    capitalization: TextCapitalization.words,
                    onChanged: (v) => _travelers[i].name = v,
                    validator: Validators.required(context),
                  ),
                  const SizedBox(height: 14),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: WField(
                        key: ValueKey('p$i${_travelers.length}'),
                        label: context.t('checkout.passport'),
                        hint: 'A1234567',
                        initialValue: _travelers[i].passport,
                        capitalization: TextCapitalization.characters,
                        formatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')), LengthLimitingTextInputFormatter(9)],
                        onChanged: (v) => _travelers[i].passport = v,
                        validator: (v) => (v == null || v.trim().length < 6) ? context.t('val.passport') : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: WField(
                        key: ValueKey('b$i${_travelers.length}'),
                        label: context.t('checkout.dob'),
                        hint: 'DD / MM / YYYY',
                        initialValue: _travelers[i].dob,
                        keyboard: TextInputType.number,
                        formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9/ ]')), LengthLimitingTextInputFormatter(14)],
                        onChanged: (v) => _travelers[i].dob = v,
                        validator: _dobValidator,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  WField(
                    key: ValueKey('e$i${_travelers.length}'),
                    label: context.t('field.email'),
                    hint: 'name@example.com',
                    initialValue: _travelers[i].email,
                    keyboard: TextInputType.emailAddress,
                    onChanged: (v) => _travelers[i].email = v,
                    validator: Validators.email(context),
                  ),
                  const SizedBox(height: 14),
                  WField(
                    key: ValueKey('t$i${_travelers.length}'),
                    label: context.t('checkout.phone'),
                    hint: '+1 (555) 000-0000',
                    initialValue: _travelers[i].phone,
                    keyboard: TextInputType.phone,
                    formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+()\- ]'))],
                    onChanged: (v) => _travelers[i].phone = v,
                    validator: (v) => (v == null || v.replaceAll(RegExp(r'\D'), '').length < 7) ? context.t('val.phone') : null,
                  ),
                ]),
              ),
            ),
        ]),
      ),
      if (_travelers.length < 6) OutlinePillButton('+ ${context.t('checkout.addTraveler')}', onPressed: () => setState(() => _travelers.add(Traveler()))),
    ]);
  }

  // --- Step 2 ---------------------------------------------------------------
  Widget _summaryStep(AppState s, BookingDraft d) {
    final n = d.travelers;
    Widget row(String label, String value, {bool bold = false, Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Expanded(child: Text(label, style: WText.body.copyWith(fontSize: 17, fontWeight: bold ? FontWeight.w700 : FontWeight.w400))),
            Text(value, style: WText.body.copyWith(fontSize: bold ? 24 : 17, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: color ?? WColors.deepBlue)),
          ]),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      WCard(
        radius: 22,
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Photo(d.image, width: 76, height: 76, radius: 16),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Overline(d.kind.of(context), color: WColors.coral),
              const SizedBox(height: 2),
              Text(d.title.of(context), style: WText.h3.copyWith(fontSize: 20)),
              Text('${fmtRange(context, d.start, d.end)} · ${context.plural(n, 'traveler')}', style: WText.label.copyWith(fontWeight: FontWeight.w400)),
            ]),
          ),
        ]),
      ),
      if (d.tourId != null) ...[
        const SizedBox(height: 12),
        WCard(
          radius: 18,
          child: Row(children: [
            const Icon(Icons.flight_outlined),
            const SizedBox(width: 12),
            Expanded(child: Text('${context.t('checkout.includeFlights')} (${s.money(640)})', style: WText.body.copyWith(fontSize: 16))),
            Switch(
              value: d.hasFlight,
              onChanged: (v) {
                d.hasFlight = v;
                d.flights = v ? 640 : 0;
                if (d.promo == 'WAYFA10') d.discount = (d.subtotal * 0.1).round();
                setState(() {});
              },
            ),
          ]),
        ),
      ],
      const SizedBox(height: 12),
      WCard(
        radius: 22,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.t('checkout.breakdown'), style: WText.h2),
          const SizedBox(height: 6),
          row(context.t(d.tourId != null ? 'checkout.tour' : 'checkout.booking'), s.money(d.base * n)),
          if (d.flights > 0) row(context.t('checkout.flights'), s.money(d.flights * n)),
          if (d.taxes > 0) row(context.t('checkout.taxes'), s.money(d.taxes * n)),
          if (d.discount > 0) row(context.t('checkout.discount'), '−${s.money(d.discount)}'),
          const Divider(height: 22, color: WColors.softGray),
          row('${context.t('checkout.total')} (${s.currency})', s.money(d.total), bold: true, color: WColors.coral),
        ]),
      ),
      const SizedBox(height: 18),
      Text(context.t('checkout.promo'), style: WText.label.copyWith(fontSize: 14)),
      const SizedBox(height: 8),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: TextField(
            controller: _promo,
            textCapitalization: TextCapitalization.characters,
            style: WText.body.copyWith(fontSize: 16),
            decoration: wInputDecoration('BLOOM100', suffix: d.promo != null ? const Icon(Icons.check, color: WColors.deepBlue) : null)
                .copyWith(errorText: _promoError),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 56,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: WColors.white,
              foregroundColor: WColors.deepBlue,
              side: const BorderSide(color: WColors.deepBlue, width: 1.5),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 26),
              textStyle: WText.button,
            ),
            onPressed: () {
              final ok = s.applyPromo(_promo.text);
              setState(() => _promoError = ok ? null : context.t('checkout.promoInvalid'));
              if (ok) showDemoSnack(context, context.t('checkout.promoApplied'));
            },
            child: Text(context.t('checkout.apply')),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      Text(context.t('checkout.promoHint'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
    ]);
  }

  // --- Step 3 ---------------------------------------------------------------
  Widget _paymentStep() {
    Widget method(String id, String label) {
      final sel = _wallet == id;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _wallet = id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 56,
            decoration: BoxDecoration(color: sel ? WColors.deepBlue : WColors.white, borderRadius: BorderRadius.circular(16)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(id == 'apple' ? Icons.apple : (id == 'google' ? Icons.account_balance_wallet_outlined : Icons.credit_card), color: sel ? WColors.white : WColors.deepBlue),
              const SizedBox(width: 8),
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label.copyWith(fontSize: 16, color: sel ? WColors.white : WColors.deepBlue))),
            ]),
          ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        method('apple', 'Apple Pay'),
        const SizedBox(width: 10),
        method('google', 'Google Pay'),
        const SizedBox(width: 10),
        method('card', context.t('checkout.cardShort')),
      ]),
      const SizedBox(height: 14),
      if (_wallet == 'card')
        WCard(
          radius: 24,
          child: Form(
            key: _payForm,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.t('checkout.payByCard'), style: WText.h2),
              const SizedBox(height: 12),
              WField(label: context.t('checkout.nameOnCard'), hint: context.t('field.fullNameShort'), controller: _cardName, capitalization: TextCapitalization.words, validator: Validators.required(context)),
              const SizedBox(height: 14),
              WField(
                label: context.t('checkout.cardNumber'),
                hint: '1234 5678 9012 3456',
                controller: _cardNumber,
                keyboard: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16), _GroupFormatter()],
                validator: (v) => (v == null || v.replaceAll(' ', '').length != 16) ? context.t('val.card') : null,
              ),
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: WField(
                    label: context.t('checkout.expiry'),
                    hint: 'MM / YY',
                    controller: _cardExp,
                    keyboard: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')), LengthLimitingTextInputFormatter(5)],
                    validator: (v) => RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(v ?? '') ? null : context.t('val.expiry'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: WField(
                    label: context.t('checkout.cvc'),
                    hint: 'CVC',
                    controller: _cardCvc,
                    keyboard: TextInputType.number,
                    obscure: true,
                    formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                    validator: (v) => (v == null || v.length < 3) ? context.t('val.cvc') : null,
                  ),
                ),
              ]),
            ]),
          ),
        )
      else
        WCard(
          radius: 24,
          child: Row(children: [
            Icon(_wallet == 'apple' ? Icons.apple : Icons.account_balance_wallet_outlined, size: 30),
            const SizedBox(width: 14),
            Expanded(child: Text(context.t('checkout.walletHint'), style: WText.body)),
          ]),
        ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: WColors.sand, borderRadius: BorderRadius.circular(16)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.lock_outline, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(context.t('checkout.demoPay'), style: WText.label.copyWith(fontSize: 14, fontWeight: FontWeight.w400))),
        ]),
      ),
    ]);
  }
}

class _GroupFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(' ', '');
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(digits[i]);
    }
    final t = b.toString();
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

class _CheckoutBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final int step;
  final List<String> labels;
  final VoidCallback onBack;
  const _CheckoutBar({required this.title, required this.step, required this.labels, required this.onBack});

  @override
  Size get preferredSize => Size.fromHeight(statusBarHeight() + 64 + 62);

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
              IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back_ios_new, size: 20)),
              Expanded(child: Text(title, style: WText.h2.copyWith(fontWeight: FontWeight.w600))),
              const Padding(padding: EdgeInsets.only(right: 16), child: Icon(Icons.lock_outline, size: 24)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: SizedBox(height: 52, child: StepProgress(labels: labels, current: step, numbered: true)),
          ),
        ]),
      ),
    );
  }
}
