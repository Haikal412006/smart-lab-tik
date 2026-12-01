
import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.status, this.offline = false});

  final String message;
  final int? status;
  final bool offline;

  @override
  String toString() => message;
}

class ApiService {
  SharedPreferences? _prefs;

  // Kompatibilitas dengan halaman lama.
  String get baseUrl => 'Firebase (tanpa server)';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void Function()? onUnauthorized;
  void Function(bool online)? onConnection;
  void Function(Map<String, dynamic> data)? onBookingEvent;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> setBaseUrl(String url) async {
    // Tidak digunakan lagi. Semua data menggunakan Firebase.
  }

  Future<bool> ping() async {
    try {
      if (_auth.currentUser == null) return false;

      await _firestore.collection('labs').limit(1).get();
      onConnection?.call(true);
      return true;
    } catch (_) {
      onConnection?.call(false);
      return false;
    }
  }

  // PROFIL DAN AUTENTIKASI

  Future<UserProfile> _getFirebaseProfile(User user) async {
    final snapshot = await _firestore
        .collection('user_profiles')
        .doc(user.uid)
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      throw ApiException('Profil pengguna tidak ditemukan.');
    }

    final data = snapshot.data()!;
    final profile = UserProfile.fromJson(data);

    if (profile.id.isEmpty || profile.name.isEmpty) {
      throw ApiException('Data profil pengguna tidak lengkap.');
    }

    await _prefs?.setString('user', jsonEncode(data));

