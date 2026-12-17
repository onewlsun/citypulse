import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/event.dart';
import '../models/ticket.dart';

class StringNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

class LocaleNotifier extends Notifier<String> {
  @override
  String build() => 'ru';

  void setLocale(String value) => state = value;
}

class StringSetNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void setFavorites(Set<String> value) => state = value;
}

class TicketListNotifier extends Notifier<List<Ticket>> {
  @override
  List<Ticket> build() => <Ticket>[];

  void setTickets(List<Ticket> value) => state = value;
}

class CategoryNotifier extends Notifier<EventCategory?> {
  @override
  EventCategory? build() => null;

  void setCategory(EventCategory? value) => state = value;
}

class SeatSetNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void setSeats(Set<String> value) => state = value;
}

class HoldSecondsNotifier extends Notifier<int> {
  @override
  int build() => 600;

  void setSeconds(int value) => state = value;
}

final localeProvider =
    NotifierProvider<LocaleNotifier, String>(LocaleNotifier.new);
final favoriteIdsProvider =
    NotifierProvider<StringSetNotifier, Set<String>>(StringSetNotifier.new);
final purchasedTicketsProvider =
    NotifierProvider<TicketListNotifier, List<Ticket>>(TicketListNotifier.new);
final selectedCategoryProvider =
    NotifierProvider<CategoryNotifier, EventCategory?>(
  CategoryNotifier.new,
);
final searchQueryProvider =
    NotifierProvider<StringNotifier, String>(StringNotifier.new);
final selectedSeatsProvider =
    NotifierProvider<SeatSetNotifier, Set<String>>(SeatSetNotifier.new);
final holdSecondsProvider =
    NotifierProvider<HoldSecondsNotifier, int>(HoldSecondsNotifier.new);

Future<void> persistTickets(List<Ticket> tickets) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setStringList(
    'citypulse_tickets',
    tickets
        .map(
          (ticket) =>
              '${ticket.id}|${ticket.eventId}|${ticket.eventTitle}|${ticket.venue}|${ticket.startAt.toIso8601String()}|${ticket.seats.join(',')}|${ticket.total}',
        )
        .toList(),
  );
}
