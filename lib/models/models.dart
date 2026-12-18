import '../core/localization/l10n.dart';

class Destination {
  final String id;
  final LText name;
  final LText country;
  final LText tagline;
  final LText description;
  final LText type; // e.g. "Culture"
  final String image;
  final List<String> gallery;
  final List<String> categories; // beach, mountains, adventure, luxury, culture
  final double rating;
  final int priceFrom; // USD, demo
  final double? mapX; // pin position on the World Explorer artwork (0–1)
  final double? mapY;

  const Destination({
    required this.id,
    required this.name,
    required this.country,
    required this.tagline,
    required this.description,
    required this.type,
    required this.image,
    required this.gallery,
    required this.categories,
    required this.rating,
    required this.priceFrom,
    this.mapX,
    this.mapY,
  });
}

class Guide {
  final String name;
  final String image;
  final LText role;
  const Guide(this.name, this.image, this.role);
}

class ItineraryDay {
  final LText title;
  final LText detail;
  const ItineraryDay(this.title, this.detail);
}

class Review {
  final String author;
  final double rating;
  final LText text;
  final LText when;
  const Review(this.author, this.rating, this.text, this.when);
}

class Faq {
  final LText q;
  final LText a;
  const Faq(this.q, this.a);
}

class Tour {
  final String id;
  final String destinationId;
  final LText title;
  final LText region; // "JAPAN · SPRING"
  final LText season; // "SPRING 2027"
  final LText route;
  final String image;
  final List<String> gallery;
  final DateTime start;
  final DateTime end;
  final int seatsLeft;
  final int maxGroup;
  final int price;
  final double rating;
  final int reviewCount;
  final LText description;
  final List<LText> highlights;
  final List<ItineraryDay> itinerary;
  final LText accommodation;
  final List<Review> reviews;
  final Guide guide;

  const Tour({
    required this.id,
    required this.destinationId,
    required this.title,
    required this.region,
    required this.season,
    required this.route,
    required this.image,
    required this.gallery,
    required this.start,
    required this.end,
    required this.seatsLeft,
    required this.maxGroup,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.highlights,
    required this.itinerary,
    required this.accommodation,
    required this.reviews,
    required this.guide,
  });

  int get days => end.difference(start).inDays + 1;
}

class Cabin {
  final LText name;
  final LText note;
  final int price;
  const Cabin(this.name, this.note, this.price);
}

class Cruise {
  final String id;
  final String region; // mediterranean | caribbean | asia
  final LText name;
  final LText ports; // "Athens → Mykonos → Santorini"
  final LText fullRoute; // "Athens → Mykonos → Santorini → Athens"
  final LText departure; // "Round trip from Athens"
  final String image;
  final String? routeMap;
  final DateTime start;
  final DateTime end;
  final int price;
  final List<Cabin> cabins;

  const Cruise({
    required this.id,
    required this.region,
    required this.name,
    required this.ports,
    required this.fullRoute,
    required this.departure,
    required this.image,
    this.routeMap,
    required this.start,
    required this.end,
    required this.price,
    required this.cabins,
  });

  int get nights => end.difference(start).inDays;
}

class Airport {
  final String code;
  final LText city;
  const Airport(this.code, this.city);
}

class Flight {
  final String id;
  final String airline;
  final String code;
  final String depart;
  final String arrive;
  final String arriveNote; // "+1"
  final int minutes;
  final int stops;
  final int price;
  final Airport via;
  final String flightNo1;
  final String flightNo2;
  final String viaArrive;
  final int connectionMin;

  const Flight({
    required this.id,
    required this.airline,
    required this.code,
    required this.depart,
    required this.arrive,
    this.arriveNote = '',
    required this.minutes,
    required this.stops,
    required this.price,
    required this.via,
    required this.flightNo1,
    required this.flightNo2,
    required this.viaArrive,
    required this.connectionMin,
  });

  String get duration => '${minutes ~/ 60}h ${minutes % 60}m';
}

