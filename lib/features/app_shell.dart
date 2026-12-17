import 'package:material_ui/material_ui.dart';

import '../app/theme/app_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const _StaticAffiche(),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Container(
          height: 64,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavItem(
                label: 'Афиша',
                icon: Icons.explore_outlined,
                activeIcon: Icons.explore,
                active: index == 0,
                onTap: () => setState(() => index = 0),
              ),
              _NavItem(
                label: 'Карта',
                icon: Icons.map_outlined,
                activeIcon: Icons.map,
                active: index == 1,
                onTap: () => setState(() => index = 1),
              ),
              _NavItem(
                label: 'Билеты',
                icon: Icons.confirmation_number_outlined,
                activeIcon: Icons.confirmation_number,
                active: index == 2,
                onTap: () => setState(() => index = 2),
              ),
              _NavItem(
                label: 'Профиль',
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                active: index == 3,
                onTap: () => setState(() => index = 3),
              ),
            ],
          ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StaticAffiche extends StatelessWidget {
  const _StaticAffiche();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              'Астана',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Куда пойдём',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 16),
            const _AfficheCard(
              title: 'Лебединое озеро',
              meta: '19 дек · Астанинская опера · от 4500 ₸',
            ),
            const SizedBox(height: 12),
            const _AfficheCard(
              title: 'Qazaq Jazz Night',
              meta: '17 дек · Qazaq Concert Hall · от 6000 ₸',
            ),
            const SizedBox(height: 12),
            const _AfficheCard(
              title: 'Музей будущего для детей',
              meta: '17 дек · Museum of Future · от 2500 ₸',
            ),
          ],
        ),
      ),
    );
  }
}

class _AfficheCard extends StatelessWidget {
  const _AfficheCard({required this.title, required this.meta});

  final String title;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(meta),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? AppColors.coral.withValues(alpha: 0.13)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                active ? activeIcon : icon,
                color: active ? AppColors.coral : null,
                size: 21,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: active ? AppColors.coral : null,
                  fontSize: 10,
                  fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
