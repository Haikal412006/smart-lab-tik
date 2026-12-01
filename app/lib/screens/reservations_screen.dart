
import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import '../utils.dart';

class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  static const Color purple = Color(0xFF641B8C);
  static const Color purpleDark = Color(0xFF471263);
  static const Color purpleLight = Color(0xFFF2E7FA);
  static const Color background = Color(0xFFF8F5FA);
  static const Color textDark = Color(0xFF241832);
  static const Color muted = Color(0xFF82738F);
  static const Color border = Color(0xFFECE4F1);

  bool _isPending(Booking b) =>
      !b.cancelled && b.status.toLowerCase() == 'pending';

  Future<void> _reviewBooking(
    BuildContext context,
    AppState state,
    Booking booking,
    String status,
  ) async {
    final noteController = TextEditingController();

    final isApproved = status == 'approved';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          isApproved ? 'Setujui Pengajuan?' : 'Tolak Pengajuan?',
          style: const TextStyle(
            color: textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${booking.labName}\nPemohon: ${booking.userName ?? '-'}',
              style: const TextStyle(
                color: muted,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: isApproved
                    ? 'Catatan (opsional)'
                    : 'Alasan penolakan',
                hintText: 'Tulis catatan...',
                filled: true,
                fillColor: background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: purple),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: muted),
            ),
          ),
          FilledButton(
            onPressed: () {
              if (!isApproved &&
                  noteController.text.trim().isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Alasan penolakan wajib diisi.'),
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext, true);
            },
            style: FilledButton.styleFrom(
              backgroundColor:
                  isApproved ? const Color(0xFF168451) : Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: Text(isApproved ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      final error = await state.reviewBooking(
        booking,
        status,
        note: noteController.text.trim(),
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              error == null ? purple : Colors.red.shade700,
          content: Text(
            error ??
                (isApproved
                    ? 'Pengajuan berhasil disetujui.'
                    : 'Pengajuan berhasil ditolak.'),
          ),
        ),
      );
    }

    noteController.dispose();
  }

  Future<void> _cancelBooking(
    BuildContext context,
    AppState state,
    Booking booking,
  ) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Batalkan Reservasi?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
        content: Text(
          '${booking.labName}, ${fmtTime(booking.start)} - ${fmtTime(booking.end)}',
          style: const TextStyle(color: muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            child: const Text('Ya, batalkan'),
          ),
        ],
      ),
    );

    if (yes != true || !context.mounted) return;

    final error = await state.cancelBooking(booking);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(error ?? 'Reservasi berhasil dibatalkan.'),
        backgroundColor:
            error == null ? purple : Colors.red.shade700,
      ),
    );
  }

  String _statusLabel(Booking b) {
    if (b.cancelled) return 'Dibatalkan';

    switch (b.status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      default:
        return b.status;
    }
  }

  Color _statusColor(Booking b) {
    if (b.cancelled) return Colors.grey;

    switch (b.status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFD97706);
      case 'approved':
        return const Color(0xFF168451);
      case 'rejected':
        return const Color(0xFFDC3636);
      default:
        return muted;
    }
  }

  Widget _statusBadge(Booking b) {
    final color = _statusColor(b);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(b),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: purple),
          const SizedBox(width: 9),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: muted,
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

  Widget _bookingCard(
    BuildContext context,
    AppState state,
    Booking booking,
  ) {
    final isLecturer = state.canReviewBookings;
    final isAdmin = state.isAdmin;
    final isStudent = !isLecturer && !isAdmin;

    final canReview = isLecturer && _isPending(booking);
    final now = DateTime.now();

    final canCancel = isStudent &&
        !booking.cancelled &&
        booking.end.isAfter(now);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.035),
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
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: purpleLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.meeting_room_rounded,
                  color: purple,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.labName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 5),
                    if ((isLecturer || isAdmin) &&
                        booking.userName != null)
                      Text(
                        'Pemohon: ${booking.userName}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: muted,
                        ),
                      ),
                  ],
                ),
              ),
              _statusBadge(booking),
            ],
          ),

          const SizedBox(height: 15),
          const Divider(color: border, height: 1),
          const SizedBox(height: 14),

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

          if (booking.reviewNote.trim().isNotEmpty &&
              booking.status.toLowerCase() != 'pending') ...[
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                'Catatan: ${booking.reviewNote}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
            ),
          ],

          if (canReview) ...[
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _reviewBooking(
                      context,
                      state,
                      booking,
                      'rejected',
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 17,
                    ),
                    label: const Text('Tolak'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade600,
                      side: BorderSide(
                        color: Colors.red.shade200,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _reviewBooking(
                      context,
                      state,
                      booking,
                      'approved',
                    ),
                    icon: const Icon(
                      Icons.check_rounded,
                      size: 17,
                    ),
                    label: const Text('Setujui'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF168451),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (canCancel) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _cancelBooking(
                  context,
                  state,
                  booking,
                ),
                icon: const Icon(
                  Icons.cancel_outlined,
                  size: 16,
                ),
                label: const Text('Batalkan reservasi'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyState(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: purpleLight,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(
                icon,
                size: 37,
                color: purple,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: muted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    final isLecturer = s.canReviewBookings;
    final isAdmin = s.isAdmin;

    final now = DateTime.now();

    final List<String> tabLabels;
    final List<IconData> tabIcons;
    final List<List<Booking>> tabItems;

    if (isLecturer) {
      // DOSEN: pengajuan menunggu dan pengajuan yang sudah diproses.
      tabLabels = ['Pengajuan Masuk', 'Sudah Diproses'];
      tabIcons = [
        Icons.inbox_outlined,
        Icons.task_alt_rounded,
      ];

      tabItems = [
        s.bookings.where(_isPending).toList(),
        s.bookings.where((b) => !_isPending(b)).toList(),
      ];
    } else if (isAdmin) {
      // ADMIN: hanya melihat seluruh data.
      tabLabels = ['Semua Reservasi', 'Menunggu'];
      tabIcons = [
        Icons.list_alt_rounded,
        Icons.hourglass_empty_rounded,
      ];

      tabItems = [
        [...s.bookings],
        s.bookings.where(_isPending).toList(),
      ];
    } else {
      // MAHASISWA: reservasi sendiri dan riwayat.
      tabLabels = ['Akan Datang', 'Riwayat'];
      tabIcons = [
        Icons.event_available_outlined,
        Icons.history_rounded,
      ];

      tabItems = [
        s.bookings
            .where(
              (b) => !b.cancelled && b.end.isAfter(now),
            )
            .toList(),
        s.bookings
            .where(
              (b) => b.cancelled || !b.end.isAfter(now),
            )
            .toList(),
      ];
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: purple,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Text(
            isLecturer
                ? 'Penerimaan Reservasi Lab'
                : isAdmin
                    ? 'Reservasi Laboratorium'
                    : 'Reservasi Saya',
            style: const TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 9),
              child: TabBar(
                indicator: BoxDecoration(
                  color: purple,
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: muted,
                labelStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
                tabs: [
                  for (int i = 0; i < 2; i++)
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(tabIcons[i], size: 16),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              tabLabels[i],
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isLecturer && i == 0) ...[
                            const SizedBox(width: 5),
                            Text(
                              '${tabItems[i].length}',
                              style: const TextStyle(
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            for (int i = 0; i < 2; i++)
              RefreshIndicator(
                color: purple,
                onRefresh: s.refresh,
                child: tabItems[i].isEmpty
                    ? ListView(
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: 430,
                            child: _emptyState(
                              isLecturer && i == 0
                                  ? Icons.inbox_outlined
                                  : Icons.event_busy_rounded,
                              isLecturer && i == 0
                                  ? 'Belum Ada Pengajuan'
                                  : isAdmin
                                      ? 'Belum Ada Data Reservasi'
                                      : i == 0
                                          ? 'Belum Ada Reservasi'
                                          : 'Belum Ada Riwayat',
                              isLecturer && i == 0
                                  ? 'Pengajuan peminjaman dari mahasiswa akan tampil di sini.'
                                  : isAdmin
                                      ? 'Data reservasi akan tampil di sini.'
                                      : 'Data reservasi kamu akan tampil di sini.',
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: tabItems[i].length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final booking = tabItems[i][index];

                          return _bookingCard(
                            context,
                            s,
                            booking,
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
