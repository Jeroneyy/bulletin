import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../models/advisory_model.dart';
import '../common/gradient_button.dart';

class AdvisoryForm extends StatefulWidget {
  final AdvisoryModel? advisory;
  final Function(AdvisoryModel) onSave;
  const AdvisoryForm({super.key, this.advisory, required this.onSave});
  @override
  State<AdvisoryForm> createState() => _AdvisoryFormState();
}

class _AdvisoryFormState extends State<AdvisoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _contentC = TextEditingController();
  String _type = 'General';
  String _severity = 'low';
  DateTime _effectiveFrom = DateTime.now();
  DateTime? _effectiveUntil;
  bool _isActive = true;
  bool _isPublished = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.advisory != null) {
      _titleC.text = widget.advisory!.title;
      _contentC.text = widget.advisory!.content;
      _type = widget.advisory!.type;
      _severity = widget.advisory!.severity;
      _effectiveFrom = widget.advisory!.effectiveFrom;
      _effectiveUntil = widget.advisory!.effectiveUntil;
      _isActive = widget.advisory!.isActive;
      _isPublished = widget.advisory!.isPublished;
    }
  }

  @override
  void dispose() { _titleC.dispose(); _contentC.dispose(); super.dispose(); }

  Color _sevColor(String s) {
    switch (s) {
      case 'critical': return AppTheme.tertiary;
      case 'high': return const Color(0xFFEF4444);
      case 'medium': return AppTheme.amber;
      default: return AppTheme.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.advisory != null;
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: Container(
        width: 520,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _header(isEdit),
          Flexible(child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(key: _formKey, child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(controller: _titleC, decoration: const InputDecoration(labelText: 'Title'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                TextFormField(controller: _contentC, decoration: const InputDecoration(labelText: 'Content', alignLabelWithHint: true), maxLines: 5, validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: AppConstants.advisoryTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
                const SizedBox(height: 16),
                Text('Severity', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: AppConstants.advisorySeverities.map((s) => ChoiceChip(
                  label: Text(s[0].toUpperCase() + s.substring(1)),
                  selected: _severity == s,
                  onSelected: (_) => setState(() => _severity = s),
                  selectedColor: _sevColor(s).withValues(alpha: 0.2),
                )).toList()),
                const SizedBox(height: 16),
                _dateTile('Effective From', _effectiveFrom, (d) => setState(() => _effectiveFrom = d)),
                _dateTileOptional('Effective Until', _effectiveUntil, (d) => setState(() => _effectiveUntil = d), () => setState(() => _effectiveUntil = null)),
                SwitchListTile(title: const Text('Active'), value: _isActive, onChanged: (v) => setState(() => _isActive = v), contentPadding: EdgeInsets.zero),
                SwitchListTile(title: const Text('Publish'), value: _isPublished, onChanged: (v) => setState(() => _isPublished = v), contentPadding: EdgeInsets.zero),
              ],
            )),
          )),
          _actions(isEdit),
        ]),
      ),
    );
  }

  Widget _header(bool isEdit) => Container(
    padding: const EdgeInsets.all(20),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
    child: Row(children: [Text(isEdit ? 'Edit Advisory' : 'New Advisory', style: Theme.of(context).textTheme.headlineMedium), const Spacer(), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))]),
  );

  Widget _actions(bool isEdit) => Container(
    padding: const EdgeInsets.all(20),
    decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppTheme.border))),
    child: Row(children: [
      Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
      const SizedBox(width: 12),
      Expanded(child: GradientButton(label: isEdit ? 'Update' : 'Create', isLoading: _saving, onPressed: _save)),
    ]),
  );

  Widget _dateTile(String label, DateTime date, ValueChanged<DateTime> onPick) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(DateFormat('MMM dd, yyyy').format(date)),
    trailing: const Icon(Icons.calendar_today_outlined, size: 20),
    onTap: () async { final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime(2030)); if (d != null) onPick(d); },
  );

  Widget _dateTileOptional(String label, DateTime? date, ValueChanged<DateTime> onPick, VoidCallback onClear) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(date != null ? DateFormat('MMM dd, yyyy').format(date) : 'Not set'),
    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
      if (date != null) IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: onClear),
      const Icon(Icons.calendar_today_outlined, size: 20),
    ]),
    onTap: () async { final d = await showDatePicker(context: context, initialDate: date ?? _effectiveFrom, firstDate: _effectiveFrom, lastDate: DateTime(2030)); if (d != null) onPick(d); },
  );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final a = widget.advisory?.copyWith(
      title: _titleC.text.trim(), content: _contentC.text.trim(), type: _type, severity: _severity,
      effectiveFrom: _effectiveFrom, effectiveUntil: _effectiveUntil, clearUntil: _effectiveUntil == null,
      isActive: _isActive, isPublished: _isPublished, updatedAt: now,
    ) ?? AdvisoryModel(
      id: '', title: _titleC.text.trim(), content: _contentC.text.trim(), type: _type, severity: _severity,
      effectiveFrom: _effectiveFrom, effectiveUntil: _effectiveUntil,
      authorId: '', authorName: '', isActive: _isActive, isPublished: _isPublished, createdAt: now, updatedAt: now,
    );
    widget.onSave(a);
    Navigator.pop(context);
  }
}
