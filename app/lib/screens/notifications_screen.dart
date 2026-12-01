import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton(
            onPressed: s.unread == 0 ? null : s.markAllRead,
            child: const Text('Tandai dibaca', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: s.notifs.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Perubahan status lab akan muncul di sini secara real-time.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: s.notifs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final n = s.notifs[i];
                return Surface(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: n.color.withOpacity(.12), shape: BoxShape.circle),
                      child: Icon(n.icon, color: n.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(n.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(n.body, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      ]),
                    ),
                    Column(children: [
                      Text(fmtTime(n.time), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                      if (!n.read)
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: AppColors.busy, shape: BoxShape.circle),
                        ),
                    ]),
                  ]),
                );
              },
            ),
    );
  }
}
