enum EventCategory { concert, theatre, sport, exhibition, kids }

enum EventMood { loud, quiet, date, kids }

extension EventCategoryLabel on EventCategory {
  String get label => switch (this) {
        EventCategory.concert => 'Концерты',
        EventCategory.theatre => 'Театр',
        EventCategory.sport => 'Спорт',
        EventCategory.exhibition => 'Выставки',
        EventCategory.kids => 'Детям',
      };

  String get icon => switch (this) {
        EventCategory.concert => '♪',
        EventCategory.theatre => '◆',
        EventCategory.sport => '▲',
        EventCategory.exhibition => '◉',
        EventCategory.kids => '✦',
      };
}

class CityEvent {
  const CityEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.moods,
    required this.description,
    required this.venue,
    required this.district,
    required this.address,
    required this.startAt,
    required this.imageUrl,
    required this.priceFrom,
    required this.popularity,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String title;
  final EventCategory category;
  final List<EventMood> moods;
  final String description;
  final String venue;
  final String district;
  final String address;
  final DateTime startAt;
  final String imageUrl;
  final int priceFrom;
  final int popularity;
  final double latitude;
  final double longitude;
}
