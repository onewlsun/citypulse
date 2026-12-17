import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/data/mock_events.dart';
import '../app/models/event.dart';
import '../app/providers/app_state.dart';
import '../app/theme/app_theme.dart';
import 'payment_screen.dart';

class SeatSelectionScreen extends ConsumerStatefulWidget {
  const SeatSelectionScreen({super.key, required this.event});

  final CityEvent? event;

  @override
  ConsumerState<SeatSelectionScreen> createState() =>
      _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends ConsumerState<SeatSelectionScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final seconds = ref.read(holdSecondsProvider);
      if (seconds > 0) {
        ref.read(holdSecondsProvider.notifier).setSeconds(seconds - 1);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event ??
        mockEvents.firstWhere(
          (item) => item.id == Uri.base.pathSegments.last,
          orElse: () => mockEvents.first,
        );
    final seats = ref.watch(selectedSeatsProvider);
    final seconds = ref.watch(holdSecondsProvider);
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: const Text('Выбор мест')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(event.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.coral.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.coral),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined),
                const SizedBox(width: 8),
                Text('Бронь действует: $minutes:$remainder'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 28,
            margin: const EdgeInsets.symmetric(horizontal: 50),
            decoration: const BoxDecoration(
              color: AppColors.lime,
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(100)),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(6, (row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text('${row + 1}',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ),
                  ...List.generate(8, (column) {
                    final seat = '${row + 1}-${column + 1}';
                    final sold = const {'2-3', '3-6', '5-2', '6-7'}
                        .contains(seat);
                    final selected = seats.contains(seat);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: GestureDetector(
                        onTap: sold
                            ? null
                            : () {
                                final next = <String>{...seats};
                                if (selected) {
                                  next.remove(seat);
                                } else {
                                  next.add(seat);
                                }
                                ref
                                    .read(selectedSeatsProvider.notifier)
                                    .setSeats(next);
                                ref
                                    .read(holdSecondsProvider.notifier)
                                    .setSeconds(600);
                              },
                        child: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: sold
                                ? Colors.grey.withValues(alpha: 0.35)
                                : selected
                                    ? AppColors.coral
                                    : AppColors.surfaceElevatedDark,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: selected
                                  ? AppColors.coral
                                  : Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          child: sold
                              ? null
                              : Text(
                                  '${column + 1}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(color: AppColors.surfaceElevatedDark, text: 'Свободно'),
              SizedBox(width: 12),
              _Legend(color: AppColors.coral, text: 'Выбрано'),
              SizedBox(width: 12),
              _Legend(color: Colors.grey, text: 'Занято'),
            ],
          ),
          const SizedBox(height: 16),
          if (seats.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.group_add_outlined),
              label: const Text('Идём вместе: пригласить друзей'),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: ElevatedButton(
          onPressed: seats.isEmpty || seconds == 0
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PaymentScreen(event: event),
                    ),
                  ),
          child: Text(
            seats.isEmpty
                ? 'Выберите место'
                : 'К оплате · ${seats.length * event.priceFrom} ₸',
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
