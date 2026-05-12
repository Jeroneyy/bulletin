import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../models/job_model.dart';
import '../common/gradient_button.dart';

class JobForm extends StatefulWidget {
  final JobModel? job;
  final Function(JobModel) onSave;
  const JobForm({super.key, this.job, required this.onSave});
  @override
  State<JobForm> createState() => _JobFormState();
}

class _JobFormState extends State<JobForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _companyC = TextEditingController();
  final _descC = TextEditingController();
  final _reqC = TextEditingController();
  final _locC = TextEditingController();
  final _salaryC = TextEditingController();
  final _contactC = TextEditingController();
  String _type = 'Full-time';
  DateTime _effectiveFrom = DateTime.now();
  DateTime? _deadline;
  bool _isPublished = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.job != null) {
      final j = widget.job!;
      _titleC.text = j.title; _companyC.text = j.company; _descC.text = j.description;
      _reqC.text = j.requirements; _locC.text = j.location; _salaryC.text = j.salary ?? '';
      _contactC.text = j.contactInfo; _type = j.type; _effectiveFrom = j.effectiveFrom; _deadline = j.deadline; _isPublished = j.isPublished;
    }
  }

  @override
  void dispose() { _titleC.dispose(); _companyC.dispose(); _descC.dispose(); _reqC.dispose(); _locC.dispose(); _salaryC.dispose(); _contactC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.job != null;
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
            child: Row(children: [Text(isEdit ? 'Edit Job' : 'New Job Posting', style: Theme.of(context).textTheme.headlineMedium), const Spacer(), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))]),
          ),
          Flexible(child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextFormField(controller: _titleC, decoration: const InputDecoration(labelText: 'Job Title'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _companyC, decoration: const InputDecoration(labelText: 'Company / Employer'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _descC, decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true), maxLines: 4, validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _reqC, decoration: const InputDecoration(labelText: 'Requirements', alignLabelWithHint: true), maxLines: 3, validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _locC, decoration: const InputDecoration(labelText: 'Location'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _salaryC, decoration: const InputDecoration(labelText: 'Salary Range (optional)')),
              const SizedBox(height: 16),
              TextFormField(controller: _contactC, decoration: const InputDecoration(labelText: 'Contact Info'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Job Type'),
                items: AppConstants.jobTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 16),

              // Effective Date Range
              Text('Effective Date Range', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text('Set when this job posting starts and its deadline', style: Theme.of(context).textTheme.bodySmall),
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
                contentPadding: EdgeInsets.zero, title: const Text('Application Deadline (optional)'),
                subtitle: Text(_deadline != null ? DateFormat('MMM dd, yyyy').format(_deadline!) : 'Not set — runs indefinitely'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (_deadline != null) IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => setState(() => _deadline = null)),
                  const Icon(Icons.calendar_today_outlined, size: 20),
                ]),
                onTap: () async {
                  final d = await showDatePicker(context: context, initialDate: _deadline ?? _effectiveFrom.add(const Duration(days: 30)), firstDate: _effectiveFrom, lastDate: DateTime(2030));
                  if (d != null) setState(() => _deadline = d);
                },
              ),
              SwitchListTile(title: const Text('Publish'), value: _isPublished, onChanged: (v) => setState(() => _isPublished = v), contentPadding: EdgeInsets.zero),
            ])),
          )),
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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final sal = _salaryC.text.trim().isEmpty ? null : _salaryC.text.trim();
    final j = widget.job?.copyWith(
      title: _titleC.text.trim(), company: _companyC.text.trim(), description: _descC.text.trim(),
      requirements: _reqC.text.trim(), location: _locC.text.trim(), salary: sal, clearSalary: sal == null,
      type: _type, contactInfo: _contactC.text.trim(), effectiveFrom: _effectiveFrom, deadline: _deadline, clearDeadline: _deadline == null,
      isPublished: _isPublished, updatedAt: now,
    ) ?? JobModel(
      id: '', title: _titleC.text.trim(), company: _companyC.text.trim(), description: _descC.text.trim(),
      requirements: _reqC.text.trim(), location: _locC.text.trim(), salary: sal, type: _type,
      contactInfo: _contactC.text.trim(), effectiveFrom: _effectiveFrom, deadline: _deadline,
      authorId: '', authorName: '', isPublished: _isPublished, createdAt: now, updatedAt: now,
    );
    widget.onSave(j);
    Navigator.pop(context);
  }
}
