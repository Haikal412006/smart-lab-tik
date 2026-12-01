import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

/// Halaman admin untuk menambah, mengedit, dan menghapus jadwal sebuah lab.
class ManageScheduleScreen extends StatelessWidget {
  const ManageScheduleScreen({
    super.key,
    required this.labId,
    required this.labName,
  });

  final String labId, labName;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final slots = s.allSlots(labId);

    return Scaffold(
      appBar: AppBar(
        title: Text('Jadwal · $labName', style: const TextStyle(fontSize: 17)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context, s),
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.purpleDark,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah jadwal'),
      ),
      body: slots.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Belum ada jadwal. Tekan "Tambah jadwal" atau impor dari CSV.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: slots.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final sl = slots[i];
                return Surface(
                  padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 62,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.purpleLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              dayShort[sl.day],
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.purple,
                              ),
                            ),
                            Text(
                              '${sl.start}\n${sl.end}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.purple,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sl.title,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            if (sl.lecturer.isNotEmpty)
                              Text(
                                sl.lecturer,
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit jadwal',
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.purple,
                        ),
                        onPressed: () => _showForm(context, s, existing: sl),
                      ),
                      IconButton(
                        tooltip: 'Hapus jadwal',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.busy,
                        ),
                        onPressed: () => _confirmDelete(context, s, sl),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _confirmDelete(BuildContext context, AppState s, ScheduleSlot sl) {
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text('${sl.title}\n${dayNames[sl.day]}, ${sl.start}–${sl.end}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final err = await s.deleteSchedule(sl);
              if (err != null) {
                messenger.showSnackBar(SnackBar(content: Text(err)));
              }
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.busy),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showForm(
    BuildContext context,
    AppState s, {
    ScheduleSlot? existing,
  }) async {
    final isEdit = existing != null;
    int day = existing?.day ?? DateTime.now().weekday - 1;
    TimeOfDay st = _parseTime(existing?.start, const TimeOfDay(hour: 8, minute: 0));
    TimeOfDay en = _parseTime(existing?.end, const TimeOfDay(hour: 10, minute: 0));
    final title = TextEditingController(text: existing?.title ?? '');
    final lect = TextEditingController(text: existing?.lecturer ?? '');
    String? err;
    bool busy = false;

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setS) => Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit ? 'Edit jadwal' : 'Tambah jadwal',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: day,
                    decoration: const InputDecoration(labelText: 'Hari'),
                    items: [
                      for (var d = 0; d < 7; d++)
                        DropdownMenuItem(value: d, child: Text(dayNames[d])),
                    ],
                    onChanged: (v) => setS(() => day = v ?? day),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(64, 52),
                          ),
                          onPressed: () async {
                            final t = await showTimePicker(
                              context: ctx,
                              initialTime: st,
                            );
                            if (t != null) setS(() => st = t);
                          },
                          child: Text('Mulai ${timeOfDay(st.hour, st.minute)}'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(64, 52),
                          ),
                          onPressed: () async {
                            final t = await showTimePicker(
                              context: ctx,
                              initialTime: en,
                            );
                            if (t != null) setS(() => en = t);
                          },
                          child: Text('Selesai ${timeOfDay(en.hour, en.minute)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: title,
                    decoration: const InputDecoration(
                      labelText: 'Mata kuliah / kegiatan',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: lect,
                    decoration: const InputDecoration(
                      labelText: 'Dosen (opsional)',
                    ),
                  ),
                  if (err != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        err!,
                        style: const TextStyle(
                          color: AppColors.busy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: busy
                          ? null
                          : () async {
                              if (title.text.trim().isEmpty) {
                                setS(() => err = 'Mata kuliah / kegiatan wajib diisi.');
                                return;
                              }
                              if (st.hour * 60 + st.minute >=
                                  en.hour * 60 + en.minute) {
                                setS(() => err = 'Waktu selesai harus setelah waktu mulai.');
                                return;
                              }

                              setS(() {
                                busy = true;
                                err = null;
                              });

                              final start = timeOfDay(st.hour, st.minute);
                              final end = timeOfDay(en.hour, en.minute);
                              final message = isEdit
                                  ? await s.editSchedule(
                                      existing.id,
                                      day,
                                      start,
                                      end,
                                      title.text.trim(),
                                      lect.text.trim(),
                                    )
                                  : await s.addSchedule(
                                      labId,
                                      day,
                                      start,
                                      end,
                                      title.text.trim(),
                                      lect.text.trim(),
                                    );

                              if (message == null) {
                                if (ctx.mounted) Navigator.pop(ctx);
                              } else {
                                setS(() {
                                  busy = false;
                                  err = message;
                                });
                              }
                            },
                      child: Text(isEdit ? 'Simpan perubahan' : 'Simpan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } finally {
      title.dispose();
      lect.dispose();
    }
  }

  TimeOfDay _parseTime(String? value, TimeOfDay fallback) {
    if (value == null) return fallback;
    final parts = value.split(':');
    if (parts.length < 2) return fallback;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour < 0 || hour > 23 ||
        minute < 0 || minute > 59) {
      return fallback;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }
}
