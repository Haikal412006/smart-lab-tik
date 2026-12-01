import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'lab_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenNotif});
  final VoidCallback onOpenNotif;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _q = '';
  int _f = 0;
  static const _filters = ['Semua', 'Tersedia', 'Terpakai', 'Perawatan', 'Favorit'];

  String _greet() {
    final h = DateTime.now().hour;
    return h < 11 ? 'pagi' : h < 15 ? 'siang' : h < 18 ? 'sore' : 'malam';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final q = _q.toLowerCase();
    final labs = s.labs.where((l) {
      if (q.isNotEmpty && !(l.name.toLowerCase().contains(q) || l.room.toLowerCase().contains(q))) return false;
      return switch (_f) {
        1 => l.status == LabStatus.available,
        2 => l.status == LabStatus.inUse,
        3 => l.status == LabStatus.maintenance,
        4 => s.favorites.contains(l.id),
        _ => true,
      };
    }).toList();

    return RefreshIndicator(
      onRefresh: s.refresh,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: _header(context, s)),
        if (!s.online)
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppColors.maint.withOpacity(.15), borderRadius: BorderRadius.circular(12)),
              child: const Row(children: [
                Icon(Icons.cloud_off_rounded, color: AppColors.maint),
                SizedBox(width: 10),
                Expanded(child: Text('Offline. Menampilkan data terakhir; akan tersinkron otomatis.')),
              ]),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(children: [
              _stat(Icons.check_circle_rounded, AppColors.ok, s.count(LabStatus.available), 'Tersedia'),
              const SizedBox(width: 10),
              _stat(Icons.timelapse_rounded, AppColors.busy, s.count(LabStatus.inUse), 'Dipakai'),
              const SizedBox(width: 10),
              _stat(Icons.build_circle_rounded, AppColors.maint, s.count(LabStatus.maintenance), 'Perawatan'),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(
                hintText: 'Cari lab atau ruangan...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(_filters[i]),
                selected: _f == i,
                onSelected: (_) => setState(() => _f = i),
                selectedColor: AppColors.purple,
                labelStyle: TextStyle(color: _f == i ? Colors.white : AppColors.ink, fontWeight: FontWeight.w600),
                showCheckmark: false,
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Text('Daftar Laboratorium',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink)),
          ),
        ),
        if (s.loading)
          const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator()))
        else if (labs.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('Tidak ada lab yang cocok.', style: TextStyle(color: AppColors.muted))),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList.builder(
              itemCount: labs.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LabCard(
                  lab: labs[i],
                  favorite: s.favorites.contains(labs[i].id),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => LabDetailScreen(labId: labs[i].id))),
                ),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _header(BuildContext context, AppState s) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.purpleDark, AppColors.purple],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(children: [
        Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/images/logo.png', width: 46, height: 46),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Selamat ${_greet()}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
              Text(s.user!.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            ]),
          ),
          IconButton(
            onPressed: widget.onOpenNotif,
            icon: Badge(
              isLabelVisible: s.unread > 0,
              label: Text('${s.unread}'),
              child: const Icon(Icons.notifications_rounded, color: Colors.white),
            ),
          ),
        ]),
        const SizedBox(height: 18),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: 172,
            width: double.infinity,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/images/gedung_tik.jpg', fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xCC1B0A2B)],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                top: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(99)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const LiveDot(),
                    const SizedBox(width: 6),
                    Text('LIVE · sinkron ${fmtTime(s.lastSync ?? DateTime.now())}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
              const Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('Gedung TIK',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  Text('Politeknik Negeri Lhokseumawe', style: TextStyle(color: Colors.white70)),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _stat(IconData icon, Color color, int n, String label) => Expanded(
        child: Surface(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: color.withOpacity(.12), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text('$n', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.ink)),
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ]),
        ),
      );
}
