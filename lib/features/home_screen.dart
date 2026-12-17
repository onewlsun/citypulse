import 'package:material_ui/material_ui.dart';
import '../app/data/mock_events.dart';
import '../app/models/event.dart';
import '../app/theme/app_theme.dart';
import 'event_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  EventCategory? category;
  String query = '';
  int selectedDate = 2;

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = query.toLowerCase();
    final selectedDay = 19 + selectedDate;
    final events = mockEvents.where((event) {
      final categoryMatches =
          category == null || event.category == category;
      final dateMatches = event.startAt.day == selectedDay;
      final queryMatches = normalizedQuery.isEmpty ||
          '${event.title} ${event.venue} ${event.district}'
              .toLowerCase()
              .contains(normalizedQuery);
      return categoryMatches && dateMatches && queryMatches;
    }).toList();
    final featured = events.isNotEmpty
        ? events.reduce(
            (first, second) =>
                first.popularity >= second.popularity ? first : second,
          )
        : mockEvents.firstWhere(
            (event) => event.startAt.day == selectedDay,
            orElse: () => mockEvents.first,
          );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CITYPULSE',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppColors.coral,
                                  letterSpacing: 2.2,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Астана',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      child: const Icon(Icons.person_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Куда пойдём',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (value) => setState(() => query = value),
                  decoration: const InputDecoration(
                    hintText: 'Событие, место или район',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 68,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (var i = 0; i < 6; i++)
                        _DateChip(
                          day: const ['СБ', 'ВС', 'ПН', 'ВТ', 'СР', 'ЧТ'][i],
                          date: '${19 + i}',
                          active: selectedDate == i,
                          onTap: () => setState(() => selectedDate = i),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _FeaturedCard(event: featured),
                const SizedBox(height: 18),
                Text(
                  'По настроению',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 112,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _MoodCard(
                        label: 'Шумно',
                        symbol: '♫',
                        color: const Color(0xFFC97891),
                        mood: EventMood.loud,
                        onTap: _openMood,
                      ),
                      _MoodCard(
                        label: 'Спокойно',
                        symbol: '☾',
                        color: const Color(0xFFDDAFC0),
                        mood: EventMood.quiet,
                        onTap: _openMood,
                      ),
                      _MoodCard(
                        label: 'Свидание',
                        symbol: '♡',
                        color: const Color(0xFFD4A7B4),
                        mood: EventMood.date,
                        onTap: _openMood,
                      ),
                      _MoodCard(
                        label: 'С детьми',
                        symbol: '✦',
                        color: const Color(0xFFE2C3CB),
                        mood: EventMood.kids,
                        onTap: _openMood,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Популярные сейчас',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _CategoryPill(
                        label: 'Все',
                        active: category == null,
                        onTap: () => setState(() => category = null),
                      ),
                      ...EventCategory.values.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _CategoryPill(
                            label: item.label,
                            active: category == item,
                            onTap: () => setState(() => category = item),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (events.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      'По этому запросу ничего не найдено',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 640;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final event in events)
                            SizedBox(
                              width: compact
                                  ? constraints.maxWidth
                                  : (constraints.maxWidth - 12) / 2,
                              child: _EventCard(event: event),
                            ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openMood(EventMood mood) {
    final selectedDay = 19 + selectedDate;
    final matches = mockEvents
        .where(
          (event) =>
              event.startAt.day == selectedDay &&
              event.moods.contains(mood),
        )
        .toList();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Подборка вечера',
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ...matches.map(
              (event) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(event.title),
                subtitle: Text('${event.venue} · от ${event.priceFrom} ₸'),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EventDetailScreen(event: event),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.event});

  final CityEvent event;

  @override
  Widget build(BuildContext context) {
    final time =
        '${event.startAt.hour.toString().padLeft(2, '0')}:${event.startAt.minute.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.coral,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Выбор дня',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                time,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            event.title,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 24,
                ),
          ),
          const SizedBox(height: 5),
          Text(
            '${event.venue} · от ${event.priceFrom} ₸',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => EventDetailScreen(event: event),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.coral,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Посмотреть событие'),
          ),
        ],
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.day,
    required this.date,
    required this.active,
    required this.onTap,
  });

  final String day;
  final String date;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 56,
          decoration: BoxDecoration(
            color: active
                ? AppColors.coral
                : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active
                  ? AppColors.coral
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                day,
                style: TextStyle(
                  color: active ? Colors.white70 : null,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                date,
                style: TextStyle(
                  color: active ? Colors.white : null,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodCard extends StatelessWidget {
  const _MoodCard({
    required this.label,
    required this.symbol,
    required this.color,
    required this.mood,
    required this.onTap,
  });

  final String label;
  final String symbol;
  final Color color;
  final EventMood mood;
  final ValueChanged<EventMood> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: () => onTap(mood),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 120,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                symbol,
                style: const TextStyle(
                  color: AppColors.textLight,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.coral : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? AppColors.coral
                : Theme.of(context).colorScheme.outline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : AppColors.textLight,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final CityEvent event;

  @override
  Widget build(BuildContext context) {
    final date =
        '${event.startAt.day.toString().padLeft(2, '0')} ДЕК';
    final time =
        '${event.startAt.hour.toString().padLeft(2, '0')}:${event.startAt.minute.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EventDetailScreen(event: event),
        ),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 156,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$date · $time',
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Text(
              '${event.venue} · от ${event.priceFrom} ₸',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
