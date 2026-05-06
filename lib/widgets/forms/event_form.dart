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
  String _category = 'Community';
  DateTime _eventDate = DateTime.now().add(const Duration(days: 1));
  DateTime? _eventEndDate;
  bool _isPublished = true;
  bool _saving = false;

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
    }
  }

  @override
  void dispose() { _titleC.dispose(); _descC.dispose(); _locC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.event != null;
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl), side: const BorderSide(color: AppTheme.border)),
      child: Container(
        width: 520,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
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
      isPublished: _isPublished, updatedAt: now,
    ) ?? EventModel(
      id: '', title: _titleC.text.trim(), description: _descC.text.trim(), location: _locC.text.trim(),
      category: _category, eventDate: _eventDate, eventEndDate: _eventEndDate,
      authorId: '', authorName: '', isPublished: _isPublished, createdAt: now, updatedAt: now,
    );
    widget.onSave(e);
    Navigator.pop(context);
  }
}
