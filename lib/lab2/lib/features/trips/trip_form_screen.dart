import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/error_message.dart';
import 'trip.dart';
import 'trips_model.dart';

typedef TripFormArgs = ({Trip? trip, String? country});

class TripFormScreen extends StatefulWidget {
  const TripFormScreen(this.args, {super.key});
  final TripFormArgs args;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _form = GlobalKey<FormState>();
  final _endKey = GlobalKey<FormFieldState<String>>();
  late final _country = TextEditingController(
    text: widget.args.trip?.country ?? widget.args.country ?? '',
  );
  late final _budget = TextEditingController(
    text: widget.args.trip?.budget.toStringAsFixed(0) ?? '',
  );
  late final _notes = TextEditingController(
    text: widget.args.trip?.notes ?? '',
  );
  late final _start = TextEditingController(
    text: _label(widget.args.trip?.startDate),
  );
  late final _end = TextEditingController(
    text: _label(widget.args.trip?.endDate),
  );
  late DateTime? _startDate = widget.args.trip?.startDate;
  late DateTime? _endDate = widget.args.trip?.endDate;
  late int _rating = widget.args.trip?.rating ?? 3;
  bool _dirty = false;
  bool _saving = false;

  String _label(DateTime? d) => d == null ? '' : Trip.formatDate(d);

  @override
  void dispose() {
    _country.dispose();
    _budget.dispose();
    _notes.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  void _unfocus(PointerDownEvent _) =>
      FocusManager.instance.primaryFocus?.unfocus();

  Future<void> _pick({required bool start}) async {
    final current = start ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dirty = true;
      if (start) {
        _startDate = picked;
        _start.text = Trip.formatDate(picked);
      } else {
        _endDate = picked;
        _end.text = Trip.formatDate(picked);
      }
    });
    if (start && _endDate != null) _endKey.currentState?.validate();
  }

  Future<bool> _confirmDiscard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _save() async {
    final start = _startDate;
    final end = _endDate;
    if (_saving || _form.currentState?.validate() != true) return;
    if (start == null || end == null) return;
    setState(() => _saving = true);
    final model = context.read<TripsModel>();
    final trip = Trip(
      id: widget.args.trip?.id ?? '',
      country: _country.text.trim(),
      startDate: start,
      endDate: end,
      budget: double.parse(_budget.text.replaceAll(',', '.')),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      rating: _rating,
    );
    try {
      final saved = await model.save(trip);
      if (!mounted) return;
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.args.trip == null ? 'New trip' : 'Edit trip'),
        ),
        body: Form(
          key: _form,
          onChanged: _markDirty,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _text(_country, 'Country', required: true),
              _dateField(_start, 'Start date', start: true),
              _dateField(_end, 'End date', start: false),
              _budgetField(),
              _ratingField(),
              _text(_notes, 'Notes', lines: 3, last: true),
              const SizedBox(height: 24),
              _saveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _text(
    TextEditingController c,
    String label, {
    bool required = false,
    int lines = 1,
    bool last = false,
  }) {
    return TextFormField(
      controller: c,
      maxLines: lines,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onTapOutside: _unfocus,
      decoration: InputDecoration(labelText: label),
      validator: required
          ? (v) => v == null || v.trim().isEmpty ? 'Required' : null
          : null,
    );
  }

  Widget _dateField(
    TextEditingController c,
    String label, {
    required bool start,
  }) {
    return TextFormField(
      key: start ? null : _endKey,
      controller: c,
      readOnly: true,
      onTap: () => _pick(start: start),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today),
      ),
      validator: (_) => start
          ? (_startDate == null ? 'Pick a date' : null)
          : Trip.endError(_startDate, _endDate),
    );
  }

  Widget _budgetField() {
    return TextFormField(
      controller: _budget,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      onTapOutside: _unfocus,
      decoration: const InputDecoration(labelText: 'Budget'),
      validator: (v) {
        final n = double.tryParse((v ?? '').replaceAll(',', '.'));
        return n == null || n < 0 ? 'Enter a non-negative number' : null;
      },
    );
  }

  Widget _ratingField() {
    return DropdownButtonFormField<int>(
      initialValue: _rating,
      decoration: const InputDecoration(labelText: 'Rating'),
      items: [
        for (var i = 1; i <= 5; i++)
          DropdownMenuItem(value: i, child: Text('$i')),
      ],
      onChanged: (v) {
        if (v != null) _rating = v;
      },
    );
  }

  Widget _saveButton() {
    return FilledButton(
      onPressed: _saving ? null : _save,
      child: _saving
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Save'),
    );
  }
}
