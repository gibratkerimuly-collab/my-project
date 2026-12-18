import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/demo_data.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../services/ai_planner_service.dart';
import '../../widgets/widgets.dart';
import '../hotels/hotel_screens.dart';

// ---------------------------------------------------------------------------
// Shared: "Recommended for you" pair of photo cards
// ---------------------------------------------------------------------------
class _RecommendedPair extends StatelessWidget {
  final void Function(Destination) onPick;
  const _RecommendedPair({required this.onPick});

  @override
  Widget build(BuildContext context) {
    final items = [(kDestinations[0], context.t('solo.coastal')), (kDestinations[2], context.t('solo.artFood'))];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.t('solo.recommended'), style: WText.h2),
      const SizedBox(height: 12),
      Row(children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: WCard(
              padding: EdgeInsets.zero,
              radius: 18,
              onTap: () => onPick(items[i].$1),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Photo(items[i].$1.image, height: 100, width: double.infinity, borderRadius: const BorderRadius.vertical(top: Radius.circular(18))),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(items[i].$1.name.of(context), style: WText.label.copyWith(fontSize: 15)),
                    Text(items[i].$2, style: WText.h3.copyWith(fontSize: 16, fontWeight: FontWeight.w500)),
                  ]),
                ),
              ]),
            ),
          ),
        ],
      ]),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Solo Travel planner (4 steps)
// ---------------------------------------------------------------------------
class SoloPlannerScreen extends StatefulWidget {
  final String? destinationId;
  const SoloPlannerScreen({super.key, this.destinationId});
  @override
  State<SoloPlannerScreen> createState() => _SoloPlannerScreenState();
}

class _SoloPlannerScreenState extends State<SoloPlannerScreen> {
  int _step = 0;
  late String _dest = widget.destinationId ?? 'santorini';
  final Set<String> _interests = {'coast', 'food'};
  DateTime _month = DateTime(2027, 5);
  DateTime? _start = DateTime(2027, 5, 16);
  DateTime? _end = DateTime(2027, 5, 19);
  bool _flexible = true;

  int get _nights => (_start != null && _end != null) ? _end!.difference(_start!).inDays : 3;

