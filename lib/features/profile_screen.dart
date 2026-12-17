import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/providers/app_state.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  child: Icon(Icons.person, size: 34),
                ),
                SizedBox(height: 12),
                Text(
                  'Гостевой режим',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 4),
                Text('Войдите, чтобы синхронизировать билеты'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Вход',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Email или телефон',
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: null,
            child: Text('Войти через Supabase'),
          ),
          const SizedBox(height: 20),
          const Text(
            'Язык интерфейса',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ru', label: Text('RU')),
              ButtonSegment(value: 'kk', label: Text('ҚАЗ')),
              ButtonSegment(value: 'en', label: Text('EN')),
            ],
            selected: {locale},
            onSelectionChanged: (value) =>
                ref.read(localeProvider.notifier).setLocale(value.first),
          ),
        ],
      ),
    );
  }
}
