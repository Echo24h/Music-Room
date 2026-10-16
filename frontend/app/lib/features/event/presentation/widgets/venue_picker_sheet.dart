import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:app/core/location/position_source.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/features/event/presentation/widgets/venue_map.dart';

/// Where a place-and-time event counts votes from: tap the map, or type the
/// coordinates, or take the phone's position; then pick how far from it.
/// Closes with the venue, or null when dismissed.
///
/// The map is OpenStreetMap's tiles, which need the internet; the
/// coordinates work without them.
class VenuePickerSheet extends StatefulWidget {
  /// The venue to start from; the phone's position, or Paris, without one.
  final EventVenue? initial;
  final PositionSource positions;

  /// Off in tests, which have no network for the tiles.
  final bool showMap;

  const VenuePickerSheet({
    super.key,
    required this.positions,
    this.initial,
    this.showMap = true,
  });

  @override
  State<VenuePickerSheet> createState() => _VenuePickerSheetState();
}

class _VenuePickerSheetState extends State<VenuePickerSheet> {
  static const _paris = LatLng(48.8566, 2.3522);

  final _map = MapController();
  late LatLng _point;
  late int _radius;
  late final _latitude = TextEditingController();
  late final _longitude = TextEditingController();
  bool _locating = false;

  /// The typed coordinates are not a place: Save waits for them.
  String? _error;

  /// "Use my position" found none: said, but the venue shown can still be
  /// saved.
  String? _notice;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _point = initial == null ? _paris : LatLng(initial.latitude, initial.longitude);
    _radius = initial?.radiusMeters ?? venueRadii[1];
    _fillFields();
  }

  @override
  void dispose() {
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  void _fillFields() {
    _latitude.text = _point.latitude.toStringAsFixed(5);
    _longitude.text = _point.longitude.toStringAsFixed(5);
  }

  /// From the map or the phone: the fields follow, and the map too.
  void _moveTo(LatLng point) {
    setState(() {
      _point = point;
      _error = null;
      _notice = null;
      _fillFields();
    });
    if (widget.showMap) {
      _map.move(point, _map.camera.zoom);
    }
  }

  /// From the fields: the map follows once both are valid coordinates.
  void _typed() {
    final latitude = double.tryParse(_latitude.text.trim());
    final longitude = double.tryParse(_longitude.text.trim());
    final valid =
        latitude != null && longitude != null && latitude.abs() <= 90 && longitude.abs() <= 180;
    setState(() => _error = valid ? null : 'Latitude -90 to 90, longitude -180 to 180.');
    if (valid) {
      _point = LatLng(latitude, longitude);
      if (widget.showMap) {
        _map.move(_point, _map.camera.zoom);
      }
    }
  }

  Future<void> _useMyPosition() async {
    setState(() => _locating = true);
    final at = await widget.positions.current();
    if (!mounted) {
      return;
    }
    setState(() => _locating = false);
    if (at == null) {
      setState(() => _notice = 'Your position is not available.');
      return;
    }
    _moveTo(LatLng(at.latitude, at.longitude));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Where votes count from', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text('Tap the map, type the coordinates, or use your position.', style: hint),
              const SizedBox(height: 12),
              if (widget.showMap)
                VenueMap(
                  point: _point,
                  radiusMeters: _radius,
                  controller: _map,
                  onTap: _moveTo,
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _latitude,
                      decoration: const InputDecoration(labelText: 'Latitude'),
                      keyboardType:
                          const TextInputType.numberWithOptions(signed: true, decimal: true),
                      onChanged: (_) => _typed(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _longitude,
                      decoration: const InputDecoration(labelText: 'Longitude'),
                      keyboardType:
                          const TextInputType.numberWithOptions(signed: true, decimal: true),
                      onChanged: (_) => _typed(),
                    ),
                  ),
                ],
              ),
              if ((_error ?? _notice) != null) ...[
                const SizedBox(height: 4),
                Text(_error ?? _notice!,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _locating ? null : _useMyPosition,
                  icon: const Icon(Icons.my_location),
                  label: Text(_locating ? 'Locating…' : 'Use my position'),
                ),
              ),
              const SizedBox(height: 4),
              Text('How far from it', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: [
                  for (final r in venueRadii)
                    ButtonSegment(value: r, label: Text(r < 1000 ? '$r m' : '${r ~/ 1000} km')),
                ],
                selected: {_radius},
                onSelectionChanged: (picked) => setState(() => _radius = picked.single),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _error != null
                    ? null
                    : () => Navigator.of(context).pop<EventVenue>((
                          latitude: _point.latitude,
                          longitude: _point.longitude,
                          radiusMeters: _radius,
                        )),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
