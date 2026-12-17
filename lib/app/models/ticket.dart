class Ticket {
  const Ticket({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.venue,
    required this.startAt,
    required this.seats,
    required this.total,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final String venue;
  final DateTime startAt;
  final List<String> seats;
  final int total;
}
