import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../app/data/mock_events.dart';
import '../app/theme/app_theme.dart';

class CityMapScreen extends StatelessWidget {
  const CityMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Пульс города')),
      body: Stack(
        children: [
          FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(51.1694, 71.4491),
              initialZoom: 11,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'kz.citypulse.citypulse',
              ),
              CircleLayer(
                circles: mockEvents
                    .map(
                      (event) => CircleMarker(
                        point: LatLng(event.latitude, event.longitude),
                        radius: 18 + event.popularity / 5,
                        useRadiusInMeter: false,
                        color: AppColors.coral.withValues(alpha: 0.24),
                        borderColor: AppColors.coral,
                        borderStrokeWidth: 2,
                      ),
                    )
                    .toList(),
              ),
              MarkerLayer(
                markers: mockEvents
                    .map(
                      (event) => Marker(
                        point: LatLng(event.latitude, event.longitude),
                        width: 44,
                        height: 44,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.coral,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${event.popularity}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Карты и карта мест могут не загружаться в Chrome из-за сетевых ограничений. Для точного отображения используйте Android или iOS.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
