import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';

/// Filters bottom sheet (Figma: Filters).
Future<void> showFiltersSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _FiltersSheet(),
  );
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet();
  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late RangeValues _range;
  DateTime? _start;
  DateTime? _end;
  late String _type;
  late double _rating;

  @override
  void initState() {
    super.initState();
    final f = context.read<AppState>().filters;
    _range = RangeValues(f.minBudget, f.maxBudget);
    _start = f.start;
    _end = f.end;
    _type = f.type;
    _rating = f.minRating;
  }

  Future<void> _pick(bool start) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: (start ? _start : _end) ?? DateTime(2027, 3, 1),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2028, 12, 31),
    );
    if (d == null) return;
    setState(() {
      if (start) {
        _start = d;
        if (_end != null && _end!.isBefore(d)) _end = d;
      } else {
        _end = d;
        if (_start != null && _start!.isAfter(d)) _start = d;
      }
    });
  }

  Widget _dateBox(bool start) {
    final d = start ? _start : _end;
    return Expanded(
      child: Material(
        color: WColors.ivory,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _pick(start),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Row(children: [
              const Icon(Icons.calendar_today_outlined, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(d != null ? fmtDate(context, d) : context.t(start ? 'filters.start' : 'filters.end'),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label.copyWith(fontSize: 15)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final types = ['all', 'group', 'solo'];
    final ratings = [0.0, 4.0, 4.5];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: WColors.softGray, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: Text(context.t('filters.title'), style: WText.h1.copyWith(fontSize: 32))),
            CircleIconButton(Icons.close, background: WColors.ivory, onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 18),
          Text(context.t('filters.budget'), style: WText.h2),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(s.money(_range.start.round()), style: WText.label),
            Text(_range.end >= 5000 ? '${s.money(5000)}+' : s.money(_range.end.round()), style: WText.label),
          ]),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: WColors.coral,
              inactiveTrackColor: WColors.softGray,
              rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 13),
              thumbColor: WColors.white,
              overlayColor: const Color(0x1FE94F35),
              trackHeight: 4,
            ),
            child: RangeSlider(
              values: _range,
              min: 500,
              max: 5000,
              divisions: 45,
              onChanged: (v) => setState(() => _range = v),
            ),
          ),
          const SizedBox(height: 8),
          Text(context.t('filters.dates'), style: WText.h2),
          const SizedBox(height: 10),
          Row(children: [_dateBox(true), const SizedBox(width: 12), _dateBox(false)]),
          const SizedBox(height: 20),
          Text(context.t('filters.type'), style: WText.h2),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in types)
              WChip(context.t('filters.type.$t'), selected: _type == t, height: 48, onTap: () => setState(() => _type = t)),
          ]),
          const SizedBox(height: 20),
          Text(context.t('filters.rating'), style: WText.h2),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final r in ratings)
              WChip(r == 0 ? context.t('filters.any') : '${r.toStringAsFixed(1)}+',
                  selected: _rating == r, height: 48, onTap: () => setState(() => _rating = r)),
          ]),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(
              child: Center(
                child: ArrowTextButton(context.t('filters.reset'), onPressed: () {
                  setState(() {
                    _range = const RangeValues(500, 5000);
                    _start = null;
                    _end = null;
                    _type = 'all';
                    _rating = 0;
                  });
                }),
              ),
            ),
            Expanded(
              flex: 2,
              child: PrimaryButton(context.t('filters.apply'), onPressed: () {
                s.setFilters(SearchFilters(
                    minBudget: _range.start, maxBudget: _range.end, start: _start, end: _end, type: _type, minRating: _rating));
                Navigator.pop(context);
              }),
            ),
          ]),
        ]),
      ),
    );
  }
}
