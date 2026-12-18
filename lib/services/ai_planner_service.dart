import '../core/localization/l10n.dart';
import '../data/demo_data.dart';
import '../models/models.dart';

/// Offline, rule-based stand-in for the WAYFA AI Planner.
///
/// It understands a destination, a number of days and a budget in English,
/// Russian or Kazakh and answers with a plan built from the demo data. No
/// network calls are made — swap this class for a real backend later.
class AiPlannerService {
  static String _stem(String s) {
    final w = s.toLowerCase().split(' ').first;
    return w.length > 5 ? w.substring(0, w.length - 1) : w;
  }

  static String? _findDestination(String text) {
    final t = text.toLowerCase();
    for (final d in kDestinations) {
      final stems = {
        _stem(d.name.en), _stem(d.name.ru), _stem(d.name.kk),
        _stem(d.country.en), _stem(d.country.ru), _stem(d.country.kk),
      };
      if (stems.any((s) => s.length > 2 && t.contains(s))) return d.id;
    }
    return null;
  }

  static int? _findDays(String text) {
    final m = RegExp(r'(\d{1,2})\s*-?\s*(?:day|days|дн|день|дня|дней|күн)', caseSensitive: false).firstMatch(text);
    if (m == null) return null;
    final n = int.tryParse(m.group(1)!);
    if (n == null || n < 2) return null;
    return n > 14 ? 14 : n;
  }

  static int? _findBudget(String text) {
    for (final m in RegExp(r'\d[\d,\s]*').allMatches(text)) {
      final n = int.tryParse(m.group(0)!.replaceAll(RegExp(r'[,\s]'), ''));
      if (n != null && n >= 300) return n;
    }
    return null;
  }

  static bool _wantsCheaper(String text) {
    final t = text.toLowerCase();
    return ['cheap', 'less', 'lower', 'reduce', 'дешев', 'дешёв', 'сэконом', 'сократ', 'арзан', 'үнемд'].any(t.contains);
  }

  /// Builds the assistant reply for a user message.
  static ChatMessage reply(String text, TripPlan last) {
    if (_wantsCheaper(text)) {
      final cut = TripPlan(
        destinationId: last.destinationId,
        days: last.days,
        start: last.start,
        budget: last.budget,
        flights: last.flights,
        stay: (last.stay * 0.78).round(),
        food: (last.food * 0.9).round(),
        activities: (last.activities * 0.8).round(),
        items: last.items,
      );
      return ChatMessage(
        fromUser: false,
        plan: cut,
        text: const LText(
          'I trimmed the stay, food and activities. Here is the lighter version.',
          'Я сократил расходы на проживание, питание и активности. Вот облегчённый вариант.',
          'Тұру, тамақ және іс-шара шығындарын азайттым. Міне, жеңілдетілген нұсқа.',
        ),
      );
    }

    final dest = _findDestination(text);
    final days = _findDays(text) ?? last.days;
    final budget = _findBudget(text) ?? last.budget;
    final plan = buildPlan(dest ?? last.destinationId, days, last.start, budget);
    final over = plan.estimate > budget;

    final LText intro;
    if (dest == null) {
      intro = const LText(
        'I kept Santorini as the base for now — name another destination and I will rebuild the plan.',
        'Пока я оставил Санторини — назовите другое направление, и я пересоберу план.',
        'Әзірге Санторинидің жоспарын қалдырдым — басқа бағыт айтсаңыз, жоспарды қайта құрамын.',
      );
    } else if (over) {
      intro = const LText(
        'This plan is a little over your budget. Ask me to make it cheaper and I will trim it.',
        'Этот план немного превышает бюджет. Попросите сделать его дешевле — и я сокращу расходы.',
        'Бұл жоспар бюджеттен сәл асады. Арзандатуды сұраңыз — шығынды азайтамын.',
      );
    } else {
      intro = const LText(
        'Here is a plan that fits your budget. You can check the details in Smart Budget.',
        'Вот план, который укладывается в ваш бюджет. Подробности — в разделе «Умный бюджет».',
        'Міне, бюджетке сәйкес жоспар. Толығырақ — «Ақылды бюджет» бөлімінде.',
      );
    }
    return ChatMessage(fromUser: false, text: intro, plan: plan);
  }
}
