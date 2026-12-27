import 'dart:async';

import 'package:geolocator/geolocator.dart';

enum LocationIssue {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unknown,
}

enum LocationAccess {
  granted,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
}

class LocationException implements Exception {
  const LocationException(this.message, {this.issue = LocationIssue.unknown});

  final String message;
  final LocationIssue issue;

  @override
  String toString() => message;
}

class LocationService {
  const LocationService._();

  static const _gpsOffMessage =
      'GPS sedang mati. Aktifkan layanan lokasi di pengaturan HP, lalu coba lagi.';
  static const _deniedForeverMessage =
      'Izin lokasi ditolak permanen. Buka pengaturan aplikasi lalu aktifkan izin Lokasi.';

  /// Memeriksa layanan GPS dan izin lokasi. Izin yang belum permanen diminta
  /// langsung ke pengguna.
  static Future<LocationAccess> checkAccess() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return LocationAccess.serviceDisabled;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationAccess.granted,
      LocationPermission.deniedForever =>
        LocationAccess.permissionDeniedForever,
      _ => LocationAccess.permissionDenied,
    };
  }

  static Future<Position> getCurrentPosition() async {
    final access = await checkAccess();
    switch (access) {
      case LocationAccess.serviceDisabled:
        throw const LocationException(
          _gpsOffMessage,
          issue: LocationIssue.serviceDisabled,
        );
      case LocationAccess.permissionDeniedForever:
        throw const LocationException(
          _deniedForeverMessage,
          issue: LocationIssue.permissionDeniedForever,
        );
      case LocationAccess.permissionDenied:
        throw const LocationException(
          'Izin lokasi ditolak. Aplikasi butuh akses lokasi untuk menandai tempat makan.',
          issue: LocationIssue.permissionDenied,
        );
      case LocationAccess.granted:
        break;
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on TimeoutException {
      throw const LocationException(
        'Lokasi tidak didapat dalam 20 detik. Coba di area terbuka lalu ulangi.',
        issue: LocationIssue.timeout,
      );
    } on LocationServiceDisabledException {
      throw const LocationException(
        _gpsOffMessage,
        issue: LocationIssue.serviceDisabled,
      );
    } on PermissionDeniedException {
      throw const LocationException(
        'Izin lokasi ditolak. Aplikasi butuh akses lokasi untuk menandai tempat makan.',
        issue: LocationIssue.permissionDenied,
      );
    }
  }

  static Future<bool> openLocationSettings() =>
      Geolocator.openLocationSettings();

  static Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
