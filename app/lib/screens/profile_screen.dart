import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final u = s.user!;
    return ListView(padding: EdgeInsets.zero, children: [
      Container(
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 24, 20, 28),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.purpleDark, AppColors.purple]),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: Column(children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.yellow,
            child: Text(u.name[0],
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.purpleDark)),
          ),
          const SizedBox(height: 12),
          Text(u.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('${u.role.idLabel}: ${u.id}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(99)),
            child: Text(u.role.label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Surface(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (s.online)
                  const LiveDot()
                else
                  const Icon(Icons.cloud_off_rounded, size: 16, color: AppColors.maint),
                const SizedBox(width: 8),
                Text(s.online ? 'Terhubung ke cloud' : 'Offline',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 6),
              Text('Sinkron terakhir: ${fmtTimeSec(s.lastSync ?? DateTime.now())}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              Text('Server: ${s.api.baseUrl}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: s.refresh,
                  icon: const Icon(Icons.sync_rounded),
                  label: const Text('Sinkronkan sekarang'),
                ),
              ),
            ]),
          ),
          if (u.role == UserRole.admin) ...[
            const SizedBox(height: 12),
            Surface(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Ringkasan Admin', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                for (final st in LabStatus.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      Icon(st.icon, color: st.color, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(st.label)),
                      Text('${s.count(st)} lab', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                const SizedBox(height: 6),
                const Text('Ubah status lab dari halaman detail lab.',
                    style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
              ]),
            ),
          ],
          const SizedBox(height: 12),
          Surface(
            padding: EdgeInsets.zero,
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.favorite_rounded, color: Colors.pinkAccent),
                title: const Text('Lab favorit'),
                trailing: Text('${s.favorites.length}'),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded, color: AppColors.purple),
                title: const Text('Tentang aplikasi'),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'Smart Lab TIK',
                  applicationVersion: '1.0.0',
                  children: const [
                    Text('Monitoring ketersediaan laboratorium real-time di Gedung TIK, '
                        'Politeknik Negeri Lhokseumawe.'),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.busy),
                title: const Text('Keluar', style: TextStyle(color: AppColors.busy, fontWeight: FontWeight.w700)),
                onTap: s.logout,
              ),
            ]),
          ),
        ]),
      ),
    ]);
  }
}