class Room {
  final LText name;
  final LText note;
  final int price;
  const Room(this.name, this.note, this.price);
}

class Hotel {
  final String id;
  final String destinationId;
  final LText name;
  final LText location;
  final LText kind; // BOUTIQUE HOTEL
  final LText perk; // Breakfast included
  final String image;
  final List<String> gallery;
  final double rating;
  final int price;
  final List<String> tags; // beachfront, spa
  final List<Room> rooms;
  final Review review;

  const Hotel({
    required this.id,
    required this.destinationId,
    required this.name,
    required this.location,
    required this.kind,
    required this.perk,
    required this.image,
    required this.gallery,
    required this.rating,
    required this.price,
    required this.tags,
    required this.rooms,
    required this.review,
  });
}

enum BookingStatus { confirmed, pending, completed }

class Booking {
  final String ref;
  final LText title;
  final LText destination;
  final LText kind;
  final String image;
  final DateTime start;
  final DateTime end;
  final int travelers;
  final BookingStatus status;
  final int total;
  final String? tourId;
  final bool hasFlight;
  final bool hasHotel;

  const Booking({
    required this.ref,
    required this.title,
    required this.destination,
    required this.kind,
    required this.image,
    required this.start,
    required this.end,
    required this.travelers,
    required this.status,
    required this.total,
    this.tourId,
    this.hasFlight = true,
    this.hasHotel = true,
  });
}

/// The trip currently going through checkout.
class BookingDraft {
  final LText kind;
  final LText title;
  final LText destination;
  final String image;
  final DateTime start;
  final DateTime end;
  final int base; // per traveler
  int flights; // per traveler (editable in the summary step)
  final int taxes; // per traveler
  final String? tourId;
  bool hasFlight;
  final bool hasHotel;
  int travelers;
  String? promo;
  int discount;

  BookingDraft({
    required this.kind,
    required this.title,
    required this.destination,
    required this.image,
    required this.start,
    required this.end,
    required this.base,
    this.flights = 0,
    this.taxes = 0,
    this.tourId,
    this.hasFlight = false,
    this.hasHotel = true,
    this.travelers = 1,
    this.promo,
    this.discount = 0,
  });

  int get subtotal => (base + flights + taxes) * travelers;
  int get total {
    final t = subtotal - discount;
    return t < 0 ? 0 : t;
  }
}

class Traveler {
  String name;
  String passport;
  String dob;
  String email;
  String phone;
  Traveler({this.name = '', this.passport = '', this.dob = '', this.email = '', this.phone = ''});
}

class ChecklistItem {
  final LText? label;
  final String? custom;
  final int section; // 0 = before you go, 1 = pack and prepare
  bool done;
  ChecklistItem({this.label, this.custom, required this.section, this.done = false});
}

class TripPlan {
  final String destinationId;
  final int days;
  final DateTime start;
  final int budget;
  final int flights;
  final int stay;
  final int food;
  final int activities;
  final List<ItineraryDay> items;

  const TripPlan({
    required this.destinationId,
    required this.days,
    required this.start,
    required this.budget,
    required this.flights,
    required this.stay,
    required this.food,
    required this.activities,
    required this.items,
  });

  int get estimate => flights + stay + food + activities;
  DateTime get end => start.add(Duration(days: days - 1));
}

class ChatMessage {
  final bool fromUser;
  final LText? text;
  final String? raw;
  final TripPlan? plan;
  const ChatMessage({required this.fromUser, this.text, this.raw, this.plan});
}

class SearchFilters {
  final double minBudget;
  final double maxBudget;
  final DateTime? start;
  final DateTime? end;
  final String type; // all | group | solo
  final double minRating;

  const SearchFilters({
    this.minBudget = 500,
    this.maxBudget = 5000,
    this.start,
    this.end,
    this.type = 'all',
    this.minRating = 0,
  });

  bool get isDefault =>
      minBudget == 500 && maxBudget == 5000 && start == null && end == null && type == 'all' && minRating == 0;
}
