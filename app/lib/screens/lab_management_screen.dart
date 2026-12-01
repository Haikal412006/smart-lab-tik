
import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import '../utils.dart';

class LabManagementScreen extends StatefulWidget {
  const LabManagementScreen({super.key});

  @override
  State<LabManagementScreen> createState() =>
      _LabManagementScreenState();
}

class _LabManagementScreenState extends State<LabManagementScreen> {
  // TEMA MODERN PREMIUM UNGU
  static const Color primary = Color(0xFF641B8C);
  static const Color primaryDark = Color(0xFF471263);
  static const Color primaryLight = Color(0xFFF2E7FA);
  static const Color background = Color(0xFFF8F5FA);
  static const Color textDark = Color(0xFF241832);
  static const Color textMuted = Color(0xFF82738F);
  static const Color borderColor = Color(0xFFECE4F1);

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textMuted),
      filled: true,
      fillColor: const Color(0xFFFCFAFD),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
    );
  }

  Future<void> _labDialog(
    AppState state, {
    Lab? lab,
  }) async {
    final code = TextEditingController(text: lab?.id ?? '');
    final name = TextEditingController(text: lab?.name ?? '');
    final room = TextEditingController(text: lab?.room ?? '');
    final floor = TextEditingController(text: '${lab?.floor ?? 1}');
    final capacity =
        TextEditingController(text: '${lab?.capacity ?? 0}');
    final pcs = TextEditingController(text: '${lab?.pcCount ?? 0}');
    final facilities = TextEditingController(
      text: lab?.facilities.join(', ') ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        contentPadding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
        actionsPadding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: primaryLight,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.meeting_room_rounded,
                color: primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                lab == null
                    ? 'Tambah Laboratorium'
                    : 'Edit Laboratorium',
                style: const TextStyle(
                  color: textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: code,
                    enabled: lab == null,
                    decoration: _inputDecoration('Kode laboratorium'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Kode wajib diisi'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: name,
                    decoration: _inputDecoration('Nama laboratorium'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: room,
                    decoration: _inputDecoration('Ruangan'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: floor,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Lantai'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: capacity,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Kapasitas'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: pcs,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Jumlah PC'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: facilities,
                    maxLines: 2,
                    decoration: _inputDecoration(
                      'Fasilitas (pisahkan dengan koma)',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: primary,
              side: const BorderSide(color: borderColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 13,
              ),
            ),
            child: const Text('Batal'),
          ),
          FilledButton.icon(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            icon: const Icon(Icons.save_rounded, size: 17),
            label: const Text('Simpan'),
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 13,
              ),
            ),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      final error = await state.saveLab(
        code: code.text.trim(),
        name: name.text.trim(),
        room: room.text.trim(),
        floor: int.tryParse(floor.text) ?? 1,
        capacity: int.tryParse(capacity.text) ?? 0,
        pcCount: int.tryParse(pcs.text) ?? 0,
        facilities: facilities.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        editing: lab != null,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: error == null ? primary : Colors.red.shade700,
          content: Text(
            error ?? 'Data laboratorium berhasil disimpan.',
          ),
        ),
      );
    }

    code.dispose();
    name.dispose();
    room.dispose();
    floor.dispose();
    capacity.dispose();
    pcs.dispose();
    facilities.dispose();
  }

  Future<void> _deleteLab(
    AppState state,
    Lab lab,
  ) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Hapus Laboratorium?',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Data ${lab.name} akan dihapus jika tidak memiliki jadwal atau peminjaman.',
          style: const TextStyle(
            color: textMuted,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: textMuted),
            ),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.delete_outline_rounded, size: 17),
            label: const Text('Hapus'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );

    if (yes != true) return;

    final error = await state.deleteLab(lab.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: error == null ? primary : Colors.red.shade700,
        content: Text(
          error ?? 'Laboratorium berhasil dihapus.',
        ),
      ),
    );
  }

  String _statusLabel(Booking booking) {
    if (booking.cancelled) return 'Dibatalkan';

    switch (booking.status.toLowerCase()) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'pending':
        return 'Menunggu';
      default:
        return booking.status;
    }
  }

  Color _statusColor(Booking booking) {
    if (booking.cancelled) return Colors.grey;

    switch (booking.status.toLowerCase()) {
      case 'approved':
        return const Color(0xFF16A34A);
      case 'rejected':
        return const Color(0xFFDC2626);
      case 'pending':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF64748B);
    }
  }

  Widget _sectionTitle(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookingCard(Booking booking) {
    final color = _statusColor(booking);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  booking.labName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(booking),
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Divider(height: 20, color: borderColor),
          _infoRow(
            Icons.person_outline_rounded,
            'Pemohon',
            booking.userName ?? '-',
          ),
          _infoRow(
            Icons.calendar_today_outlined,
            'Tanggal',
            fmtDate(booking.start),
          ),
          _infoRow(
            Icons.access_time_rounded,
            'Waktu',
            '${fmtTime(booking.start)} - ${fmtTime(booking.end)}',
          ),
          _infoRow(
            Icons.description_outlined,
            'Keperluan',
            booking.purpose,
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: primaryLight.withOpacity(0.65),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.visibility_outlined,
                  size: 15,
                  color: primary,
                ),
                SizedBox(width: 7),
                Text(
                  'Informasi peminjaman (hanya lihat)',
                  style: TextStyle(
                    color: primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: primary),
          const SizedBox(width: 9),
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _labCard(
    AppState state,
    Lab lab,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 5,
        ),
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: primaryLight,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.computer_rounded,
            color: primary,
            size: 22,
          ),
        ),
        title: Text(
          lab.name,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: textDark,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '${lab.id} • ${lab.room} • Lantai ${lab.floor}',
            style: const TextStyle(
              fontSize: 11,
              color: textMuted,
            ),
          ),
        ),
        trailing: PopupMenuButton<String>(
          tooltip: 'Pilihan laboratorium',
          icon: const Icon(
            Icons.more_vert_rounded,
            color: textMuted,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          onSelected: (value) {
            if (value == 'edit') {
              _labDialog(state, lab: lab);
            } else if (value == 'delete') {
              _deleteLab(state, lab);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(
                    Icons.edit_outlined,
                    color: primary,
                    size: 19,
                  ),
                  SizedBox(width: 10),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                    size: 19,
                  ),
                  SizedBox(width: 10),
                  Text('Hapus'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    // Halaman ini khusus Admin.
    if (!state.isAdmin) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Anda tidak memiliki akses ke halaman ini.',
          ),
        ),
      );
    }

    final bookings = state.bookings;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Kelola Smart Lab',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: textDark,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
      ),
      body: RefreshIndicator(
        color: primary,
        onRefresh: state.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            // DATA LABORATORIUM
            _sectionTitle(
              'Data Laboratorium',
              'Tambah dan atur informasi laboratorium',
              Icons.meeting_room_rounded,
            ),

            Row(
              children: [
                Expanded(
                  child: Text(
                    '${state.labs.length} laboratorium terdaftar',
                    style: const TextStyle(
                      fontSize: 12,
                      color: textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _labDialog(state),
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text(
                    'Tambah',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

            if (state.labs.isEmpty)
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: borderColor),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.meeting_room_outlined,
                      size: 38,
                      color: primary,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Belum ada data laboratorium.',
                      style: TextStyle(
                        color: textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...state.labs.map(
                (lab) => _labCard(state, lab),
              ),

            const SizedBox(height: 22),

            Container(height: 1, color: borderColor),

            const SizedBox(height: 22),

            // RIWAYAT PEMINJAMAN
            _sectionTitle(
              'Riwayat Peminjaman',
              'Pantau pengajuan peminjaman seluruh pengguna',
              Icons.history_rounded,
            ),

            Container(
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: primaryLight,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFFE5D2F2),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: primary,
                    size: 21,
                  ),
                  SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'Admin hanya dapat melihat riwayat peminjaman. Persetujuan dan penolakan dilakukan oleh Dosen.',
                      style: TextStyle(
                        fontSize: 11,
                        color: primaryDark,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Semua pengajuan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${bookings.length} data',
                    style: const TextStyle(
                      fontSize: 11,
                      color: primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

            if (bookings.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: borderColor),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 40,
                      color: primary,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada riwayat peminjaman',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Data pengajuan akan tampil di sini.',
                      style: TextStyle(
                        fontSize: 11,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...bookings.map(_bookingCard),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
