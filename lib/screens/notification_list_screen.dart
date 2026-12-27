import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../data/dummy_data.dart';
import '../models/notification_rule.dart';
import 'notification_form_screen.dart';

/// "Daftar Data" page required by the assessment.
class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  Future<void> _openForm([NotificationRule? rule]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => NotificationFormScreen(rule: rule)),
    );
    setState(() {});
  }

  void _confirmDelete(NotificationRule rule) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Notifikasi'),
        content: Text('Yakin ingin menghapus "${rule.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() {
                notificationRules.remove(rule);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifikasi dihapus')),
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Notifikasi')),
      body: notificationRules.isEmpty
          ? const Center(child: Text('Belum ada notifikasi'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              itemCount: notificationRules.length,
              itemBuilder: (context, index) {
                final rule = notificationRules[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.notifications,
                        color: AppColors.primary),
                    title: Text(rule.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${rule.location} · ${rule.conditions.join(', ')}\n'
                      'Mulai ${formatDate(rule.startDate)} · ${rule.duration}',
                    ),
                    isThreeLine: true,
                    onTap: () => _openForm(rule),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Hapus',
                      onPressed: () => _confirmDelete(rule),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }
}
