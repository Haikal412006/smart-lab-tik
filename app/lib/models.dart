import 'package:flutter/material.dart';
import 'theme.dart';

enum LabStatus { available, inUse, maintenance }

extension LabStatusX on LabStatus {
  String get label => switch (this) {
        LabStatus.available => 'Tersedia',
        LabStatus.inUse => 'Sedang Dipakai',
        LabStatus.maintenance => 'Perawatan',
      };
  Color get color => switch (this) {
        LabStatus.available => AppColors.ok,
        LabStatus.inUse => AppColors.busy,
        LabStatus.maintenance => AppColors.maint,
      };
  IconData get icon => switch (this) {
        LabStatus.available => Icons.check_circle_rounded,
        LabStatus.inUse => Icons.timelapse_rounded,
        LabStatus.maintenance => Icons.build_circle_rounded,
      };
}

LabStatus statusFrom(String? s) => switch (s) {
      'inUse' => LabStatus.inUse,
      'maintenance' => LabStatus.maintenance,
      _ => LabStatus.available,
    };

IconData iconFor(String? k) => switch (k) {
      'router' => Icons.router_rounded,
      'code' => Icons.code_rounded,
      'storage' => Icons.storage_rounded,
      'movie' => Icons.movie_creation_rounded,
      'security' => Icons.security_rounded,
      'cloud' => Icons.cloud_rounded,
      _ => Icons.computer_rounded,
    };

enum UserRole { mahasiswa, dosen, admin }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.mahasiswa => 'Mahasiswa',
        UserRole.dosen => 'Dosen',
        UserRole.admin => 'Admin',
      };
  String get idLabel => switch (this) {
        UserRole.mahasiswa => 'NIM',
        UserRole.dosen => 'NIP / NIDN',
        UserRole.admin => 'Username',
      };
}

class UserProfile {
  const UserProfile({required this.name, required this.id, required this.role});
  final String name, id;
  final UserRole role;
  factory UserProfile.fromJson(Map<String, dynamic> j) =>
    UserProfile(
      name: (j['name'] ?? '') as String,
      id: (j['identifier'] ?? j['id'] ?? '') as String,
      role: UserRole.values.firstWhere(
        (r) => r.name == j['role'],
        orElse: () => UserRole.mahasiswa,
      ),
    );
}

class Lab {
  Lab({
    required this.id,
    required this.name,
    required this.room,
    required this.floor,
    required this.capacity,
    required this.pcCount,
    required this.facilities,
    required this.icon,
    required this.updatedAt,
    required this.mode,
    required this.status,
    required this.occupancy,
    this.activity,
  });

  final String id, name, room, mode; // mode: auto | manual
  final int floor, capacity, pcCount, occupancy;
  final List<String> facilities;
  final IconData icon;
  final LabStatus status;
  final String? activity;
  final DateTime updatedAt;

  double get ratio => capacity == 0 ? 0 : (occupancy / capacity).clamp(0.0, 1.0);

  factory Lab.fromJson(Map<String, dynamic> j) => Lab(
        id: j['id'] as String,
        name: j['name'] as String,
        room: (j['room'] ?? '') as String,
        floor: (j['floor'] ?? 1) as int,
        capacity: (j['capacity'] ?? 0) as int,
        pcCount: (j['pc_count'] ?? 0) as int,
        facilities: List<String>.from(j['facilities'] ?? const []),
        icon: iconFor(j['icon'] as String?),
        mode: (j['mode'] ?? 'auto') as String,
        status: statusFrom(j['status'] as String?),
        occupancy: (j['occupancy'] ?? 0) as int,
        activity: j['activity'] as String?,
        updatedAt: DateTime.tryParse((j['updated_at'] ?? '') as String)?.toLocal() ?? DateTime.now(),
      );
}

class ScheduleSlot {
  const ScheduleSlot({
    required this.id,
    required this.labId,
    required this.day,
    required this.start,
    required this.end,
    required this.title,
    required this.lecturer,
  });
  final int id, day; // day: 0 = Senin ... 6 = Minggu
  final String labId, start, end, title, lecturer; // start/end: "HH:MM"

  static int _m(String t) {
    final p = t.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  int get startMin => _m(start);
  int get endMin => _m(end);

  factory ScheduleSlot.fromJson(Map<String, dynamic> j) => ScheduleSlot(
        id: j['id'] as int,
        labId: j['lab_id'] as String,
        day: j['day'] as int,
        start: j['start'] as String,
        end: j['end'] as String,
        title: j['title'] as String,
        lecturer: (j['lecturer'] ?? '') as String,
      );
}

class Booking {
  Booking({
    required this.id,
    required this.labId,
    required this.labName,
    required this.start,
    required this.end,
    required this.purpose,
    this.userName,
    this.cancelled = false,
    this.status = 'approved',
    this.reviewNote = '',
    this.reviewedBy = '',
  });
  final String id, labId, labName, purpose;
  final String? userName;
  final DateTime start, end;
  final String status, reviewNote, reviewedBy;
  bool cancelled;

  String get statusLabel => switch (status) {
        'pending' => 'Menunggu',
        'approved' => 'Disetujui',
        'rejected' => 'Ditolak',
        _ => status,
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: '${j['id']}',
        labId: j['lab_id'] as String,
        labName: j['lab_name'] as String,
        start: DateTime.parse(j['start'] as String),
        end: DateTime.parse(j['end'] as String),
        purpose: j['purpose'] as String,
        userName: j['user_name'] as String?,
        cancelled: (j['cancelled'] ?? false) as bool,
        status: (j['status'] ?? 'approved') as String,
        reviewNote: (j['review_note'] ?? '') as String,
        reviewedBy: (j['reviewed_by'] ?? '') as String,
      );
}

class AppNotif {
  AppNotif({
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
    this.read = false,
  });
  final String title, body;
  final DateTime time;
  final IconData icon;
  final Color color;
  bool read;
}