  Future<void> _chooseDestination() async {
    final id = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 20, 20, 20), children: [
          Text(ctx.t('solo.destination'), style: WText.h2),
          const SizedBox(height: 10),
          for (final d in kDestinations)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Photo(d.image, width: 48, height: 48, radius: 12),
              title: Text('${d.name.of(ctx)}, ${d.country.of(ctx)}', style: WText.body.copyWith(fontSize: 17)),
              trailing: d.id == _dest ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(ctx, d.id),
            ),
        ]),
      ),
    );
    if (id != null) setState(() => _dest = id);
  }

  void _tapDay(DateTime d) {
    setState(() {
      if (_start == null || (_start != null && _end != null)) {
        _start = d;
        _end = null;
      } else if (d.isBefore(_start!)) {
        _start = d;
      } else {
        _end = d;
      }
    });
  }

  void _next() {
    if (_step == 1 && (_start == null || _end == null)) {
      showDemoSnack(context, context.t('solo.pickDates'));
      return;
    }
    if (_step < 3) {
      setState(() => _step++);
    } else {
      final plan = buildPlan(_dest, _nights + 1, _start!, 1800);
      context.read<AppState>().savePlan(plan);
      showDemoSnack(context, context.t('solo.saved'));
      Navigator.pop(context);
    }
  }

  Widget _calendar() {
    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = first.weekday % 7; // Sunday-first
    final cells = <Widget>[];
    for (var i = 0; i < lead; i++) {
      cells.add(const SizedBox());
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_month.year, _month.month, d);
      final sel = _start != null && !date.isBefore(_start!) && (_end == null ? date == _start : !date.isAfter(_end!));
      cells.add(GestureDetector(
        onTap: () => _tapDay(date),
        child: Container(
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: sel ? WColors.deepBlue : Colors.transparent, borderRadius: BorderRadius.circular(8)),
          child: Text('$d', style: WText.body.copyWith(fontSize: 16, color: sel ? WColors.white : WColors.deepBlue)),
        ),
      ));
    }
    final wd = weekdayInitials(context);
    return Column(children: [
      Row(children: [
        const Icon(Icons.calendar_today_outlined, size: 22),
        const SizedBox(width: 10),
        Expanded(child: Text(monthYear(context, _month), style: WText.h2)),
        IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)), icon: const Icon(Icons.chevron_left)),
        IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)), icon: const Icon(Icons.chevron_right)),
      ]),
      const SizedBox(height: 6),
      Row(children: [for (final w in wd) Expanded(child: Center(child: Text(w, style: WText.label.copyWith(fontSize: 14))))]),
      const SizedBox(height: 6),
      GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.15, children: cells),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final d = destinationById(_dest);
    final s = context.watch<AppState>();
    final hotel = hotelForDestination(_dest);
    final labels = [context.t('solo.step.dest'), context.t('solo.step.dates'), context.t('solo.step.fh'), context.t('solo.step.itin')];
    final titles = ['solo.where', 'solo.when', 'solo.fh', ''];
    final plan = buildPlan(_dest, _nights + 1, _start ?? DateTime(2027, 5, 16), 1800);
    final ctaKeys = ['solo.toDates', 'solo.toFh', 'solo.toItin', 'solo.save'];

    return Scaffold(
      appBar: WAppBar(
        context.t('solo.title'),
        trailing: Icons.person_pin_circle_outlined,
        bottomHeight: 74,
        bottom: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: StepProgress(labels: labels, current: _step),
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: Row(children: [
          if (_step > 0) ...[
            SizedBox(width: 56, height: 56, child: OutlinedButton(
              onPressed: () => setState(() => _step--),
              style: OutlinedButton.styleFrom(shape: const CircleBorder(), padding: EdgeInsets.zero, side: const BorderSide(color: WColors.deepBlue, width: 1.5)),
              child: const Icon(Icons.arrow_back, color: WColors.deepBlue),
            )),
            const SizedBox(width: 12),
          ],
          Expanded(child: PrimaryButton(context.t(ctaKeys[_step]), onPressed: _next)),
        ]),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        Overline(context.tp('solo.step', {'n': _step + 1}), color: WColors.coral),
        const SizedBox(height: 8),
        Text(_step == 3 ? context.tp('solo.yourPlan', {'d': d.name.of(context)}) : context.t(titles[_step]), style: WText.h1.copyWith(fontSize: 32)),
        const SizedBox(height: 6),
        Text(
          _step == 0
              ? context.t('solo.whereSub')
              : _step == 1
                  ? context.t('solo.whenSub')
                  : _step == 2
                      ? context.tp('solo.fhSub', {'d': d.name.of(context)})
                      : '${fmtRange(context, _start ?? DateTime(2027, 5, 16), _end ?? DateTime(2027, 5, 19))} · ${context.plural(_nights, 'night')} · ${context.plural(1, 'traveler')}',
          style: WText.body.copyWith(fontSize: 17),
        ),
        const SizedBox(height: 18),
        if (_step == 0) ...[
          WCard(
            radius: 24,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SelectField(label: context.t('solo.destination'), value: '${d.name.of(context)}, ${d.country.of(context)}', onTap: _chooseDestination),
              const SizedBox(height: 16),
              Text(context.t('solo.interests'), style: WText.label.copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final k in ['coast', 'food', 'culture'])
                  WChip(context.t('solo.i.$k'), selected: _interests.contains(k), height: 48, onTap: () => setState(() => _interests.contains(k) ? _interests.remove(k) : _interests.add(k))),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          WCard(
            padding: EdgeInsets.zero,
            radius: 24,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Photo(d.image, height: 150, width: double.infinity, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${d.name.of(context)}, ${d.country.of(context)}', style: WText.h2),
                  const SizedBox(height: 4),
                  Text(d.tagline.of(context), style: WText.label.copyWith(fontSize: 15, fontWeight: FontWeight.w400)),
                ]),
              ),
            ]),
          ),
        ] else if (_step == 1) ...[
          WCard(
            radius: 24,
            child: Column(children: [
              Row(children: [
                Expanded(child: SelectField(label: context.t('solo.startDate'), value: _start != null ? fmtDate(context, _start!) : '—', done: _start != null)),
                const SizedBox(width: 10),
                Expanded(child: SelectField(label: context.t('solo.endDate'), value: _end != null ? fmtDate(context, _end!) : '—', done: _end != null)),
              ]),
              const SizedBox(height: 14),
              _calendar(),
            ]),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => setState(() => _flexible = !_flexible),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: WColors.sand, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                const Icon(Icons.event_repeat_outlined),
                const SizedBox(width: 12),
                Expanded(child: Text(context.tp('solo.flexible', {'n': 3}), style: WText.label.copyWith(fontSize: 16))),
                Switch(value: _flexible, onChanged: (v) => setState(() => _flexible = v)),
              ]),
            ),
          ),
        ] else if (_step == 2) ...[
          WCard(
            radius: 24,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Overline(context.t('solo.recFlight'), color: WColors.coral),
              const SizedBox(height: 8),
              Text(context.tp('solo.route', {'a': context.t('solo.athens'), 'b': d.name.of(context)}), style: WText.h2),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: Text('${fmtDate(context, _start ?? DateTime(2027, 5, 16))} · ${context.t('solo.nonstop')}', style: WText.body.copyWith(fontSize: 16))),
                Text(s.money(106, code: true), style: WText.label.copyWith(fontSize: 15)),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          WCard(
            padding: EdgeInsets.zero,
            radius: 24,
            onTap: () => push(context, HotelDetailScreen(hotel: hotel)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Photo(hotel.image, height: 170, width: double.infinity, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Overline(context.t('solo.recStay'), color: WColors.coral),
                  const SizedBox(height: 6),
                  Text(hotel.name.of(context), style: WText.h2),
                  const SizedBox(height: 4),
                  Row(children: [
                    Expanded(child: Text('${context.plural(_nights, 'night')} · ${hotel.location.of(context).split(',').first}', style: WText.body.copyWith(fontSize: 16))),
                    Text('${s.money(hotel.price, code: true)} / ${context.t('common.night')}', style: WText.label.copyWith(fontSize: 14)),
                  ]),
                ]),
              ),
            ]),
          ),
        ] else ...[
          for (var i = 0; i < plan.items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DayCard(day: i + 1, title: plan.items[i].title.of(context), detail: plan.items[i].detail.of(context)),
            ),
        ],
        const SizedBox(height: 14),
        _RecommendedPair(onPick: (x) => setState(() => _dest = x.id)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// WAYFA AI Planner
// ---------------------------------------------------------------------------
class AiPlannerScreen extends StatefulWidget {
  const AiPlannerScreen({super.key});
  @override
  State<AiPlannerScreen> createState() => _AiPlannerScreenState();
}

class _AiPlannerScreenState extends State<AiPlannerScreen> {
  final _c = TextEditingController();
  final _scroll = ScrollController();
  late final List<ChatMessage> _messages;
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    final seed = buildPlan('santorini', 4, DateTime(2027, 5, 16), 1800);
    _messages = [
      const ChatMessage(
        fromUser: true,
        text: LText(
          'Plan 4 days in Santorini for under \$1,800. I love coastal walks and local food.',
          'Спланируй 4 дня в Санторини дешевле \$1 800. Люблю прогулки у моря и местную кухню.',
          '\$1 800-ден аз бюджетпен Санторинидегі 4 күнді жоспарла. Теңіз жағасындағы серуен мен жергілікті тағамды жақсы көремін.',
        ),
      ),
      ChatMessage(fromUser: false, plan: seed),
    ];
  }

  @override
  void dispose() {
    _c.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent + 200, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });

  Future<void> _send() async {
    final text = _c.text.trim();
    if (text.isEmpty || _typing) return;
    final app = context.read<AppState>();
    final last = _messages.lastWhere((m) => m.plan != null).plan!;
    setState(() {
      _messages.add(ChatMessage(fromUser: true, raw: text));
      _typing = true;
      _c.clear();
    });
    _toEnd();
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final reply = AiPlannerService.reply(text, last);
    app.setPlan(reply.plan!);
    setState(() {
      _messages.add(reply);
      _typing = false;
    });
    _toEnd();
  }

  void _prompt(String key) {
    setState(() => _c.text = context.t(key));
    _c.selection = TextSelection.collapsed(offset: _c.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: WAppBar(context.t('ai.title'), trailing: Icons.auto_awesome_outlined),
      bottomNavigationBar: BottomBar(
        child: Container(
          padding: const EdgeInsets.only(left: 20, right: 6),
          decoration: BoxDecoration(color: WColors.ivory, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _c,
                onSubmitted: (_) => _send(),
                textInputAction: TextInputAction.send,
                style: WText.body.copyWith(fontSize: 17),
                decoration: InputDecoration(border: InputBorder.none, hintText: context.t('ai.followUp'), hintStyle: WText.body.copyWith(color: WColors.deepBlue, fontSize: 17)),
              ),
            ),
            IconButton(onPressed: _send, icon: const Icon(Icons.near_me_outlined, color: WColors.coral)),
          ]),
        ),
      ),
      body: ListView(controller: _scroll, padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: WColors.deepBlue, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(upper(context.t('ai.chat')), style: WText.caption.copyWith(color: WColors.sand, fontSize: 13)),
            const SizedBox(height: 6),
            Text(context.t('ai.title'), style: WText.h1.copyWith(color: WColors.white, fontSize: 30)),
            const SizedBox(height: 4),
            Text(context.t('ai.tell'), style: WText.body.copyWith(color: WColors.white, fontSize: 17)),
          ]),
        ),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final k in ['budget', 'dates', 'interests']) WChip(context.t('ai.chip.$k'), check: false, height: 44, onTap: () => _prompt('ai.prompt.$k')),
        ]),
        const SizedBox(height: 14),
        for (final m in _messages) ...[
          if (m.fromUser)
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.only(left: 40, bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: WColors.sand, borderRadius: BorderRadius.circular(18)),
                child: Text(m.text?.of(context) ?? m.raw ?? '', style: WText.body.copyWith(fontSize: 17)),
              ),
            )
          else ...[
            if (m.text != null)
              Container(
                margin: const EdgeInsets.only(right: 24, bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: WColors.white, borderRadius: BorderRadius.circular(18)),
                child: Text(m.text!.of(context), style: WText.body.copyWith(fontSize: 16)),
              ),
            if (m.plan != null) _PlanCard(plan: m.plan!, money: s.money),
          ],
        ],
        if (_typing)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: WColors.coral)),
              const SizedBox(width: 10),
              Text(context.t('ai.thinking'), style: WText.bodyMuted),
            ]),
          ),
        const SizedBox(height: 12),
      ]),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final TripPlan plan;
  final String Function(int, {bool code}) money;
  const _PlanCard({required this.plan, required this.money});

  @override
  Widget build(BuildContext context) {
    final d = destinationById(plan.destinationId);
    final over = plan.estimate - plan.budget;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: WColors.deepBlue, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_awesome_outlined, color: WColors.white),
          const SizedBox(width: 10),
          Expanded(child: Text(context.tp('ai.planTitle', {'n': plan.days, 'd': d.name.of(context)}), style: WText.h2.copyWith(color: WColors.white))),
        ]),
        const SizedBox(height: 4),
        Text('${fmtRange(context, plan.start, plan.end)} · ${context.t('ai.estimated')} ${money(plan.estimate, code: true)}',
            style: WText.label.copyWith(color: WColors.sand, fontSize: 14)),
        if (over > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(context.tp('ai.over', {'x': money(over)}), style: WText.label.copyWith(color: WColors.coral, fontSize: 14)),
          ),
        const SizedBox(height: 12),
        for (var i = 0; i < plan.items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DayCard(
              day: i + 1,
              title: plan.items[i].title.of(context),
              detail: plan.items[i].detail.of(context),
              padding: const EdgeInsets.all(12),
            ),
          ),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: _PlanAction(Icons.pie_chart_outline, context.t('plan.budget'), () {
            context.read<AppState>().setPlan(plan);
            push(context, const SmartBudgetScreen());
          })),
          const SizedBox(width: 10),
          Expanded(child: _PlanAction(Icons.bookmark_border, context.t('ai.save'), () {
            context.read<AppState>().savePlan(plan);
            showDemoSnack(context, context.t('solo.saved'));
          })),
        ]),
      ]),
    );
  }
}

