import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app/providers/app_state.dart';
import '../app/theme/app_theme.dart';

class TicketScreen extends ConsumerWidget {
  const TicketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(purchasedTicketsProvider);
    final ticket = tickets.isEmpty ? null : tickets.first;

    if (ticket == null) {
      return const Scaffold(
        body: Center(child: Text('Нет активных билетов')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Ваш билет')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: const BoxDecoration(
                    color: AppColors.coral,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(22)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CITYPULSE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        ticket.eventTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Text(
                        ticket.venue,
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${ticket.startAt.day}.${ticket.startAt.month}.${ticket.startAt.year} · '
                        '${ticket.startAt.hour}:${ticket.startAt.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: AppColors.mutedLight),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: 'CP|${ticket.id}|${ticket.eventId}|paid',
                          version: QrVersions.auto,
                          size: 210,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Места: ${ticket.seats.join(', ')}',
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${ticket.total} ₸',
                        style: const TextStyle(color: AppColors.mutedLight),
                      ),
                      const SizedBox(height: 14),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.offline_bolt_outlined, size: 18),
                          SizedBox(width: 6),
                          Text('Доступен офлайн'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
