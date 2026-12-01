
import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'models.dart';
import 'utils.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

class AppState extends ChangeNotifier {
  AppState(this.api) {
  api.onUnauthorized = logout;
  api.onConnection = _setOnline;
  api.onBookingEvent = _onBookingEvent;
  }

  final ApiService api;
  final navKey = GlobalKey<NavigatorState>();

  // Mencegah refresh berjalan bersamaan
  bool _refreshing = false;

  UserProfile? user;
  bool booting = true, loading = false, online = true;

  DateTime? lastSync;

  List<Lab> labs = [];
  Map<String, List<ScheduleSlot>> schedules = {};
  List<Booking> bookings = [];

  final List<AppNotif> notifs = [];
  Set<String> favorites = {};

  StreamSubscription<Lab>? _sub;

  // ---- Hak akses pengguna

  bool get isAdmin => user?.role == UserRole.admin;

  // Hanya dosen yang boleh menyetujui atau menolak peminjaman.
  bool get canReviewBookings => user?.role == UserRole.dosen;

  // Admin dan dosen dapat melihat seluruh pengajuan.
  bool get canViewAllBookings =>
      user?.role == UserRole.admin ||
      user?.role == UserRole.dosen;

  int get unread => notifs.where((n) => !n.read).length;

  int count(LabStatus s) =>
      labs.where((l) => l.status == s).length;

  List<ScheduleSlot> allSlots(String labId) =>
      [...(schedules[labId] ?? const <ScheduleSlot>[])]
        ..sort((a, b) => a.day != b.day
            ? a.day.compareTo(b.day)
            : a.startMin.compareTo(b.startMin));

  List<ScheduleSlot> scheduleFor(String labId, int day) =>
      allSlots(labId).where((s) => s.day == day).toList();

  // ---- Siklus sesi

  Future<void> boot() async {
    await api.init();

    favorites = api.loadFavorites();
    user = await api.restore();
    debugPrint(
      'AKUN AKTIF: nama=${user?.name}, ID=${user?.id}, role=${user?.role.name}',
    );

    booting = false;
    notifyListeners();

    if (user != null) await _load();
  }

  Future<void> login(String id, String pw, UserRole role) async {
    user = await api.login(id, pw, role);
        debugPrint(
      'AKUN LOGIN: nama=${user?.name}, ID=${user?.id}, role=${user?.role.name}',
    );
    notifyListeners();
    await _load();
  }

  Future<void> logout() async {
    await api.logout();

    _sub?.cancel();
    _sub = null;

    user = null;
    labs = [];
    schedules = {};
    bookings = [];
    notifs.clear();

    online = true;

    navKey.currentState?.popUntil((r) => r.isFirst);

    notifyListeners();
  }

  Future<void> _load() async {
    loading = true;
    notifyListeners();

    await refresh();

    loading = false;

    await _sub?.cancel();
    _sub = api.watchLabs().listen(_onLab);

    notifyListeners();
  }

  // ---- Refresh data

