import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error_message.dart';
import 'study_session.dart';
import '../books/book.dart';
import 'session_controller.dart';

class SessionFormPage extends StatefulWidget {
  const SessionFormPage({
    required this.controller,
    this.existing,
    this.suggestedTitle,
    this.suggestedSubject,
    this.suggestedBook,
    super.key,
  });
  final SessionController controller;
  final StudySession? existing;
  final String? suggestedTitle;
  final String? suggestedSubject;
  final Book? suggestedBook;

  @override
  State<SessionFormPage> createState() => _SessionFormPageState();
}

class _SessionFormPageState extends State<SessionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _subject;
  late final TextEditingController _dateText;
  late DateTime _date;
  int _duration = 45;
  bool _busy = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final session = widget.existing;
    _title = TextEditingController(
      text: session?.title ?? widget.suggestedTitle,
    );
    _subject = TextEditingController(
      text: session?.subject ?? widget.suggestedSubject,
    );
    _date = session?.startsAt ?? DateTime.now().add(const Duration(days: 1));
    _dateText = TextEditingController(text: _formatDate(_date));
    _duration = session?.durationMinutes ?? 45;
    _title.addListener(_markDirty);
    _subject.addListener(_markDirty);
  }

  void _markDirty() => _dirty = true;

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _dateText.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() => _busy = true);
    final session = StudySession(
      id: widget.existing?.id ?? 'new-${DateTime.now().microsecondsSinceEpoch}',
      title: _title.text.trim(),
      subject: _subject.text.trim(),
      startsAt: _date,
      durationMinutes: _duration,
      book: widget.existing?.book ?? widget.suggestedBook,
    );
    final saved = await widget.controller.save(session);
    if (!mounted) return;
    if (saved == null) {
      setState(() => _busy = false);
      final error = widget.controller.apiError;
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
      }
      return;
    }
    setState(() {
      _dirty = false;
      _busy = false;
    });
    Navigator.of(context).pop(saved);
  }

  Future<bool> _confirmLeave() async {
    if (_busy) return false;
    if (!_dirty) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('Your unsaved study session will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep editing'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null && mounted) {
      setState(() {
        _date = selected;
        _dateText.text = _formatDate(selected);
        _dirty = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dirty && !_busy,
    onPopInvokedWithResult: (didPop, result) async {
      if (!didPop && await _confirmLeave() && context.mounted) {
        setState(() => _dirty = false);
        Navigator.of(context).pop();
      }
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'New study session' : 'Edit session',
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildTitleField(),
            const SizedBox(height: 16),
            _buildSubjectField(),
            const SizedBox(height: 16),
            _buildDurationField(),
            const SizedBox(height: 16),
            _buildDateButton(),
            const SizedBox(height: 24),
            _buildSaveButton(),
          ],
        ),
      ),
    ),
  );

  Widget _buildTitleField() => TextFormField(
    controller: _title,
    decoration: const InputDecoration(
      labelText: 'Session title',
      border: OutlineInputBorder(),
    ),
    textInputAction: TextInputAction.next,
    validator: (value) =>
        value == null || value.trim().isEmpty ? 'Enter a title.' : null,
    onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
  );

  Widget _buildSubjectField() => TextFormField(
    controller: _subject,
    decoration: const InputDecoration(
      labelText: 'Subject',
      border: OutlineInputBorder(),
    ),
    textInputAction: TextInputAction.done,
    validator: (value) =>
        value == null || value.trim().isEmpty ? 'Enter a subject.' : null,
    onFieldSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
  );

  Widget _buildDurationField() => DropdownButtonFormField<int>(
    initialValue: _duration,
    decoration: const InputDecoration(
      labelText: 'Duration',
      border: OutlineInputBorder(),
    ),
    items: const [25, 45, 60, 90]
        .map(
          (minutes) =>
              DropdownMenuItem(value: minutes, child: Text('$minutes minutes')),
        )
        .toList(),
    onChanged: (value) {
      if (value != null) {
        setState(() {
          _duration = value;
          _dirty = true;
        });
      }
    },
  );

  Widget _buildDateButton() => TextFormField(
    controller: _dateText,
    readOnly: true,
    onTap: _pickDate,
    decoration: const InputDecoration(
      labelText: 'Study date',
      border: OutlineInputBorder(),
      suffixIcon: Icon(Icons.calendar_month),
    ),
    validator: (value) =>
        value == null || value.isEmpty ? 'Choose a study date.' : null,
  );

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Widget _buildSaveButton() => FilledButton(
    onPressed: _busy ? null : _save,
    child: _busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Save session'),
  );
}
