import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../models/event_model.dart';
import '../common/gradient_button.dart';

class EventForm extends StatefulWidget {
  final EventModel? event;
  final Function(EventModel) onSave;

  const EventForm({super.key, this.event, required this.onSave});

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _descC = TextEditingController();
  final _locC = TextEditingController();
  final _customAttendeeC = TextEditingController();
  String _category = 'Community';
  DateTime _eventDate = DateTime.now().add(const Duration(days: 1));
  DateTime? _eventEndDate;
  bool _isPublished = true;
  bool _saving = false;
  List<String> _targetAttendees = [];

  @override
  void initState() {
    super.initState();
    if (widget.event != null) {
      final e = widget.event!;
      _titleC.text = e.title;
      _descC.text = e.description;
      _locC.text = e.location;
      _category = e.category;
      _eventDate = e.eventDate;
      _eventEndDate = e.eventEndDate;
      _isPublished = e.isPublished;
      _targetAttendees = List<String>.from(e.targetAttendees);
    }
  }

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    _locC.dispose();
    _customAttendeeC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.event != null;
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl), side: const BorderSide(color: AppTheme.border)),
      child: Container(
        width: 560,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
            child: Row(children: [Text(isEdit ? 'Edit Event' : 'New Event', style: Theme.of(context).textTheme.headlineMedium), const Spacer(), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))]),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextFormField(controller: _titleC, decoration: const InputDecoration(labelText: 'Event Title'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                TextFormField(controller: _descC, decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true), maxLines: 4, validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                TextFormField(controller: _locC, decoration: const InputDecoration(labelText: 'Location'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: AppConstants.eventCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 16),
                // Event date
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Event Date & Time'),
                  subtitle: Text(DateFormat('MMM dd, yyyy — hh:mm a').format(_eventDate)),
                  trailing: const Icon(Icons.calendar_today_outlined, size: 20),
                  onTap: () => _pickDateTime(isStart: true),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('End Date & Time (optional)'),
                  subtitle: Text(_eventEndDate != null ? DateFormat('MMM dd, yyyy — hh:mm a').format(_eventEndDate!) : 'Not set'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (_eventEndDate != null) IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => setState(() => _eventEndDate = null)),
                    const Icon(Icons.calendar_today_outlined, size: 20),
                  ]),
                  onTap: () => _pickDateTime(isStart: false),
                ),
                const SizedBox(height: 16),

                // ── Target Attendees Section ──
                _buildAttendeesSection(),

                const SizedBox(height: 8),
                SwitchListTile(title: const Text('Publish immediately'), value: _isPublished, onChanged: (v) => setState(() => _isPublished = v), contentPadding: EdgeInsets.zero),
              ])),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppTheme.border))),
            child: Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
              const SizedBox(width: 12),
              Expanded(child: GradientButton(label: isEdit ? 'Update' : 'Create', isLoading: _saving, onPressed: _save)),
            ]),
          ),
        ]),
      ),
    );
  }

  /// Builds the target attendees selection section with preset chips and custom entry.
  Widget _buildAttendeesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.people_outline, size: 18, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text('Target Attendees', style: Theme.of(context).textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Select who should attend this event. Leave empty for open to all.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),

        // Preset chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.eventAttendeeGroups.map((group) {
            final isSelected = _targetAttendees.contains(group);
            return FilterChip(
              label: Text(group),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _targetAttendees.add(group);
                  } else {
                    _targetAttendees.remove(group);
                  }
                });
              },
              selectedColor: AppTheme.primary.withValues(alpha: 0.2),
              checkmarkColor: AppTheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 13,
              ),
              side: BorderSide(
                color: isSelected
                    ? AppTheme.primary.withValues(alpha: 0.4)
                    : AppTheme.border,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),

        // Custom attendee input
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _customAttendeeC,
                decoration: InputDecoration(
                  hintText: 'Add custom group or name...',
                  prefixIcon: const Icon(Icons.person_add_outlined, size: 18),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                ),
                onSubmitted: (_) => _addCustomAttendee(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addCustomAttendee,
              icon: const Icon(Icons.add_circle_outline),
              color: AppTheme.primary,
              tooltip: 'Add attendee',
            ),
          ],
        ),

        // Selected attendees display
        if (_targetAttendees.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.group, size: 16, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Selected Attendees (${_targetAttendees.length})',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => setState(() => _targetAttendees.clear()),
                      child: Text(
                        'Clear All',
                        style: TextStyle(
                          color: AppTheme.tertiary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _targetAttendees.map((attendee) {
                    // Check if this is a custom (non-preset) attendee
                    final isCustom = !AppConstants.eventAttendeeGroups.contains(attendee);
                    return Chip(
                      label: Text(attendee, style: const TextStyle(fontSize: 12)),
                      deleteIcon: const Icon(Icons.close, size: 14),
                      onDeleted: () => setState(() => _targetAttendees.remove(attendee)),
                      backgroundColor: isCustom
                          ? AppTheme.amber.withValues(alpha: 0.15)
                          : AppTheme.primary.withValues(alpha: 0.12),
                      side: BorderSide(
                        color: isCustom
                            ? AppTheme.amber.withValues(alpha: 0.3)
                            : AppTheme.primary.withValues(alpha: 0.25),
                      ),
                      labelStyle: TextStyle(
                        color: isCustom ? AppTheme.amber : AppTheme.primaryLight,
                        fontWeight: FontWeight.w500,
                      ),
                      deleteIconColor: isCustom ? AppTheme.amber : AppTheme.primaryLight,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _addCustomAttendee() {
    final text = _customAttendeeC.text.trim();
    if (text.isNotEmpty && !_targetAttendees.contains(text)) {
      setState(() {
        _targetAttendees.add(text);
        _customAttendeeC.clear();
      });
    }
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final date = await showDatePicker(context: context, initialDate: isStart ? _eventDate : (_eventEndDate ?? _eventDate), firstDate: DateTime(2020), lastDate: DateTime(2030));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(isStart ? _eventDate : (_eventEndDate ?? _eventDate)));
    if (time == null) return;
    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() { if (isStart) { _eventDate = dt; } else { _eventEndDate = dt; } });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final e = widget.event?.copyWith(
      title: _titleC.text.trim(), description: _descC.text.trim(), location: _locC.text.trim(),
      category: _category, eventDate: _eventDate, eventEndDate: _eventEndDate, clearEndDate: _eventEndDate == null,
      targetAttendees: _targetAttendees,
      isPublished: _isPublished, updatedAt: now,
    ) ?? EventModel(
      id: '', title: _titleC.text.trim(), description: _descC.text.trim(), location: _locC.text.trim(),
      category: _category, eventDate: _eventDate, eventEndDate: _eventEndDate,
      targetAttendees: _targetAttendees,
      authorId: '', authorName: '', isPublished: _isPublished, createdAt: now, updatedAt: now,
    );
    widget.onSave(e);
    Navigator.pop(context);
  }
}
