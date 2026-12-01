import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'manage_schedule_screen.dart';
import 'reservation_screen.dart';

class LabDetailScreen extends StatefulWidget {
  const LabDetailScreen({super.key, required this.labId});
  final String labId;
  @override
  State<LabDetailScreen> createState() => _LabDetailScreenState();
}

class _LabDetailScreenState extends State<LabDetailScreen> {
  int _day = DateTime.now().weekday - 1;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final i = s.labs.indexWhere((l) => l.id == widget.labId);
    if (i < 0) return const Scaffold();
    final lab = s.labs[i];
    final fav = s.favorites.contains(lab.id);
    final now = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    final slots = s.scheduleFor(lab.id, _day);

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 230,
          actions: [
            IconButton(
              icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded),
              onPressed: () => s.toggleFavorite(lab.id),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            title: Text(lab.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            background: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/images/gedung_tik.jpg', fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x33000000), Color(0xCC38104F)],
                  ),
                ),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Surface(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    StatusBadge(lab.status, big: true),
                    const Spacer(),
                    if (s.online) const LiveDot() else const Icon(Icons.cloud_off_rounded, size: 16, color: AppColors.maint),
                    const SizedBox(width: 6),
                    Text('Update ${fmtTime(lab.updatedAt)}',
                        style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  ]),
                  if (lab.activity != null) ...[
                    const SizedBox(height: 12),
                    Text(lab.activity!, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
                  ],
                  if (lab.occupancy > 0) ...[
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: lab.ratio,
                            minHeight: 10,
                            backgroundColor: AppColors.purpleLight,
                            color: lab.status.color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('${lab.occupancy}/${lab.capacity} orang',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ]),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    lab.mode == 'auto'
                        ? 'Mode otomatis: status mengikuti jadwal kuliah dan reservasi.'
                        : 'Mode manual: status diatur oleh admin.',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              Row(children: [
                _info(Icons.layers_rounded, 'Lantai', '${lab.floor}'),
                const SizedBox(width: 10),
                _info(Icons.meeting_room_rounded, 'Ruang', lab.room.replaceFirst('R. ', '')),
                const SizedBox(width: 10),
                _info(Icons.computer_rounded, 'Jumlah PC', '${lab.pcCount}'),
              ]),
              if (lab.facilities.isNotEmpty) ...[
                const SizedBox(height: 22),
                _title('Fasilitas'),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final f in lab.facilities)
                    Chip(
                      label: Text(f),
                      backgroundColor: AppColors.purpleLight,
                      side: BorderSide.none,
                      labelStyle: const TextStyle(color: AppColors.purple, fontWeight: FontWeight.w600),
                    ),
                ]),
              ],
              const SizedBox(height: 22),
              _title('Jadwal Penggunaan'),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 7,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, d) => ChoiceChip(
                    label: Text(dayShort[d]),
                    selected: _day == d,
                    showCheckmark: false,
                    selectedColor: AppColors.purple,
                    labelStyle: TextStyle(
                        color: _day == d ? Colors.white : AppColors.ink, fontWeight: FontWeight.w600),
                    onSelected: (_) => setState(() => _day = d),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (slots.isEmpty)
                Surface(
                  child: Text(
                    'Belum ada jadwal kuliah pada hari ${dayNames[_day]}.',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              for (final sl in slots)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Surface(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                            color: AppColors.purpleLight, borderRadius: BorderRadius.circular(12)),
                        child: Text('${sl.start}\n${sl.end}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, color: AppColors.purple, fontSize: 12)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(sl.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                          if (sl.lecturer.isNotEmpty)
                            Text(sl.lecturer, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                        ]),
                      ),
                      if (_day == now.weekday - 1 && nowMin >= sl.startMin && nowMin < sl.endMin)
                        const Text('Berlangsung',
                            style: TextStyle(color: AppColors.busy, fontWeight: FontWeight.w700, fontSize: 12)),
                    ]),
                  ),
                ),
              if (s.isAdmin) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _changeStatus(context, s, lab),
                    icon: const Icon(Icons.admin_panel_settings_rounded),
                    label: const Text('Ubah status lab (Admin)'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(64, 50)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ManageScheduleScreen(labId: lab.id, labName: lab.name))),
                    icon: const Icon(Icons.edit_calendar_rounded),
                    label: const Text('Kelola jadwal lab ini'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(64, 50)),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ]),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: lab.status == LabStatus.maintenance
                  ? null
                  : () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => ReservationScreen(lab: lab))),
              icon: const Icon(Icons.event_available_rounded),
              label: Text(lab.status == LabStatus.maintenance ? 'Lab sedang perawatan' : 'Reservasi Lab'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink)),
      );

  Widget _info(IconData icon, String label, String value) => Expanded(
        child: Surface(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(children: [
            Icon(icon, color: AppColors.purple),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ]),
        ),
      );

  void _changeStatus(BuildContext context, AppState s, Lab lab) {
    final messenger = ScaffoldMessenger.of(context);
    Widget opt(BuildContext ctx, String value, IconData icon, Color color, String label, bool selected) =>
        ListTile(
          leading: Icon(icon, color: color),
          title: Text(label),
          trailing: selected ? const Icon(Icons.check_rounded) : null,
          onTap: () async {
            Navigator.pop(ctx);
            final err = await s.setStatus(lab.id, value);
            if (err != null) messenger.showSnackBar(SnackBar(content: Text(err)));
          },
        );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Ubah status lab', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ),
          opt(ctx, 'auto', Icons.auto_mode_rounded, AppColors.purple, 'Otomatis (ikuti jadwal & reservasi)',
              lab.mode == 'auto'),
          for (final st in LabStatus.values)
            opt(ctx, st.name, st.icon, st.color, st.label, lab.mode == 'manual' && lab.status == st),
        ]),
      ),
    );
  }
}