    return profile;
  }

  Future<UserProfile> login(
    String id,
    String pw,
    UserRole role,
  ) async {
    final identifier = id.trim();

    if (identifier.isEmpty || pw.isEmpty) {
      throw ApiException('ID dan password wajib diisi.');
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: '${identifier.toLowerCase()}@smartlab.local',
        password: pw,
      );

      final user = credential.user;

      if (user == null) {
        throw ApiException('Login Firebase gagal.');
      }

      final profile = await _getFirebaseProfile(user);

      if (profile.role != role) {
        await _auth.signOut();
        throw ApiException(
          'Role akun tidak sesuai dengan pilihan login.',
        );
      }

      return profile;
    } on FirebaseAuthException catch (e) {
      throw ApiException(
        switch (e.code) {
          'user-not-found' => 'Akun tidak ditemukan.',
          'wrong-password' => 'Password salah.',
          'invalid-credential' => 'ID atau password salah.',
          'invalid-email' => 'Format akun tidak valid.',
          'too-many-requests' => 'Terlalu banyak percobaan login.',
          'network-request-failed' => 'Periksa koneksi internet.',
          'user-disabled' => 'Akun dinonaktifkan.',
          _ => 'Login gagal: ${e.message ?? e.code}',
        },
      );
    } on FirebaseException catch (e) {
      throw ApiException(
        'Gagal mengambil profil: ${e.message ?? e.code}',
      );
    }
  }

  Future<UserProfile?> restore() async {
    final user = _auth.currentUser;

    if (user == null) {
      await _prefs?.remove('user');
      return null;
    }

    try {
      return await _getFirebaseProfile(user);
    } catch (e) {
      debugPrint('Pemulihan sesi gagal: $e');
      return null;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    await _prefs?.remove('user');
  }

  Future<void> _requireLogin() async {
    if (_auth.currentUser == null) {
      throw ApiException('Silakan login terlebih dahulu.');
    }
  }

  Future<Map<String, dynamic>> _profileData() async {
    await _requireLogin();

    final uid = _auth.currentUser!.uid;
    final snapshot = await _firestore
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      throw ApiException('Profil pengguna tidak ditemukan.');
    }

    return snapshot.data()!;
  }

  // ADAPTER DATA

  List<Lab> _labs(dynamic data) {
    return (data as List)
        .map((e) => Lab.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Map<String, List<ScheduleSlot>> _group(dynamic data) {
    final result = <String, List<ScheduleSlot>>{};

    for (final item in data as List) {
      final schedule = ScheduleSlot.fromJson(
        item as Map<String, dynamic>,
      );

      (result[schedule.labId] ??= []).add(schedule);
    }

    return result;
  }

  Future<Map<String, dynamic>> _labData(String labId) async {
    final doc = await _firestore.collection('labs').doc(labId).get();

    if (!doc.exists || doc.data() == null) {
      throw ApiException('Laboratorium tidak ditemukan.');
    }

    return {'id': doc.id, ...doc.data()!};
  }

  Future<String> _labName(String labId) async {
    try {
      final data = await _labData(labId);
      return (data['name'] ?? labId).toString();
    } catch (_) {
      return labId;
    }
  }

  // LABORATORIUM

  Future<List<Lab>> fetchLabs({
    bool forceRefresh = false,
  }) async {
    await _requireLogin();

    const cacheDuration = Duration(seconds: 30);
    final cached = _prefs?.getString('labs_cache');
    final cachedAt = _prefs?.getInt('labs_cache_time');

    if (!forceRefresh && cached != null && cachedAt != null) {
      final age =
          DateTime.now().millisecondsSinceEpoch - cachedAt;

      if (age < cacheDuration.inMilliseconds) {
        return _labs(jsonDecode(cached));
      }
    }

    try {
      final snapshot = await _firestore.collection('labs').get();

      final data = snapshot.docs.map((doc) {
        return <String, dynamic>{
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();

      data.sort((a, b) =>
          (a['name'] ?? '').toString().compareTo(
                (b['name'] ?? '').toString(),
              ));

      await _prefs?.setString('labs_cache', jsonEncode(data));
      await _prefs?.setInt(
        'labs_cache_time',
        DateTime.now().millisecondsSinceEpoch,
      );

      return _labs(data);
    } on FirebaseException catch (e) {
      if (cached != null &&
          (e.code == 'unavailable' ||
              e.code == 'deadline-exceeded')) {
        return _labs(jsonDecode(cached));
      }

      throw ApiException(
        'Gagal mengambil data lab: ${e.message ?? e.code}',
      );
    }
  }

  List<Lab> cachedLabs() {
    final cached = _prefs?.getString('labs_cache');
    return cached == null ? [] : _labs(jsonDecode(cached));
  }

  Future<Lab> createLab(Map<String, dynamic> data) async {
    await _requireLogin();

    final profile = await _profileData();
    if (profile['role'] != 'admin') {
      throw ApiException('Hanya admin yang dapat menambah lab.');
    }

    final id = (data['id'] ?? data['code'] ?? '')
        .toString()
        .trim();

    if (id.isEmpty) {
      throw ApiException('Kode laboratorium wajib diisi.');
    }

    final payload = Map<String, dynamic>.from(data)
      ..remove('id')
      ..['code'] = data['code'] ?? id
      ..['updated_at'] = DateTime.now().toIso8601String();

    await _firestore.collection('labs').doc(id).set(payload);

    await _clearLabCache();
    return Lab.fromJson({'id': id, ...payload});
  }

  Future<Lab> editLab(
    String labId,
    Map<String, dynamic> data,
  ) async {
    await _requireLogin();

    final profile = await _profileData();
    if (profile['role'] != 'admin') {
      throw ApiException('Hanya admin yang dapat mengedit lab.');
    }

    final payload = Map<String, dynamic>.from(data)
      ..remove('id')
      ..['updated_at'] = DateTime.now().toIso8601String();

    await _firestore.collection('labs').doc(labId).update(payload);

    await _clearLabCache();

    return Lab.fromJson(await _labData(labId));
  }

  Future<void> deleteLab(String labId) async {
    await _requireLogin();

    final profile = await _profileData();
    if (profile['role'] != 'admin') {
      throw ApiException('Hanya admin yang dapat menghapus lab.');
    }

    final bookings = await _firestore
        .collection('bookings')
        .where('lab_code', isEqualTo: labId)
        .get();

    if (bookings.docs.isNotEmpty) {
      throw ApiException(
        'Lab memiliki riwayat booking. Hapus atau arsipkan booking terlebih dahulu.',
      );
    }

    await _firestore.collection('labs').doc(labId).delete();
    await _clearLabCache();
  }

  Future<Lab> setLabStatus(
    String labId,
    String status,
  ) async {
    await _requireLogin();

    final profile = await _profileData();
    if (profile['role'] != 'admin') {
      throw ApiException('Hanya admin yang dapat mengubah status lab.');
    }

    await _firestore.collection('labs').doc(labId).update({
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    });

    await _clearLabCache();
    return Lab.fromJson(await _labData(labId));
  }

  Future<void> _clearLabCache() async {
    await _prefs?.remove('labs_cache');
    await _prefs?.remove('labs_cache_time');
  }

  // JADWAL

  Future<Map<String, List<ScheduleSlot>>> fetchSchedules() async {
    await _requireLogin();

    final cached = _prefs?.getString('sched_cache');

    try {
      final snapshot = await _firestore
          .collection('schedules')
          .get();

      final data = snapshot.docs.map((doc) {
        final raw = doc.data();

        final rawId = raw['id'] ?? doc.id;
        final id = rawId is num
            ? rawId.toInt()
            : int.tryParse(rawId.toString());

        final rawDay = raw['day'];
        final day = rawDay is num
            ? rawDay.toInt()
            : int.tryParse(rawDay.toString());

        if (id == null || day == null) {
          throw ApiException(
            'ID atau hari jadwal ${doc.id} tidak valid.',
          );
        }

        return <String, dynamic>{
          'id': id,
          'lab_id': (raw['lab_code'] ?? raw['lab_id'] ?? '').toString(),
          'day': day,
          'start': (raw['start_time'] ?? raw['start'] ?? '').toString(),
          'end': (raw['end_time'] ?? raw['end'] ?? '').toString(),
          'title': (raw['title'] ?? '').toString(),
          'lecturer': (raw['lecturer'] ?? '').toString(),
        };
      }).toList();

      data.sort((a, b) {
        final labCompare =
            (a['lab_id'] as String).compareTo(b['lab_id'] as String);
        if (labCompare != 0) return labCompare;

        final dayCompare =
            (a['day'] as int).compareTo(b['day'] as int);
        if (dayCompare != 0) return dayCompare;

        return (a['start'] as String).compareTo(b['start'] as String);
      });

      await _prefs?.setString('sched_cache', jsonEncode(data));
      return _group(data);
    } on FirebaseException catch (e) {
      if (cached != null &&
          (e.code == 'unavailable' ||
              e.code == 'deadline-exceeded')) {
        return _group(jsonDecode(cached));
      }

      throw ApiException(
        'Gagal mengambil jadwal: ${e.message ?? e.code}',
      );
    }
  }

  Map<String, List<ScheduleSlot>> cachedSchedules() {
    final cached = _prefs?.getString('sched_cache');
    return cached == null ? {} : _group(jsonDecode(cached));
  }

  Future<int> _nextScheduleId() async {
    final snapshot = await _firestore.collection('schedules').get();

    var maxId = 0;
    for (final doc in snapshot.docs) {
      final value = doc.data()['id'];
      final id = value is num ? value.toInt() : int.tryParse('$value') ?? 0;
      if (id > maxId) maxId = id;
    }

    return maxId + 1;
  }

  Future<ScheduleSlot> addSchedule(
    String labId,
    int day,
    String start,
    String end,
    String title,
    String lecturer,
  ) async {
    await _requireLogin();

    final profile = await _profileData();
    if (profile['role'] != 'admin') {
      throw ApiException('Hanya admin yang dapat menambah jadwal.');
    }

    await _labData(labId);

    final id = await _nextScheduleId();

    final payload = <String, dynamic>{
      'id': id,
      'lab_code': labId,
      'day': day,
      'start_time': start,
      'end_time': end,
      'title': title,
      'lecturer': lecturer,
    };

    await _firestore
        .collection('schedules')
        .doc(id.toString())
        .set(payload);

    await _prefs?.remove('sched_cache');

    return ScheduleSlot.fromJson({
      'id': id,
      'lab_id': labId,
      'day': day,
      'start': start,
      'end': end,
      'title': title,
      'lecturer': lecturer,
    });
  }

  Future<ScheduleSlot> editSchedule(
    int id,
    int day,
    String start,
    String end,
    String title,
    String lecturer,
  ) async {
    await _requireLogin();

    final profile = await _profileData();
    if (profile['role'] != 'admin') {
      throw ApiException('Hanya admin yang dapat mengedit jadwal.');
    }

    final query = await _firestore
        .collection('schedules')
        .where('id', isEqualTo: id)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      throw ApiException('Jadwal tidak ditemukan.');
    }

    final doc = query.docs.first;
    final old = doc.data();
    final labId = (old['lab_code'] ?? old['lab_id'] ?? '').toString();

    await doc.reference.update({
      'day': day,
      'start_time': start,
      'end_time': end,
      'title': title,
      'lecturer': lecturer,
    });

    await _prefs?.remove('sched_cache');

    return ScheduleSlot.fromJson({
      'id': id,
      'lab_id': labId,
      'day': day,
      'start': start,
      'end': end,
      'title': title,
      'lecturer': lecturer,
    });
  }

  Future<void> deleteSchedule(int id) async {
    await _requireLogin();

    final profile = await _profileData();
    if (profile['role'] != 'admin') {
      throw ApiException('Hanya admin yang dapat menghapus jadwal.');
    }

    final query = await _firestore
        .collection('schedules')
        .where('id', isEqualTo: id)
        .get();

    for (final doc in query.docs) {
      await doc.reference.delete();
    }

    await _prefs?.remove('sched_cache');
  }

  // BOOKING

  Future<List<Booking>> fetchBookings({
    bool all = false,
  }) async {
    await _requireLogin();

    final profile = await _profileData();
    final role = profile['role'];

    if (all && role != 'admin' && role != 'dosen') {
      throw ApiException('Kamu tidak memiliki akses melihat semua booking.');
    }

    try {
      final snapshot = await _firestore
          .collection('bookings')
          .get();

      final result = <Booking>[];

      for (final doc in snapshot.docs) {
        final raw = doc.data();

        if (!all) {
          final legacyId = profile['legacy_user_id'];
          final identifier = profile['identifier'];

          final owner = raw['user_id'];
          final isOwner = owner == legacyId ||
              owner.toString() == identifier.toString();

          if (!isOwner) continue;
        }

        final labId = (raw['lab_code'] ?? raw['lab_id'] ?? '').toString();

        result.add(
          Booking.fromJson({
            ...raw,
            'id': doc.id,
            'lab_id': labId,
            'lab_name': await _labName(labId),
            'start': raw['start_at'] ?? raw['start'],
            'end': raw['end_at'] ?? raw['end'],
            'user_name': raw['user_name'] ?? raw['name'] ?? '',
            'cancelled': raw['cancelled'] ?? false,
            'status': raw['status'] ?? 'pending',
            'review_note': raw['review_note'] ?? '',
            'reviewed_by': raw['reviewed_by'] ?? '',
          }),
        );
      }

      result.sort((a, b) => b.start.compareTo(a.start));
      return result;
    } on FirebaseException catch (e) {
      throw ApiException(
        'Gagal mengambil booking: ${e.message ?? e.code}',
      );
    }
  }

  DateTime _parseBookingTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;

    final parsed = DateTime.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw ApiException('Format tanggal booking tidak valid.');
    }

    return parsed;
  }

  Future<Booking> createBooking(
    String labId,
    DateTime start,
    DateTime end,
    String purpose,
  ) async {
    await _requireLogin();

    final profile = await _profileData();

    if (profile['role'] != 'mahasiswa') {
      throw ApiException('Hanya mahasiswa yang dapat membuat booking.');
    }

    if (!end.isAfter(start)) {
      throw ApiException('Waktu selesai harus setelah waktu mulai.');
    }

    if (start.isBefore(DateTime.now())) {
      throw ApiException('Waktu booking tidak boleh di masa lalu.');
    }

    if (end.difference(start) > const Duration(hours: 8)) {
      throw ApiException('Durasi booking maksimal 8 jam.');
    }

    if (purpose.trim().isEmpty) {
      throw ApiException('Tujuan penggunaan lab wajib diisi.');
    }

    final lab = await _labData(labId);

    if (lab['mode'] == 'manual' ||
        lab['status'] == 'maintenance') {
      throw ApiException('Laboratorium tidak tersedia untuk booking.');
    }

    // Pemeriksaan bentrok di sisi aplikasi.
    // Bukan pengganti validasi tepercaya di server.
    final existing = await _firestore
        .collection('bookings')
        .where('lab_code', isEqualTo: labId)
        .get();

    for (final doc in existing.docs) {
      final b = doc.data();
      final status = (b['status'] ?? 'pending').toString();

      if (status == 'cancelled' || status == 'rejected') continue;

      final oldStart = _parseBookingTime(b['start_at'] ?? b['start']);
      final oldEnd = _parseBookingTime(b['end_at'] ?? b['end']);

      if (start.isBefore(oldEnd) && end.isAfter(oldStart)) {
        throw ApiException('Jadwal laboratorium berbenturan dengan booking lain.');
      }
    }

    final ref = _firestore.collection('bookings').doc();

    final payload = <String, dynamic>{
      'id': ref.id,
      'lab_code': labId,
      'user_id': profile['legacy_user_id'] ?? profile['identifier'],
      'user_name': profile['name'] ?? '',
      'purpose': purpose.trim(),
      'start_at': start.toIso8601String(),
      'end_at': end.toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
      'status': 'pending',
      'cancelled': false,
      'review_note': '',
      'reviewed_at': null,
      'reviewed_by': null,
    };

    await ref.set(payload);

    return Booking.fromJson({
      ...payload,
      'lab_id': labId,
      'lab_name': lab['name'] ?? labId,
      'start': payload['start_at'],
      'end': payload['end_at'],
    });
  }

  Future<Booking> reviewBooking(
    String id,
    String status, {
    String note = '',
  }) async {
    await _requireLogin();

    final profile = await _profileData();

    if (profile['role'] != 'dosen') {
      throw ApiException('Hanya dosen yang dapat meninjau booking.');
    }

    if (status != 'approved' && status != 'rejected') {
      throw ApiException('Status review tidak valid.');
    }

    if (status == 'rejected' && note.trim().isEmpty) {
      throw ApiException('Alasan penolakan wajib diisi.');
    }

    final ref = _firestore.collection('bookings').doc(id);
    final snapshot = await ref.get();

    if (!snapshot.exists || snapshot.data() == null) {
      throw ApiException('Booking tidak ditemukan.');
    }

    final old = snapshot.data()!;

    if ((old['status'] ?? 'pending') != 'pending') {
      throw ApiException('Booking sudah ditinjau sebelumnya.');
    }

    await ref.update({
      'status': status,
      'review_note': note.trim(),
      'reviewed_by': profile['name'] ?? profile['identifier'] ?? '',
      'reviewed_at': DateTime.now().toIso8601String(),
    });

    final labId = (old['lab_code'] ?? old['lab_id'] ?? '').toString();

    return Booking.fromJson({
      ...old,
      'id': id,
      'lab_id': labId,
      'lab_name': await _labName(labId),
      'start': old['start_at'] ?? old['start'],
      'end': old['end_at'] ?? old['end'],
      'user_name': old['user_name'] ?? '',
      'cancelled': old['cancelled'] ?? false,
      'status': status,
      'review_note': note.trim(),
      'reviewed_by': profile['name'] ?? '',
    });
  }

  Future<void> cancelBooking(String id) async {
    await _requireLogin();

    final profile = await _profileData();
    final role = profile['role'];

    final ref = _firestore.collection('bookings').doc(id);
    final snapshot = await ref.get();

    if (!snapshot.exists || snapshot.data() == null) {
      throw ApiException('Booking tidak ditemukan.');
    }

    final booking = snapshot.data()!;

    final owner = booking['user_id'];
    final legacyId = profile['legacy_user_id'];
    final identifier = profile['identifier'];

    final isOwner = owner == legacyId ||
        owner.toString() == identifier.toString();

    if (!isOwner && role != 'admin' && role != 'dosen') {
      throw ApiException('Kamu tidak memiliki akses membatalkan booking ini.');
    }

    if ((booking['status'] ?? '') == 'approved') {
      throw ApiException('Booking yang sudah disetujui tidak dapat dibatalkan.');
    }

    await ref.update({
      'status': 'cancelled',
      'cancelled': true,
    });
  }

  // FAVORIT LOKAL

  Set<String> loadFavorites() {
    return (_prefs?.getStringList('fav') ?? <String>[]).toSet();
  }

  Future<void> saveFavorites(Set<String> favorites) async {
    await _prefs?.setStringList('fav', favorites.toList());
  }

  // REAL-TIME FIRESTORE

  void stopStream() {
    // Tidak ada koneksi SSE lagi.
  }

  Stream<Lab> watchLabs() async* {
  await _requireLogin();

  yield* _firestore
      .collection('labs')
      .snapshots()
      .asyncExpand((snapshot) {
    onConnection?.call(true);

    final changes = snapshot.docChanges.where((change) =>
        change.type == DocumentChangeType.added ||
        change.type == DocumentChangeType.modified);

    return Stream<Lab>.fromIterable(
      changes.map((change) {
        return Lab.fromJson({
          'id': change.doc.id,
          ...(change.doc.data() ?? <String, dynamic>{}),
        });
      }),
    );
  });
}
}
