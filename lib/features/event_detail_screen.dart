import 'package:material_ui/material_ui.dart';
import '../app/data/mock_events.dart';
import '../app/models/event.dart';
import '../app/theme/app_theme.dart';
import 'seat_selection_screen.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.event});

  final CityEvent? event;

  @override
  Widget build(BuildContext context) {
    final resolved = event ??
        mockEvents.firstWhere(
          (item) => item.id == Uri.base.pathSegments.last,
          orElse: () => mockEvents.first,
        );
    final date =
        '${resolved.startAt.day}.${resolved.startAt.month}.${resolved.startAt.year}';
    final time =
        '${resolved.startAt.hour}:${resolved.startAt.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: const Text('Событие')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevatedDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    Icons.theater_comedy,
                    size: 90,
                    color: AppColors.coral.withValues(alpha: 0.75),
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.coral,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      resolved.category.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            resolved.title,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 20),
              const SizedBox(width: 8),
              Text('$date · $time'),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('${resolved.venue}, ${resolved.address}'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'О событии',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            resolved.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 22),
          const Text(
            'Схема зала',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Container(
            height: 150,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 170,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.lime,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(80)),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('СЦЕНА'),
                const SizedBox(height: 12),
                Text(
                  'Интерактивная схема доступна при выборе мест',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SeatSelectionScreen(event: resolved),
            ),
          ),
          child: Text('Выбрать места · от ${resolved.priceFrom} ₸'),
        ),
      ),
    );
  }
}