class _PlanAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PlanAction(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, color: WColors.white, size: 18),
              const SizedBox(width: 6),
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label.copyWith(color: WColors.white, fontSize: 14))),
            ]),
          ),
        ),
      );
}

// ---------------------------------------------------------------------------
// Smart Budget
// ---------------------------------------------------------------------------
class SmartBudgetScreen extends StatelessWidget {
  const SmartBudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = s.plan;
    final d = destinationById(p.destinationId);
    final rows = [
      ('flights', p.flights, WColors.coral),
      ('stay', p.stay, WColors.deepBlue),
      ('food', p.food, WColors.sage),
      ('activities', p.activities, WColors.sand),
    ];
    final left = p.budget - p.estimate;
    final maxV = math.max(p.stay, 1);

    Future<void> edit(String key, int value) async {
      double v = value.toDouble();
      final res = await showModalBottomSheet<double>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, set) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ctx.t('budget.$key'), style: WText.h2),
              const SizedBox(height: 6),
              Text(s.money(v.round(), code: true), style: WText.price.copyWith(fontSize: 28)),
              Slider(
                value: v,
                min: 0,
                max: 2500,
                divisions: 100,
                activeColor: WColors.coral,
                inactiveColor: WColors.softGray,
                onChanged: (x) => set(() => v = x),
              ),
              const SizedBox(height: 8),
              PrimaryButton(ctx.t('common.save'), onPressed: () => Navigator.pop(ctx, v)),
            ]),
          ),
        ),
      );
      if (res == null) return;
      final n = res.round();
      s.updateBudget(
        flights: key == 'flights' ? n : null,
        stay: key == 'stay' ? n : null,
        food: key == 'food' ? n : null,
        activities: key == 'activities' ? n : null,
      );
    }

    return Scaffold(
      appBar: WAppBar(context.t('budget.title'), trailing: Icons.bar_chart),
      bottomNavigationBar: const WayfaBottomNav(current: 1),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        ScreenIntro(
          overline: '${d.name.of(context)} / ${monthYear(context, p.start)}',
          title: context.t('budget.title'),
          subtitle: context.t('budget.sub'),
        ),
        const SizedBox(height: 16),
        WCard(
          radius: 24,
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: SizedBox(
              width: 220,
              height: 220,
              child: Stack(alignment: Alignment.center, children: [
                CustomPaint(size: const Size(220, 220), painter: _DonutPainter([for (final r in rows) (r.$2.toDouble(), r.$3)])),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  FittedBox(child: Text(s.money(p.estimate), style: WText.h1.copyWith(fontSize: 32))),
                  Text('${context.t('budget.total')} ${s.currency}', style: WText.label),
                ]),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 14),
        WCard(
          radius: 24,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(context.t('budget.breakdown'), style: WText.h2)),
              Text(context.t('budget.tapEdit'), style: WText.label.copyWith(color: WColors.muted, fontSize: 12)),
            ]),
            const SizedBox(height: 10),
            for (final r in rows)
              InkWell(
                onTap: () => edit(r.$1, r.$2),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(children: [
                    Row(children: [
                      Expanded(child: Text(context.t('budget.${r.$1}'), style: WText.body.copyWith(fontSize: 17))),
                      Text(s.money(r.$2, code: true), style: WText.label.copyWith(fontSize: 15)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (r.$2 / (maxV * 1.06)).clamp(0.0, 1.0).toDouble(),
                        minHeight: 8,
                        color: r.$3,
                        backgroundColor: WColors.softGray,
                      ),
                    ),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: left >= 0 ? WColors.sand : const Color(0x33E94F35), borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            Expanded(
              child: Text(
                left >= 0 ? context.tp('budget.left', {'b': s.money(p.budget)}) : context.tp('budget.over', {'b': s.money(p.budget)}),
                style: WText.label.copyWith(fontSize: 15),
              ),
            ),
            Text(s.money(left.abs(), code: true), style: WText.h2),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Text(context.t('budget.limit'), style: WText.label.copyWith(fontSize: 15))),
          QtyStepper(value: p.budget ~/ 100, min: 3, max: 99, onChanged: (v) => s.updateBudget(budget: v * 100)),
        ]),
        const SizedBox(height: 6),
        Text(context.t('demo.priceNote'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<(double, Color)> parts;
  _DonutPainter(this.parts);

  @override
  void paint(Canvas canvas, Size size) {
    final total = parts.fold<double>(0, (a, b) => a + b.$1);
    if (total <= 0) return;
    const stroke = 38.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final gap = 0.035;
    var start = -math.pi / 2;
    for (final p in parts) {
      final sweep = p.$1 / total * math.pi * 2;
      final paint = Paint()
        ..color = p.$2
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      canvas.drawArc(rect, start + gap / 2, math.max(0.0, sweep - gap), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => true;
}

// ---------------------------------------------------------------------------
// Travel Checklist
// ---------------------------------------------------------------------------
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  Widget _box(bool on) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: on ? WColors.deepBlue : WColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: WColors.deepBlue, width: 1.6),
        ),
        child: on ? const Icon(Icons.check, size: 18, color: WColors.white) : null,
      );

  Future<void> _add(BuildContext context, int section) async {
    final c = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: WColors.white,
        title: Text(ctx.t('check.add'), style: WText.h2),
        content: TextField(controller: c, autofocus: true, decoration: wInputDecoration(ctx.t('check.hint'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.t('common.cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(ctx.t('common.save'))),
        ],
      ),
    );
    c.dispose();
    if (text != null && text.trim().isNotEmpty && context.mounted) {
      context.read<AppState>().addCheckItem(text.trim(), section);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final items = s.checklist;
    final done = items.where((i) => i.done).length;
    final pct = items.isEmpty ? 0.0 : done / items.length;
    final d = destinationById(s.plan.destinationId);

    Widget section(int idx, String titleKey) {
      final list = items.where((i) => i.section == idx).toList();
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: WCard(
          radius: 24,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(context.t(titleKey), style: WText.h2)),
              IconButton(onPressed: () => _add(context, idx), icon: const Icon(Icons.add_circle_outline), tooltip: context.t('check.add')),
            ]),
            for (final it in list)
              Dismissible(
                key: ObjectKey(it),
                direction: DismissDirection.endToStart,
                background: Container(alignment: Alignment.centerRight, color: WColors.white, child: const Icon(Icons.delete_outline, color: WColors.coral)),
                onDismissed: (_) => s.removeCheckItem(it),
                child: InkWell(
                  onTap: () => s.toggleCheck(it),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(children: [
                      _box(it.done),
                      const SizedBox(width: 14),
                      Expanded(child: Text(it.label?.of(context) ?? it.custom ?? '', style: WText.body.copyWith(fontSize: 17))),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      );
    }

    return Scaffold(
      appBar: WAppBar(context.t('check.title'), trailing: Icons.checklist_rtl),
      bottomNavigationBar: const WayfaBottomNav(current: 1),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        ScreenIntro(
          overline: '${d.name.of(context)} / ${monthYear(context, s.plan.start)}',
          title: context.t('check.title'),
          subtitle: context.t('check.sub'),
        ),
        const SizedBox(height: 16),
        WCard(
          radius: 24,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(context.t('check.readiness'), style: WText.body.copyWith(fontSize: 17))),
              Text('${(pct * 100).round()}%', style: WText.label.copyWith(fontSize: 16)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: pct, minHeight: 8, color: WColors.coral, backgroundColor: WColors.softGray),
            ),
            const SizedBox(height: 10),
            Text(context.tp('check.progress', {'a': done, 'b': items.length}), style: WText.label.copyWith(fontSize: 15)),
          ]),
        ),
        const SizedBox(height: 14),
        section(0, 'check.before'),
        section(1, 'check.pack'),
      ]),
    );
  }
}
