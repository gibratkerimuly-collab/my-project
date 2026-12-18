import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/l10n.dart';
import '../data/demo_data.dart';
import '../models/models.dart';

/// Global app state (Provider / ChangeNotifier).
///
/// Everything here is demo data held on the device. Bookings are simulated —
/// no real reservations are made and NO payment card data is ever stored.
class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;

  // Preferences
  int lang = 0; // 0 = English (default), 1 = Russian, 2 = Kazakh
  String currency = 'USD';
  bool onboarded = false;
  bool loggedIn = false;

  // Shell
  int tab = 0;
  String? exploreCategory;
  SearchFilters filters = const SearchFilters();

  // Profile (demo)
  String userName = '';
  String userEmail = '';
  String userPhone = '';
  String? userAvatar;

  // Collections
  final Set<String> favorites = {};
  final List<Booking> bookings = List.of(kSeedBookings);
  final List<ChecklistItem> checklist = seedChecklist();
  final List<TripPlan> savedPlans = [];
  final Map<String, bool> notifications = {
    'trip': true,
    'booking': true,
    'offers': false
  };
  final Map<String, bool> buddyPrefs = {
    'match': true,
    'sameGender': false,
    'shareRoom': true
  };
  final Set<String> requestedBuddies = {};
  final Map<String, bool> documents = {
    'passport': true,
    'visa': true,
    'insurance': true
  };

  // Planner / budget
  TripPlan plan = buildPlan('santorini', 4, DateTime(2027, 5, 16), 1800);

  // Checkout
  BookingDraft? draft;
  Booking? lastBooking;

  // ---------------------------------------------------------------------------
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _prefs = p;
      lang = p.getInt('lang') ?? 0;
      currency = p.getString('currency') ?? 'USD';
      onboarded = p.getBool('onboarded') ?? false;
      loggedIn = p.getBool('loggedIn') ?? false;
      userName = p.getString('userName') ?? userName;
      userEmail = p.getString('userEmail') ?? userEmail;
      userPhone = p.getString('userPhone') ?? userPhone;
      userAvatar = p.getString('userAvatar');
      final fav = p.getStringList('favorites');
      if (fav != null) {
        favorites
          ..clear()
          ..addAll(fav);
      }
    } catch (_) {
      // Preferences are optional for the demo.
    }
  }

  void setLang(int i) {
    lang = i;
    _prefs?.setInt('lang', i);
    notifyListeners();
  }

  void setCurrency(String c) {
    currency = c;
    _prefs?.setString('currency', c);
    notifyListeners();
  }

  void completeOnboarding() {
    onboarded = true;
    _prefs?.setBool('onboarded', true);
  }

  void logIn({String? name, String? email}) {
    loggedIn = true;
    if (name != null && name.trim().isNotEmpty) userName = name.trim();
    if (email != null && email.trim().isNotEmpty) userEmail = email.trim();
    _prefs?.setBool('loggedIn', true);
    _prefs?.setString('userName', userName);
    _prefs?.setString('userEmail', userEmail);
    _prefs?.setString('userPhone', userPhone);
    notifyListeners();
  }

  void logOut() {
    loggedIn = false;
    tab = 0;
    _prefs?.setBool('loggedIn', false);
    notifyListeners();
  }

  void updateProfile(String name, String email, String phone) {
    userName = name;
    userEmail = email;
    userPhone = phone;
    _prefs?.setString('userName', name);
    _prefs?.setString('userEmail', email);
    _prefs?.setString('userPhone', phone);
    notifyListeners();
  }

  void updateAvatar(String? encodedImage) {
    userAvatar = encodedImage;
    if (encodedImage == null) {
      _prefs?.remove('userAvatar');
    } else {
      _prefs?.setString('userAvatar', encodedImage);
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  void goTab(int i, {String? category}) {
    tab = i;
    if (category != null) exploreCategory = category;
    notifyListeners();
  }

  void setExploreCategory(String? c) {
    exploreCategory = c;
    notifyListeners();
  }

  void setFilters(SearchFilters f) {
    filters = f;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Money — demo conversion rates, not live exchange rates.
  static const rates = {'USD': 1.0, 'EUR': 0.92, 'KZT': 505.0, 'RUB': 92.0};
  static const currencyNames = {
    'USD': LText('US dollar', 'Доллар США', 'АҚШ доллары'),
    'EUR': LText('Euro', 'Евро', 'Еуро'),
    'KZT':
        LText('Kazakhstani tenge', 'Казахстанский тенге', 'Қазақстан теңгесі'),
    'RUB': LText('Russian ruble', 'Российский рубль', 'Ресей рублі'),
  };

  String money(int usd, {bool code = false}) {
    final v = (usd * (rates[currency] ?? 1)).round();
    final s = _group(v.abs());
    final sign = v < 0 ? '−' : '';
    switch (currency) {
      case 'EUR':
        return code ? '$sign€$s EUR' : '$sign€$s';
      case 'KZT':
        return '$sign$s ₸';
      case 'RUB':
        return '$sign$s ₽';
      default:
        return code ? '$sign\$$s USD' : '$sign\$$s';
    }
  }

  static String _group(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  // ---------------------------------------------------------------------------
  bool isFav(String id) => favorites.contains(id);

  void toggleFav(String id) {
    if (!favorites.remove(id)) favorites.add(id);
    _prefs?.setStringList('favorites', favorites.toList());
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  void toggleCheck(ChecklistItem item) {
    item.done = !item.done;
    notifyListeners();
  }

  void addCheckItem(String text, int section) {
    checklist.add(ChecklistItem(custom: text, section: section));
    notifyListeners();
  }

  void removeCheckItem(ChecklistItem item) {
    checklist.remove(item);
    notifyListeners();
  }

  void toggleNotification(String key) {
    notifications[key] = !(notifications[key] ?? false);
    notifyListeners();
  }

  void toggleBuddyPref(String key) {
    buddyPrefs[key] = !(buddyPrefs[key] ?? false);
    notifyListeners();
  }

  void toggleBuddyRequest(String id) {
    if (!requestedBuddies.remove(id)) requestedBuddies.add(id);
    notifyListeners();
  }

  void toggleDocument(String key) {
    documents[key] = !(documents[key] ?? false);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  void setPlan(TripPlan p) {
    plan = p;
    notifyListeners();
  }

  void updateBudget(
      {int? flights, int? stay, int? food, int? activities, int? budget}) {
    plan = TripPlan(
      destinationId: plan.destinationId,
      days: plan.days,
      start: plan.start,
      budget: budget ?? plan.budget,
      flights: flights ?? plan.flights,
      stay: stay ?? plan.stay,
      food: food ?? plan.food,
      activities: activities ?? plan.activities,
      items: plan.items,
    );
    notifyListeners();
  }

  void savePlan(TripPlan p) {
    savedPlans.insert(0, p);
    plan = p;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Checkout (demo)
  void startDraft(BookingDraft d) {
    draft = d;
  }

  /// Returns true if the promo code is accepted (demo codes only).
  bool applyPromo(String code) {
    final d = draft;
    if (d == null) return false;
    final c = code.trim().toUpperCase();
    if (c == 'BLOOM100') {
      d.promo = c;
      d.discount = 100;
    } else if (c == 'WAYFA10') {
      d.promo = c;
      d.discount = (d.subtotal * 0.1).round();
    } else {
      return false;
    }
    notifyListeners();
    return true;
  }

  void setDraftTravelers(int n) {
    final d = draft;
    if (d == null) return;
    d.travelers = n;
    if (d.promo == 'WAYFA10') d.discount = (d.subtotal * 0.1).round();
    notifyListeners();
  }

  /// Creates a simulated booking. Card details are never passed in here.
  Booking confirmBooking() {
    final d = draft!;
    final ref = 'WF–${1000 + Random().nextInt(8999)}';
    final b = Booking(
      ref: ref,
      title: d.title,
      destination: d.destination,
      kind: d.kind,
      image: d.image,
      start: d.start,
      end: d.end,
      travelers: d.travelers,
      status: BookingStatus.confirmed,
      total: d.total,
      tourId: d.tourId,
      hasFlight: d.hasFlight,
      hasHotel: d.hasHotel,
    );
    bookings.insert(0, b);
    lastBooking = b;
    draft = null;
    notifyListeners();
    return b;
  }
}
