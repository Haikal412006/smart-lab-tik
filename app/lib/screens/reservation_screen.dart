import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class ReservationScreen extends StatefulWidget {
  const ReservationScreen({super.key, required this.lab});
  final Lab lab;
  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  DateTime _date = DateTime.now();
  late TimeOfDay _start;
  late TimeOfDay _end;
  final _purpose = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    final h = (DateTime.now().hour + 1).clamp(7, 20).toInt();
    _start = TimeOfDay(hour: h, minute: 0);
    _end = TimeOfDay(hour: h + 2, minute: 0);
  }

  @override
  void dispose() {
    _purpose.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime(bool start) async {
    final t = await showTimePicker(context: context, initialTime: start ? _start : _end);
    if (t != null) setState(() => start ? _start = t : _end = t);
  }

  Future<void> _submit() async {
    final s = AppScope.of(context);
    if (_purpose.text.trim().isEmpty) {
      setState(() => _error = 'Isi keperluan penggunaan lab.');
      return;
    }
    final st = DateTime(_date.year, _date.month, _date.day, _start.hour, _start.minute);
    final en = DateTime(_date.year, _date.month, _date.day, _end.hour, _end.minute);
    final err = await s.addBooking(widget.lab, st, en, _purpose.text.trim());
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    final m = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    m.showSnackBar(const SnackBar(content: Text('Reservasi berhasil dibuat.')));
  }

  @override
  Widget build(BuildContext context) {
    final lab = widget.lab;
    return Scaffold(
      appBar: AppBar(title: const Text('Reservasi Lab')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Surface(
          child: Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: AppColors.purpleLight, borderRadius: BorderRadius.circular(14)),
              child: Icon(lab.icon, color: AppColors.purple),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(lab.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text('${lab.room} · Kapasitas ${lab.capacity}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        _tile(Icons.calendar_month_rounded, 'Tanggal', fmtDate(_date), _pickDate),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _tile(Icons.schedule_rounded, 'Mulai', _start.format(context), () => _pickTime(true))),
          const SizedBox(width: 10),
          Expanded(child: _tile(Icons.schedule_send_rounded, 'Selesai', _end.format(context), () => _pickTime(false))),
        ]),
        const SizedBox(height: 14),
        TextField(
          controller: _purpose,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Keperluan (praktikum, tugas akhir, dll.)'),
        ),
        if (_error != null)
          Container(
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.busy.withOpacity(.1), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.error_outline_rounded, color: AppColors.busy),
              const SizedBox(width: 10),
              Expanded(child: Text(_error!, style: const TextStyle(color: AppColors.busy, fontWeight: FontWeight.w600))),
            ]),
          ),
        const SizedBox(height: 22),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: _submit, child: const Text('Kirim Reservasi'))),
      ]),
    );
  }

  Widget _tile(IconData icon, String label, String value, VoidCallback onTap) => Surface(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Icon(icon, color: AppColors.purple),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
      );
}
