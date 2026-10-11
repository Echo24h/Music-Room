import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/errors/error_mapper.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';

/// What creates the event: MyEventsStore.create, passed in so the sheet does
/// not depend on the store.
typedef CreateEvent = Future<EventSummary> Function({
  required String name,
  required String description,
  required EventVisibility visibility,
  required VoteLicense voteLicense,
  required DateTime startsAt,
  required DateTime endsAt,
});

/// Opens the "new event" form from the bottom of the screen. Returns the
/// created event, or null when the user closed the form. [now] sets the
/// default times; a parameter for tests.
Future<EventSummary?> showCreateEventSheet(
  BuildContext context,
  CreateEvent create, {
  DateTime Function() now = DateTime.now,
}) {
  return showModalBottomSheet<EventSummary>(
    context: context,
    // Grows above the keyboard instead of being hidden by it, and lets the
    // form, taller than a playlist's, use the screen's height.
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => CreateEventSheet(create: create, now: now),
  );
}

class CreateEventSheet extends StatefulWidget {
  final CreateEvent create;
  final DateTime Function() now;

  /// The app's own limits: the server sets none, but these have to fit a row
  /// and an info page.
  static const maxNameLength = 100;
  static const maxDescriptionLength = 500;

  /// How long a new event lasts unless the user picks an end.
  static const defaultLength = Duration(hours: 3);

  const CreateEventSheet({super.key, required this.create, this.now = DateTime.now});

  @override
  State<CreateEventSheet> createState() => _CreateEventSheetState();
}

class _CreateEventSheetState extends State<CreateEventSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();

  // The server's defaults.
  EventVisibility _visibility = EventVisibility.public;
  VoteLicense _voteLicense = VoteLicense.everyone;

  late DateTime _start;
  late DateTime _end;

  bool _busy = false;

  /// Why the times are refused, checked on Create.
  String? _timesError;
  String? _error;

  @override
  void initState() {
    super.initState();
    // The next full hour: a round time, and not already started.
    final now = widget.now();
    _start = DateTime(now.year, now.month, now.day, now.hour + 1);
    _end = _start.add(CreateEventSheet.defaultLength);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Moving the start moves the end with it, keeping the length: picking
  /// another day should not leave the end on the old one.
  void _setStart(DateTime start) {
    final length = _end.isAfter(_start) ? _end.difference(_start) : CreateEventSheet.defaultLength;
    setState(() {
      _start = start;
      _end = start.add(length);
      _timesError = null;
    });
  }

  void _setEnd(DateTime end) {
    setState(() {
      _end = end;
      _timesError = null;
    });
  }

  Future<void> _pickDate(DateTime current, ValueChanged<DateTime> set) async {
    final today = DateUtils.dateOnly(widget.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(today) ? today : current,
      firstDate: today,
      lastDate: today.add(const Duration(days: 2 * 365)),
    );
    if (picked != null) {
      set(DateTime(picked.year, picked.month, picked.day, current.hour, current.minute));
    }
  }

  Future<void> _pickTime(DateTime current, ValueChanged<DateTime> set) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (picked != null) {
      set(DateTime(current.year, current.month, current.day, picked.hour, picked.minute));
    }
  }

  /// The server checks the same two rules; checking here first says which
  /// field is wrong. A start in the past is fine: the event starts now.
  String? _checkTimes() {
    if (!_end.isAfter(_start)) {
      return 'The event must end after it starts.';
    }
    if (!_end.isAfter(widget.now())) {
      return 'The event must end in the future.';
    }
    return null;
  }

  Future<void> _submit() async {
    final timesError = _checkTimes();
    final valid = _formKey.currentState!.validate();
    setState(() => _timesError = timesError);
    if (!valid || timesError != null) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final created = await widget.create(
        name: _name.text.trim(),
        description: _description.text.trim(),
        visibility: _visibility,
        voteLicense: _voteLicense,
        startsAt: _start,
        endsAt: _end,
      );
      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } catch (rawError) {
      if (mounted) {
        final error = ErrorMapper.from(rawError);
        setState(() {
          _busy = false;
          _error = switch (error) {
            NetworkError() => 'Cannot reach the server. Check your connection.',
            InvalidInputError(:final message) => message,
            UnauthorizedError(:final message) => message,
            _ => 'The event could not be created.',
          };
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final errorStyle = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error);
    final error = _error;
    final timesError = _timesError;
    return PopScope(
      canPop: !_busy, // no closing while the request runs
      child: Padding(
        // Keeps the form above the on-screen keyboard.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('New event', style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  enabled: !_busy,
                  autofocus: true,
                  maxLength: CreateEventSheet.maxNameLength,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Give your event a name.' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _description,
                  enabled: !_busy,
                  maxLength: CreateEventSheet.maxDescriptionLength,
                  minLines: 1,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                _WhenRow(
                  label: 'Starts',
                  keyPrefix: 'starts',
                  at: _start,
                  onDate: _busy ? null : () => _pickDate(_start, _setStart),
                  onTime: _busy ? null : () => _pickTime(_start, _setStart),
                ),
                const SizedBox(height: 8),
                _WhenRow(
                  label: 'Ends',
                  keyPrefix: 'ends',
                  at: _end,
                  onDate: _busy ? null : () => _pickDate(_end, _setEnd),
                  onTime: _busy ? null : () => _pickTime(_end, _setEnd),
                ),
                if (timesError != null) ...[
                  const SizedBox(height: 8),
                  Text(timesError, style: errorStyle),
                ],
                const SizedBox(height: 16),
                Text('Who can see it', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<EventVisibility>(
                  segments: [
                    for (final v in EventVisibility.values)
                      ButtonSegment(value: v, label: Text(v.label)),
                  ],
                  selected: {_visibility},
                  onSelectionChanged:
                      _busy ? null : (picked) => setState(() => _visibility = picked.single),
                ),
                const SizedBox(height: 4),
                Text(_visibility.description, style: hint),
                const SizedBox(height: 16),
                Text('Who can vote', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<VoteLicense>(
                  segments: [
                    for (final l in VoteLicense.values)
                      ButtonSegment(value: l, label: Text(l.label)),
                  ],
                  selected: {_voteLicense},
                  onSelectionChanged:
                      _busy ? null : (picked) => setState(() => _voteLicense = picked.single),
                ),
                if (error != null) ...[
                  const SizedBox(height: 16),
                  Text(error, style: errorStyle),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Starts  [Sat 15 Oct]  [21:00]": a label and two buttons that open the
/// date and time pickers. Keys `<keyPrefix>-date` and `<keyPrefix>-time`.
class _WhenRow extends StatelessWidget {
  final String label;
  final String keyPrefix;
  final DateTime at;
  final VoidCallback? onDate;
  final VoidCallback? onTime;

  const _WhenRow({
    required this.label,
    required this.keyPrefix,
    required this.at,
    required this.onDate,
    required this.onTime,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Text(label, style: Theme.of(context).textTheme.titleSmall),
        ),
        Expanded(
          child: OutlinedButton.icon(
            key: Key('$keyPrefix-date'),
            onPressed: onDate,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(DateFormat('EEE d MMM y').format(at)),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          key: Key('$keyPrefix-time'),
          onPressed: onTime,
          icon: const Icon(Icons.schedule, size: 18),
          label: Text(DateFormat('HH:mm').format(at)),
        ),
      ],
    );
  }
}