  Future<void> refresh() async {
    if (user == null || _refreshing) return;

    _refreshing = true;

    try {
      labs = await api.fetchLabs();

      schedules = await api.fetchSchedules();

      bookings = await api.fetchBookings(
        all: canViewAllBookings,
      );

      debugPrint('===== DATA RESERVASI MAHASISWA =====');
      for (final booking in bookings) {
        debugPrint(
          'ID: ${booking.id} | '
          'Lab: ${booking.labId} | '
          'Tanggal: ${booking.start} | '
          'Status: ${booking.status}',
        );
      }
      debugPrint('===== SELESAI DATA RESERVASI =====');

      lastSync = DateTime.now();
      online = true;
    } on ApiException catch (e) {
      if (e.offline) {
        online = false;

        if (labs.isEmpty) {
          labs = api.cachedLabs();
          schedules = api.cachedSchedules();
        }
      }
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  void _setOnline(bool v) {
    if (v == online) return;

    online = v;
    notifyListeners();

    if (v) refresh();
  }

  // ---- Update data dari SSE

  void _onLab(Lab n) {
    final i = labs.indexWhere((l) => l.id == n.id);

    if (i >= 0) {
      if (labs[i].status != n.status) {
        notifs.insert(
          0,
          AppNotif(
            title: n.name,
            body:
                'Status berubah: ${labs[i].status.label} → ${n.status.label}',
            time: DateTime.now(),
            icon: n.status.icon,
            color: n.status.color,
          ),
        );
      }

      labs = [...labs]..[i] = n;
    } else {
      labs = [...labs, n];
    }

    lastSync = DateTime.now();
    notifyListeners();
  }

  // ---- Aksi laboratorium

  Future<String?> setStatus(String labId, String status) async {
    try {
      _onLab(await api.setLabStatus(labId, status));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> saveLab({
    required String code,
    required String name,
    required String room,
    required int floor,
    required int capacity,
    required int pcCount,
    required List<String> facilities,
    bool editing = false,
  }) async {
    try {
      final data = {
        'name': name,
        'room': room,
        'floor': floor,
        'capacity': capacity,
        'pc_count': pcCount,
        'facilities': facilities,
      };

      final lab = editing
          ? await api.editLab(code, data)
          : await api.createLab({'id': code, ...data});

      final index = labs.indexWhere((item) => item.id == lab.id);

      labs = [...labs];

      if (index >= 0) {
        labs[index] = lab;
      } else {
        labs.add(lab);
      }

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> deleteLab(String labId) async {
    try {
      await api.deleteLab(labId);

      labs = labs.where((lab) => lab.id != labId).toList();

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }


  // ---- Notifikasi reservasi real-time dari SSE

  void _onBookingEvent(Map<String, dynamic> data) {
    unawaited(_handleBookingEvent(data));
  }

  Future<void> _handleBookingEvent(
    Map<String, dynamic> data,
  ) async {
    if (user?.role != UserRole.mahasiswa) return;

    final id = '${data['id'] ?? ''}';
    if (id.isEmpty) return;

    // Ambil status lama jika reservasi sudah ada.
    final oldIndex = bookings.indexWhere(
      (booking) => booking.id == id,
    );

    final oldStatus = oldIndex >= 0
        ? bookings[oldIndex].status
        : 'pending';

    try {
      // Ambil reservasi terbaru milik mahasiswa.
      final latestBookings = await api.fetchBookings(
        all: false,
      );

      final newIndex = latestBookings.indexWhere(
        (booking) => booking.id == id,
      );

      // Perbarui daftar reservasi.
      bookings = latestBookings;
      lastSync = DateTime.now();

      // Pastikan reservasi milik mahasiswa ini.
      if (newIndex < 0) {
        notifyListeners();
        return;
      }

      final updated = latestBookings[newIndex];

      // Buat notifikasi jika status berubah.
      if (updated.status != oldStatus &&
          (updated.status == 'approved' ||
              updated.status == 'rejected')) {
        final approved = updated.status == 'approved';

        notifs.insert(
          0,
          AppNotif(
            title: approved
                ? 'Reservasi disetujui'
                : 'Reservasi ditolak',
            body: approved
                ? 'Reservasi ${updated.labName} telah disetujui dosen.'
                : 'Reservasi ${updated.labName} ditolak dosen.'
                    '${updated.reviewNote.isNotEmpty ? ' Catatan: ${updated.reviewNote}' : ''}',
            time: DateTime.now(),
            icon: approved
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            color: approved
                ? const Color(0xFF27845A)
                : const Color(0xFFB54747),
          ),
        );
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memperbarui reservasi real-time: $e');
    }
  }


  // ---- Pengajuan peminjaman mahasiswa

  Future<String?> addBooking(
    Lab lab,
    DateTime start,
    DateTime end,
    String purpose,
  ) async {
    try {
      if (user?.role != UserRole.mahasiswa) {
        return 'Hanya mahasiswa yang dapat mengajukan peminjaman.';
      }

      final b = await api.createBooking(
        lab.id,
        start,
        end,
        purpose,
      );

      bookings = [b, ...bookings];

      notifs.insert(
        0,
        AppNotif(
          title: 'Reservasi dibuat',
          body:
              '${lab.name}, ${fmtDate(start)} ${fmtTime(start)}–${fmtTime(end)}',
          time: DateTime.now(),
          icon: Icons.event_available_rounded,
          color: const Color(0xFF5B1A8C),
        ),
      );

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ---- Persetujuan peminjaman oleh dosen

  Future<String?> reviewBooking(
    Booking booking,
    String status, {
    String note = '',
  }) async {
    if (!canReviewBookings) {
      return 'Hanya dosen yang dapat memproses pengajuan peminjaman.';
    }

    if (status != 'approved' && status != 'rejected') {
      return 'Status persetujuan tidak valid.';
    }

    try {
      final updated = await api.reviewBooking(
        booking.id,
        status,
        note: note,
      );

      final index = bookings.indexWhere(
        (item) => item.id == booking.id,
      );

      if (index >= 0) {
        bookings = [...bookings]..[index] = updated;
      }

      notifs.insert(
        0,
        AppNotif(
          title: status == 'approved'
              ? 'Peminjaman disetujui'
              : 'Peminjaman ditolak',
          body:
              '${booking.labName} · ${booking.userName ?? 'Pengguna'}',
          time: DateTime.now(),
          icon: status == 'approved'
              ? Icons.check_circle_rounded
              : Icons.cancel_rounded,
          color: status == 'approved'
              ? const Color(0xFF27845A)
              : const Color(0xFFB54747),
        ),
      );

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> cancelBooking(Booking b) async {
    try {
      await api.cancelBooking(b.id);

      b.cancelled = true;

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ---- Manajemen jadwal

  Future<String?> addSchedule(
    String labId,
    int day,
    String start,
    String end,
    String title,
    String lecturer,
  ) async {
    try {
      if (!isAdmin) {
        return 'Hanya admin yang dapat mengelola jadwal.';
      }

      final s = await api.addSchedule(
        labId,
        day,
        start,
        end,
        title,
        lecturer,
      );

      schedules = {
        ...schedules,
        labId: [
          ...(schedules[labId] ?? const <ScheduleSlot>[]),
          s,
        ],
      };

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> editSchedule(
    int id,
    int day,
    String start,
    String end,
    String title,
    String lecturer,
  ) async {
    try {
      if (!isAdmin) {
        return 'Hanya admin yang dapat mengelola jadwal.';
      }

      final updated = await api.editSchedule(
        id,
        day,
        start,
        end,
        title,
        lecturer,
      );

      final current =
          schedules[updated.labId] ?? const <ScheduleSlot>[];

      schedules = {
        ...schedules,
        updated.labId: [
          for (final item in current)
            if (item.id != id) item,
          updated,
        ],
      };

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> deleteSchedule(ScheduleSlot s) async {
    try {
      if (!isAdmin) {
        return 'Hanya admin yang dapat mengelola jadwal.';
      }

      await api.deleteSchedule(s.id);

      schedules = {
        ...schedules,
        s.labId: (schedules[s.labId] ?? const <ScheduleSlot>[])
            .where((x) => x.id != s.id)
            .toList(),
      };

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ---- Favorit

  void toggleFavorite(String id) {
    favorites.contains(id)
        ? favorites.remove(id)
        : favorites.add(id);

    api.saveFavorites(favorites);
    notifyListeners();
  }

  // ---- Notifikasi

  void markAllRead() {
    for (final n in notifs) {
      n.read = true;
    }

    notifyListeners();
  }

  // ---- Dispose

  @override
  void dispose() {
    _sub?.cancel();
    api.stopStream();
    super.dispose();
  }
}
