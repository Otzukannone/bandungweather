import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../app_colors.dart';
import '../controller.dart';
import '../models/weather.dart';
import '../data/locations.dart';
import '../models/notification_rule.dart';

/// Form used as a tab (add) and as a separate page (add or edit).
class NotificationFormScreen extends StatefulWidget {
  final Controller controller;
  final NotificationRule? rule; // filled when editing
  final VoidCallback? onSaved; // used when shown as a tab

  const NotificationFormScreen({
    super.key,
    required this.controller,
    this.rule,
    this.onSaved,
  });

  @override
  State<NotificationFormScreen> createState() => _NotificationFormScreenState();
}

class _NotificationFormScreenState extends State<NotificationFormScreen> {
  static const Map<String, String> _conditionLabels = {
    'Hujan': 'Hujan (curah hujan ≥ 1 mm)',
    'Suhu Tinggi': 'Suhu Tinggi (≥ 32°C)',
    'Suhu Rendah': 'Suhu Rendah (≤ 20°C)',
    'Angin Kencang': 'Angin Kencang (≥ 25 km/jam)',
  };
  static const List<String> _durations = [
    'Selalu Aktif',
    '1 Hari',
    '1 Minggu',
    '1 Bulan',
  ];

  bool _saving = false;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _location = allLocations.first.name;
  List<String> _conditions = [];
  DateTime? _startDate;
  String _duration = _durations.first;

  @override
  void initState() {
    super.initState();
    _fillForm();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _fillForm() {
    final rule = widget.rule;
    _nameController.text = rule?.name ?? '';
    _location = rule?.location ?? allLocations.first.name;
    _conditions = List.of(rule?.conditions ?? []);
    _startDate = rule?.startDate;
    _duration = rule?.duration ?? _durations.first;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.tr(message))));
  }

  Future<void> _pickDate() async {
    final today = nowWib();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime(today.year, today.month, today.day),
      firstDate: DateTime(2025),
      lastDate: DateTime(today.year + 10),
    );
    if (mounted && picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final nameIsValid = _formKey.currentState!.validate();
    if (!nameIsValid || _conditions.isEmpty || _startDate == null) {
      _showMessage('Lengkapi nama, minimal satu kondisi, dan tanggal mulai');
      return;
    }

    final newRule = NotificationRule(
      id: widget.rule?.id,
      name: _nameController.text.trim(),
      location: _location,
      conditions: List.of(_conditions),
      startDate: _startDate!,
      duration: _duration,
    );

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await widget.controller.save(newRule);
    } catch (_) {
      if (mounted) _showMessage('Gagal menyimpan. Coba lagi.');
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    _showMessage('Pengaturan berhasil disimpan');
    if (widget.onSaved != null) {
      // Tab: clear the form for the next entry.
      _formKey.currentState!.reset();
      setState(_fillForm);
      widget.onSaved!();
    } else {
      // Separate page: go back to the list.
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.onSaved != null) ...[
              Center(
                child: Text(
                  context.tr('Atur Notifikasi'),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              context.tr(
                kIsWeb
                    ? 'Pilih kondisi cuaca. Untuk mengaktifkan notifikasi Chrome, tekan ikon lonceng di Daftar Notifikasi. Biarkan tab terbuka.'
                  : 'Pilih lokasi dan kondisi cuaca yang ingin kamu pantau. '
                        'Peringatan dikirim jika salah satu kondisi terpenuhi saat pemeriksaan.',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              maxLength: 60,
              decoration: _decoration(context.tr('Nama Notifikasi'), Icons.edit),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return context.tr('Nama notifikasi wajib diisi');
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _dropdown(
              label: context.tr('Lokasi'),
              icon: Icons.location_on,
              value: _location,
              items: [for (final item in allLocations) item.name],
              onChanged: (value) => setState(() => _location = value),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('Kondisi Notifikasi'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            for (final entry in _conditionLabels.entries)
              CheckboxListTile(
                title: Text(context.tr(entry.value)),
                value: _conditions.contains(entry.key),
                activeColor: AppColors.primary,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _conditions.add(entry.key);
                    } else {
                      _conditions.remove(entry.key);
                    }
                  });
                },
              ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _decoration(context.tr('Tanggal Mulai'), Icons.calendar_today),
                child: Text(
                  _startDate == null
                      ? context.tr('Pilih tanggal')
                      : formatDate(_startDate!, english: context.isEnglish),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _dropdown(
              label: context.tr('Durasi Pemantauan'),
              icon: Icons.timelapse,
              value: _duration,
              items: _durations,
              onChanged: (value) => setState(() => _duration = value),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.notifications),
              label: Text(context.tr('Simpan Pengaturan')),
              style: ElevatedButton.styleFrom(
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );

    // As a tab, MainScreen already provides the Scaffold.
    if (widget.onSaved != null) return form;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr(
            widget.rule == null ? 'Tambah Notifikasi' : 'Ubah Notifikasi',
          ),
        ),
      ),
      body: SafeArea(child: form),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Theme.of(context).colorScheme.primary),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _dropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return InputDecorator(
      decoration: _decoration(label, icon),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          isDense: true,
          items: [
            for (final item in items)
              DropdownMenuItem(value: item, child: Text(context.tr(item))),
          ],
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}
