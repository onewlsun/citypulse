import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/models/event.dart';
import '../app/models/ticket.dart';
import '../app/providers/app_state.dart';
import 'ticket_screen.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.event});

  final CityEvent? event;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool processing = false;
  bool testPayment = true;

  Future<void> completePayment(CityEvent event) async {
    setState(() => processing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final seats = ref.read(selectedSeatsProvider).toList()..sort();
    final total = seats.length * event.priceFrom;
    final ticket = Ticket(
      id: 'CP-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(999)}',
      eventId: event.id,
      eventTitle: event.title,
      venue: event.venue,
      startAt: event.startAt,
      seats: seats,
      total: total,
    );
    final tickets = <Ticket>[ticket, ...ref.read(purchasedTicketsProvider)];
    ref.read(purchasedTicketsProvider.notifier).setTickets(tickets);
    await persistTickets(tickets);
    ref.read(selectedSeatsProvider.notifier).setSeats(<String>{});

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const TicketScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final seats = ref.watch(selectedSeatsProvider).toList()..sort();
    final total = seats.fold<int>(0, (_, _) => event?.priceFrom ?? 0) *
        seats.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Оплата')),
      body: event == null
          ? const Center(child: Text('Событие недоступно'))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text('${seats.length} место: ${seats.join(', ')}'),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Тестовый платёж',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Заглушка имитирует подключение реального платёжного провайдера.',
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: testPayment,
                          onChanged: processing
                              ? null
                              : (value) => setState(() => testPayment = value),
                          title: const Text('Успешная тестовая оплата'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('К оплате',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    Text(
                      '$total ₸',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: ElevatedButton(
          onPressed: event == null || processing
              ? null
              : testPayment
                  ? () => completePayment(event)
                  : null,
          child: processing
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Оплатить тестово'),
        ),
      ),
    );
  }
}
