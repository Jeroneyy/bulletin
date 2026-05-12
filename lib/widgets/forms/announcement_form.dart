import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../models/announcement_model.dart';
import '../../services/storage_service.dart';
import '../common/gradient_button.dart';

class AnnouncementForm extends StatefulWidget {
  final AnnouncementModel? announcement;
  final Function(AnnouncementModel) onSave;

  const AnnouncementForm({super.key, this.announcement, required this.onSave});

  @override
  State<AnnouncementForm> createState() => _AnnouncementFormState();
}

class _AnnouncementFormState extends State<AnnouncementForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _contentC = TextEditingController();
  String _category = 'General';
  String _priority = 'normal';
  bool _isPinned = false;
  bool _isPublished = true;
  String? _imageBase64;
  DateTime _effectiveFrom = DateTime.now();
  DateTime? _effectiveUntil;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.announcement != null) {
      final a = widget.announcement!;
      _titleC.text = a.title;
      _contentC.text = a.content;
      _category = a.category;
      _priority = a.priority;
      _isPinned = a.isPinned;
      _isPublished = a.isPublished;
      _imageBase64 = a.imageBase64;
      _effectiveFrom = a.effectiveFrom;
      _effectiveUntil = a.effectiveUntil;
    }
  }

  @override
  void dispose() { _titleC.dispose(); _contentC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.announcement != null;
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl), side: const BorderSide(color: AppTheme.border)),
      child: Container(
        width: 520,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
              child: Row(children: [
                Text(isEdit ? 'Edit Announcement' : 'New Announcement', style: Theme.of(context).textTheme.headlineMedium),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ]),
            ),
            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TextFormField(controller: _titleC, decoration: const InputDecoration(labelText: 'Title'), validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null),
                    const SizedBox(height: 16),
                    TextFormField(controller: _contentC, decoration: const InputDecoration(labelText: 'Content', alignLabelWithHint: true), maxLines: 5, validator: (v) => v == null || v.trim().isEmpty ? 'Content is required' : null),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: AppConstants.announcementCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => _category = v!),
                    ),
                    const SizedBox(height: 16),
                    Text('Priority', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Row(children: AppConstants.announcementPriorities.map((p) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(label: Text(p[0].toUpperCase() + p.substring(1)), selected: _priority == p, onSelected: (_) => setState(() => _priority = p),
                        selectedColor: p == 'urgent' ? AppTheme.tertiary.withValues(alpha: 0.2) : p == 'important' ? AppTheme.amber.withValues(alpha: 0.2) : AppTheme.secondary.withValues(alpha: 0.2)),
                    )).toList()),
                    const SizedBox(height: 16),

                    // Effective Date Range
                    Text('Effective Date Range', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text('Set when this announcement starts and optionally ends', style: Theme.of(context).textTheme.bodySmall),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Effective From'),
                      subtitle: Text(DateFormat('MMM dd, yyyy').format(_effectiveFrom)),
                      trailing: const Icon(Icons.calendar_today_outlined, size: 20),
                      onTap: () async {
                        final d = await showDatePicker(context: context, initialDate: _effectiveFrom, firstDate: DateTime(2020), lastDate: DateTime(2030));
                        if (d != null) setState(() => _effectiveFrom = d);
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Effective Until (optional)'),
                      subtitle: Text(_effectiveUntil != null ? DateFormat('MMM dd, yyyy').format(_effectiveUntil!) : 'Not set — runs indefinitely'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (_effectiveUntil != null) IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => setState(() => _effectiveUntil = null)),
                        const Icon(Icons.calendar_today_outlined, size: 20),
                      ]),
                      onTap: () async {
                        final d = await showDatePicker(context: context, initialDate: _effectiveUntil ?? _effectiveFrom, firstDate: _effectiveFrom, lastDate: DateTime(2030));
                        if (d != null) setState(() => _effectiveUntil = d);
                      },
                    ),
                    const SizedBox(height: 8),

                    // Image
                    if (_imageBase64 != null) ...[
                      Stack(children: [
                        ClipRRect(borderRadius: BorderRadius.circular(AppTheme.radiusMd), child: Image.memory(base64Decode(_imageBase64!.split(',').last), height: 120, width: double.infinity, fit: BoxFit.cover)),
                        Positioned(top: 4, right: 4, child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => setState(() => _imageBase64 = null),
                          style: IconButton.styleFrom(backgroundColor: Colors.black54))),
                      ]),
                      const SizedBox(height: 12),
                    ],
                    OutlinedButton.icon(icon: const Icon(Icons.image_outlined), label: Text(_imageBase64 != null ? 'Change Image' : 'Add Image'), onPressed: _pickImage),
                    const SizedBox(height: 16),
                    SwitchListTile(title: const Text('Pin to top'), value: _isPinned, onChanged: (v) => setState(() => _isPinned = v), contentPadding: EdgeInsets.zero),
                    SwitchListTile(title: const Text('Publish immediately'), value: _isPublished, onChanged: (v) => setState(() => _isPublished = v), contentPadding: EdgeInsets.zero),
                  ]),
                ),
              ),
            ),
            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppTheme.border))),
              child: Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
                const SizedBox(width: 12),
                Expanded(child: GradientButton(label: _saving ? 'Saving...' : (isEdit ? 'Update' : 'Create'), isLoading: _saving, onPressed: _save)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final img = await StorageService().pickAndEncodeImage();
    if (img != null) setState(() => _imageBase64 = img);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final a = widget.announcement?.copyWith(
      title: _titleC.text.trim(), content: _contentC.text.trim(), category: _category, priority: _priority,
      imageBase64: _imageBase64, clearImage: _imageBase64 == null, isPinned: _isPinned, isPublished: _isPublished,
      effectiveFrom: _effectiveFrom, effectiveUntil: _effectiveUntil, clearUntil: _effectiveUntil == null,
      updatedAt: now,
    ) ?? AnnouncementModel(
      id: '', title: _titleC.text.trim(), content: _contentC.text.trim(), category: _category, priority: _priority,
      imageBase64: _imageBase64, authorId: '', authorName: '', isPinned: _isPinned, isPublished: _isPublished,
      effectiveFrom: _effectiveFrom, effectiveUntil: _effectiveUntil,
      createdAt: now, updatedAt: now,
    );
    widget.onSave(a);
    Navigator.pop(context);
  }
}
