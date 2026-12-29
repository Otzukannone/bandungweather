import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/notification_rule.dart';
import '../models/weather.dart';
import '../controller.dart';
import '../services/alerts.dart';
import 'notification_form_screen.dart';

class NotificationListScreen extends StatelessWidget {
  final Controller controller;
  const NotificationListScreen({super.key, required this.controller});

  void _open(BuildContext context, [NotificationRule? rule]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            NotificationFormScreen(controller: controller, rule: rule),
      ),
    );
  }

  Future<void> _delete(BuildContext context, NotificationRule rule) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(context.tr('Hapus Notifikasi')),
        content: Text(
          context.isEnglish
              ? 'Delete "${rule.name}"?'
              : 'Yakin ingin menghapus "${rule.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(context.tr('Batal')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(
              context.tr('Hapus'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (accepted != true || !context.mounted) return;
    String message;
    try {
      await controller.delete(rule.id!);
      message = 'Notifikasi dihapus';
    } catch (_) {
      message = 'Gagal menghapus notifikasi';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr(message))));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        context.tr('Daftar Notifikasi'),
        style: const TextStyle(fontSize: 20),
      ),
      actions: [
        IconButton(
          tooltip: context.tr('Uji notifikasi'),
          icon: const Icon(Icons.notifications_active_outlined),
          onPressed: () async {
            String message;
            try {
              final sent = await Alerts.testDelivery();
              message = sent
                  ? 'Pesan uji dikirim. Periksa panel notifikasi.'
                  : kIsWeb
                  ? 'Izinkan notifikasi di setelan situs Chrome.'
                  : 'Aktifkan izin notifikasi di Android.';
            } catch (_) {
              message = 'Pesan uji gagal dikirim.';
            }
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(context.tr(message))));
            }
          },
        ),
      ],
    ),
    body: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final rules = controller.rules;
        return rules.isEmpty
            ? Center(child: Text(context.tr('Belum ada notifikasi')))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 96),
                itemCount: rules.length,
                itemBuilder: (context, i) {
                  final r = rules[i];
                  return Card(
                    child: ListTile(
                      onTap: () => _open(context, r),
                      title: Text(
                        r.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "${r.location} · ${context.tr(r.status(nowWib()))}\n${r.conditions.map(context.tr).join(', ')}\n${formatDate(r.startDate, english: context.isEnglish)} · ${context.tr(r.duration)}",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: context.tr('Ubah'),
                            onPressed: () => _open(context, r),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: context.tr('Hapus'),
                            onPressed: () => _delete(context, r),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
      },
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _open(context),
      tooltip: context.tr('Tambah Notifikasi'),
      child: const Icon(Icons.add),
    ),
  );
}
