import 'package:go_router/go_router.dart';

import '../models/event.dart';
import '../../features/home_screen.dart';
import '../../features/event_detail_screen.dart';
import '../../features/seat_selection_screen.dart';
import '../../features/payment_screen.dart';
import '../../features/ticket_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/event/:id',
      builder: (context, state) {
        final event = state.extra as CityEvent?;
        return EventDetailScreen(event: event);
      },
    ),
    GoRoute(
      path: '/seats/:id',
      builder: (context, state) {
        final event = state.extra as CityEvent?;
        return SeatSelectionScreen(event: event);
      },
    ),
    GoRoute(
      path: '/payment/:id',
      builder: (context, state) {
        final event = state.extra as CityEvent?;
        return PaymentScreen(event: event);
      },
    ),
    GoRoute(
      path: '/ticket/:id',
      builder: (context, state) => const TicketScreen(),
    ),
  ],
);
