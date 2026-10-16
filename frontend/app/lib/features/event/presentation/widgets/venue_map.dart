import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// A place-and-time event's venue on an OpenStreetMap map: a pin, and the
/// circle votes count from. The venue picker moves it ([controller], [onTap]
/// with the point); the settings page shows it still, and a tap there means
/// "change the place" ([interactive] off: no panning inside a scrolling page).
///
/// The tiles need the internet.
class VenueMap extends StatelessWidget {
  final LatLng point;
  final int radiusMeters;
  final double height;
  final MapController? controller;
  final ValueChanged<LatLng>? onTap;
  final bool interactive;

  const VenueMap({
    super.key,
    required this.point,
    required this.radiusMeters,
    this.height = 220,
    this.controller,
    this.onTap,
    this.interactive = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final onTap = this.onTap;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          mapController: controller,
          options: MapOptions(
            initialCenter: point,
            initialZoom: 14,
            interactionOptions: InteractionOptions(
              flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
            ),
            onTap: onTap == null ? null : (_, tapped) => onTap(tapped),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // Who is asking, as OpenStreetMap's tile policy wants: it blocks
              // the template's com.example.app.
              userAgentPackageName: 'music-room.app',
            ),
            CircleLayer(circles: [
              CircleMarker(
                point: point,
                radius: radiusMeters.toDouble(),
                useRadiusInMeter: true,
                color: color.withValues(alpha: 0.15),
                borderColor: color,
                borderStrokeWidth: 2,
              ),
            ]),
            MarkerLayer(markers: [
              Marker(
                point: point,
                alignment: Alignment.topCenter,
                child: Icon(Icons.place, color: color, size: 36),
              ),
            ]),
            // OpenStreetMap's tile policy asks for it.
            const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
          ],
        ),
      ),
    );
  }
}
