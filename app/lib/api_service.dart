
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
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

/// Client REST + SSE ke server Smart Lab.
class ApiService {
  String baseUrl = 'http://127.0.0.1:5000';

  String? _token;
  SharedPreferences? _prefs;

  final http.Client _client = http.Client();
  http.Client? _streamClient;

  void Function()? onUnauthorized;
  void Function(bool online)? onConnection;
  void Function(Map<String, dynamic> data)? onBookingEvent;

  // ---- inisialisasi
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      baseUrl = 'http://127.0.0.1:5000';
    } else {
      baseUrl = _prefs!.getString('base_url') ??
          'http://127.0.0.1:5000';
    }

    _token = _prefs!.getString('token');

    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser != null) {
      try {
        _token = await firebaseUser.getIdToken();

        if (_token != null) {
          await _prefs!.setString('token', _token!);
        }
      } catch (_) {
        // Gunakan token tersimpan jika sedang offline.
      }
    }
  }

  Future<void> setBaseUrl(String url) async {
    baseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    await _prefs?.setString('base_url', baseUrl);
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // ---- request API
  Future<dynamic> _req(
    String method,
    String path, {
    Object? body,
  }) async {
    http.Response res;

    try {
      final req = http.Request(
        method,
        Uri.parse('$baseUrl/api$path'),
      )..headers.addAll(_headers);

      if (body != null) {
        req.body = jsonEncode(body);
      }

      res = await http.Response.fromStream(
        await _client.send(req).timeout(
          const Duration(seconds: 15),
        ),
      );
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server. Periksa internet atau alamat server.',
        offline: true,
      );
    }

    dynamic data;

    try {
      final responseText = utf8.decode(res.bodyBytes);
      data = responseText.isEmpty ? null : jsonDecode(responseText);
    } catch (_) {}

    if (res.statusCode >= 400) {
      if (res.statusCode == 401 && _token != null) {
        onUnauthorized?.call();
      }

      throw ApiException(
        data is Map && data['error'] != null
            ? '${data['error']}'
            : 'Terjadi kesalahan (${res.statusCode}).',
        status: res.statusCode,
      );
    }

    return data;
  }

  // ---- koneksi server
  Future<bool> ping() async {
    try {
      await _req('GET', '/health');
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---- akun
  Future<UserProfile> login(
    String id,
    String pw,
    UserRole role,
  ) async {
    _token = null;

    // Verifikasi akun lama melalui Flask.
    final d = await _req(
      'POST',
      '/auth/firebase-login',
      body: {
        'identifier': id.trim(),
        'password': pw,
        'role': role.name,
      },
    ) as Map<String, dynamic>;

    // Tukarkan Custom Token dengan sesi Firebase.
    final customToken = d['custom_token'] as String;

    final credential = await FirebaseAuth.instance
        .signInWithCustomToken(customToken);

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw ApiException('Login Firebase gagal.');
    }

    // Ambil Firebase ID Token untuk API Flask.
    final idToken = await firebaseUser.getIdToken();

    if (idToken == null || idToken.isEmpty) {
      throw ApiException('Gagal mendapatkan Firebase ID Token.');
    }

    _token = idToken;

    await _prefs?.setString('token', _token!);
    await _prefs?.setString('user', jsonEncode(d['user']));

    return UserProfile.fromJson(
      d['user'] as Map<String, dynamic>,
    );
  }

  // ---- pemulihan sesi
  Future<UserProfile?> restore() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser != null) {
      try {
        _token = await firebaseUser.getIdToken();

        if (_token != null) {
          await _prefs?.setString('token', _token!);
        }
      } catch (_) {
        // Coba gunakan token tersimpan jika offline.
      }
    }

    if (_token == null) return null;

    try {
      final d = await _req('GET', '/auth/me')
          as Map<String, dynamic>;

      final userData = d['user'] as Map<String, dynamic>;

      await _prefs?.setString('user', jsonEncode(userData));

      return UserProfile.fromJson(userData);
    } on ApiException catch (e) {
      final cached = _prefs?.getString('user');

      if (e.offline && cached != null) {
        return UserProfile.fromJson(
          jsonDecode(cached) as Map<String, dynamic>,
        );
      }

      return null;
    }
  }

  // ---- logout
  Future<void> logout() async {
    _token = null;

    stopStream();

    await FirebaseAuth.instance.signOut();

    await _prefs?.remove('token');
    await _prefs?.remove('user');
  }

  // ---- laboratorium dan jadwal
  List<Lab> _labs(dynamic d) {
    return (d as List)
        .map((e) => Lab.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Map<String, List<ScheduleSlot>> _group(dynamic d) {
    final m = <String, List<ScheduleSlot>>{};

    for (final e in d as List) {
      final s = ScheduleSlot.fromJson(
        e as Map<String, dynamic>,
      );

      (m[s.labId] ??= []).add(s);
    }

    return m;
  }

  Future<List<Lab>> fetchLabs({
    bool forceRefresh = false,
  }) async {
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

    final d = await _req('GET', '/labs');

    await _prefs?.setString('labs_cache', jsonEncode(d));
    await _prefs?.setInt(
      'labs_cache_time',
      DateTime.now().millisecondsSinceEpoch,
    );

    return _labs(d);
  }

  List<Lab> cachedLabs() {
    final c = _prefs?.getString('labs_cache');

    return c == null ? [] : _labs(jsonDecode(c));
  }

  Future<Map<String, List<ScheduleSlot>>> fetchSchedules() async {
    final d = await _req('GET', '/schedules');

    await _prefs?.setString('sched_cache', jsonEncode(d));

    return _group(d);
  }

  Map<String, List<ScheduleSlot>> cachedSchedules() {
    final c = _prefs?.getString('sched_cache');

    return c == null ? {} : _group(jsonDecode(c));
  }

  Future<Lab> createLab(Map<String, dynamic> data) async {
    final d = await _req('POST', '/labs', body: data);
    return Lab.fromJson(d as Map<String, dynamic>);
  }

  Future<Lab> editLab(
    String labId,
    Map<String, dynamic> data,
  ) async {
    final d = await _req('PATCH', '/labs/$labId', body: data);
    return Lab.fromJson(d as Map<String, dynamic>);
  }

  Future<void> deleteLab(String labId) async {
    await _req('DELETE', '/labs/$labId');
  }

  Future<Lab> setLabStatus(
    String labId,
    String status,
  ) async {
    return Lab.fromJson(
      await _req(
        'PATCH',
        '/labs/$labId/status',
        body: {'status': status},
      ) as Map<String, dynamic>,
    );
  }

  Future<ScheduleSlot> addSchedule(
    String labId,
    int day,
    String start,
    String end,
    String title,
    String lecturer,
  ) async {
    final d = await _req(
      'POST',
      '/schedules',
      body: {
        'lab_id': labId,
        'day': day,
        'start': start,
        'end': end,
        'title': title,
        'lecturer': lecturer,
      },
    );

    return ScheduleSlot.fromJson(d as Map<String, dynamic>);
  }

  Future<ScheduleSlot> editSchedule(
    int id,
    int day,
    String start,
    String end,
    String title,
    String lecturer,
  ) async {
    final d = await _req(
      'PATCH',
      '/schedules/$id',
      body: {
        'day': day,
        'start': start,
        'end': end,
        'title': title,
        'lecturer': lecturer,
      },
    );

    return ScheduleSlot.fromJson(d as Map<String, dynamic>);
  }

  Future<void> deleteSchedule(int id) async {
    await _req('DELETE', '/schedules/$id');
  }

  // ---- reservasi
  Future<List<Booking>> fetchBookings({
    bool all = false,
  }) async {
    final d = await _req(
      'GET',
      '/bookings${all ? '?all=1' : ''}',
    );

    return (d as List)
        .map((e) => Booking.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Booking> createBooking(
    String labId,
    DateTime start,
    DateTime end,
    String purpose,
  ) async {
    final d = await _req(
      'POST',
      '/bookings',
      body: {
        'lab_id': labId,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'purpose': purpose,
      },
    );

    return Booking.fromJson(d as Map<String, dynamic>);
  }

  Future<Booking> reviewBooking(
    String id,
    String status, {
    String note = '',
  }) async {
    final d = await _req(
      'PATCH',
      '/bookings/$id/status',
      body: {
        'status': status,
        'review_note': note,
      },
    );

    return Booking.fromJson(d as Map<String, dynamic>);
  }

  Future<void> cancelBooking(String id) async {
    await _req('DELETE', '/bookings/$id');
  }

  // ---- favorit lokal
  Set<String> loadFavorites() {
    return (_prefs?.getStringList('fav') ?? <String>[]).toSet();
  }

  Future<void> saveFavorites(Set<String> f) async {
    await _prefs?.setStringList('fav', f.toList());
  }

  // ---- real-time SSE
  void stopStream() {
    _streamClient?.close();
    _streamClient = null;
  }

  Stream<Lab> watchLabs() async* {
    while (_token != null) {
      final c = http.Client();
      _streamClient = c;

      try {
        final req = http.Request(
          'GET',
          Uri.parse('$baseUrl/api/stream'),
        )
          ..headers['Authorization'] = 'Bearer $_token'
          ..headers['Accept'] = 'text/event-stream';

        final res = await c.send(req);

        if (res.statusCode != 200) {
          throw ApiException('stream ${res.statusCode}');
        }

        onConnection?.call(true);

        String? event;

        await for (final line in res.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
          if (line.startsWith('event:')) {
            event = line.substring(6).trim();
          } else if (line.startsWith('data:')) {
            final data = jsonDecode(
              line.substring(5).trim(),
            ) as Map<String, dynamic>;

            if (event == 'lab') {
              yield Lab.fromJson(data);
            } else if (event == 'booking') {
              onBookingEvent?.call(data);
            }
          } else if (line.isEmpty) {
            event = null;
          }
        }
      } catch (_) {
        // Koneksi terputus, coba sambungkan kembali.
      } finally {
        c.close();

        if (identical(_streamClient, c)) {
          _streamClient = null;
        }
      }

      if (_token == null) break;

      onConnection?.call(false);

      await Future.delayed(
        const Duration(seconds: 4),
      );
    }
  }
}
