import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// A real-time GPS location record stored in Firebase Realtime Database
class LiveGpsUserRecord {
  final String normalizedPhone;
  final String phone;
  final String name;
  final String role; // 'technician' | 'customer' | 'admin'
  final String category;
  final double lat;
  final double lng;
  final double accuracyMeters;
  final double speedKmh;
  final bool isOnline;
  final DateTime updatedAt;

  const LiveGpsUserRecord({
    required this.normalizedPhone,
    required this.phone,
    required this.name,
    required this.role,
    required this.category,
    required this.lat,
    required this.lng,
    required this.accuracyMeters,
    required this.speedKmh,
    required this.isOnline,
    required this.updatedAt,
  });

  /// Considered freshly live if marked online and updated within the last 10 minutes
  bool get isFreshLive =>
      isOnline && DateTime.now().difference(updatedAt).inMinutes < 10;

  factory LiveGpsUserRecord.fromJson(
    String key,
    Map<String, dynamic> json,
  ) {
    return LiveGpsUserRecord(
      normalizedPhone: key,
      phone: (json['phone'] ?? key).toString(),
      name: (json['name'] ?? 'ຜູ້ໃຊ້ ProfixLaos').toString(),
      role: (json['role'] ?? 'technician').toString(),
      category: (json['category'] ?? '').toString(),
      lat: double.tryParse(json['lat']?.toString() ?? '') ?? 17.9757,
      lng: double.tryParse(json['lng']?.toString() ?? '') ?? 102.6331,
      accuracyMeters:
          double.tryParse(json['accuracy_m']?.toString() ?? '0') ?? 0,
      speedKmh: double.tryParse(json['speed_kmh']?.toString() ?? '0') ?? 0,
      isOnline: json['is_online'] == true,
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'name': name,
        'role': role,
        'category': category,
        'lat': lat,
        'lng': lng,
        'accuracy_m': accuracyMeters,
        'speed_kmh': speedKmh,
        'is_online': isOnline,
        'updated_at': updatedAt.toIso8601String(),
      };
}

/// Real-Time GPS Service backed by Firebase Realtime Database REST API (100% Free Spark Plan)
/// Works seamlessly on Android APK, iOS, and Web Chrome with zero native SDK lock-in.
class LiveGpsService extends ChangeNotifier {
  static final LiveGpsService instance = LiveGpsService._();
  LiveGpsService._();

  static const String firebaseDatabaseUrl =
      'https://profixlaos-default-rtdb.asia-southeast1.firebasedatabase.app';

  Timer? _broadcastTimer;
  bool _isSharing = false;
  bool _isBusy = false;
  String? _sharingPhone;
  String? _sharingName;
  String? _sharingRole;
  String? _sharingCategory;
  double? _myLat;
  double? _myLng;
  double? _myAccuracy;
  DateTime? _lastSentAt;
  String? _lastError;

  bool get isSharing => _isSharing;
  bool get isBusy => _isBusy;
  String? get sharingPhone => _sharingPhone;
  double? get myLat => _myLat;
  double? get myLng => _myLng;
  double? get myAccuracy => _myAccuracy;
  DateTime? get lastSentAt => _lastSentAt;
  String? get lastError => _lastError;

  /// Normalizes Lao phone numbers so `020 9988 7766`, `2099887766`, and `+8562099887766`
  /// all resolve to the exact same Firebase key (`2099887766`).
  static String normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('856') && digits.length > 8) {
      digits = digits.substring(3);
    }
    if (digits.startsWith('0') && digits.length > 7) {
      digits = digits.substring(1);
    }
    return digits;
  }

  /// Distance in kilometers between two GPS coordinates
  static double distanceKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2) / 1000.0;
  }

  /// Requests permission and reads the device's real GPS coordinates
  Future<Position> getCurrentDevicePosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('ກະລຸນາເປີດ GPS (Location) ໃນໂທລະສັບກ່ອນ!');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('ກະລຸນາກົດອະນຸຍາດການເຂົ້າເຖິງ GPS ເພື່ອແຊຣ໌ຕຳແໜ່ງ!');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'ສິດ GPS ຖືກປິດຖາວອນ — ກະລຸນາເຂົ້າ Settings ➔ Permissions ➔ Location ແລ້ວເປີດອະນຸຍາດ.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  /// Starts broadcasting this device's real GPS coordinates to Firebase every 5 seconds
  Future<bool> startSharing({
    required String phone,
    required String name,
    required String role,
    String category = '',
  }) async {
    final key = normalizePhone(phone);
    if (key.length < 6) {
      _lastError = 'ກະລຸນາໃສ່ເບີໂທລະສັບໃຫ້ຖືກຕ້ອງກ່ອນ (ເຊັ່ນ: 020 5555 1234)';
      notifyListeners();
      return false;
    }

    _isBusy = true;
    _lastError = null;
    notifyListeners();

    try {
      final pos = await getCurrentDevicePosition();
      _sharingPhone = phone.trim();
      _sharingName = name.trim().isEmpty ? 'ຜູ້ໃຊ້ ProfixLaos' : name.trim();
      _sharingRole = role;
      _sharingCategory = category;
      _myLat = pos.latitude;
      _myLng = pos.longitude;
      _myAccuracy = pos.accuracy;
      _isSharing = true;

      await _pushLocationToFirebase(
        key: key,
        pos: pos,
        isOnline: true,
      );

      _broadcastTimer?.cancel();
      _broadcastTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _refreshAndPush(key),
      );

      _isBusy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString().replaceFirst('Exception: ', '');
      _isBusy = false;
      _isSharing = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _refreshAndPush(String key) async {
    if (!_isSharing) return;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _myLat = pos.latitude;
      _myLng = pos.longitude;
      _myAccuracy = pos.accuracy;
      await _pushLocationToFirebase(key: key, pos: pos, isOnline: true);
      notifyListeners();
    } catch (_) {
      // Keep last known coordinates if a single GPS tick times out
    }
  }

  Future<void> _pushLocationToFirebase({
    required String key,
    required Position pos,
    required bool isOnline,
  }) async {
    final now = DateTime.now();
    final speedKmh = pos.speed > 0 ? pos.speed * 3.6 : 0.0;
    final payload = LiveGpsUserRecord(
      normalizedPhone: key,
      phone: _sharingPhone ?? key,
      name: _sharingName ?? 'ຜູ້ໃຊ້ ProfixLaos',
      role: _sharingRole ?? 'technician',
      category: _sharingCategory ?? '',
      lat: pos.latitude,
      lng: pos.longitude,
      accuracyMeters: pos.accuracy,
      speedKmh: speedKmh,
      isOnline: isOnline,
      updatedAt: now,
    );

    final uri = Uri.parse('$firebaseDatabaseUrl/live_locations/$key.json');
    final resp = await http
        .put(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      _lastSentAt = now;
      _lastError = null;
    } else {
      throw Exception(
        'Firebase Error (${resp.statusCode}): ກວດສອບວ່າ Realtime Database ເປີດ Test mode ແລ້ວ',
      );
    }
  }

  /// Stops live GPS broadcasting and marks the user offline in Firebase
  Future<void> stopSharing() async {
    _broadcastTimer?.cancel();
    _broadcastTimer = null;
    final phone = _sharingPhone;
    _isSharing = false;
    notifyListeners();

    if (phone != null && _myLat != null && _myLng != null) {
      final key = normalizePhone(phone);
      try {
        final uri = Uri.parse('$firebaseDatabaseUrl/live_locations/$key.json');
        await http
            .patch(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'is_online': false,
                'updated_at': DateTime.now().toIso8601String(),
              }),
            )
            .timeout(const Duration(seconds: 6));
      } catch (_) {}
    }
  }

  /// Fetches all live GPS records from Firebase Realtime Database
  Future<List<LiveGpsUserRecord>> fetchAllLiveLocations() async {
    try {
      final uri = Uri.parse('$firebaseDatabaseUrl/live_locations.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200 || resp.body == 'null' || resp.body.isEmpty) {
        return const [];
      }
      final decoded = jsonDecode(resp.body);
      if (decoded is! Map<String, dynamic>) return const [];

      final list = <LiveGpsUserRecord>[];
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          list.add(LiveGpsUserRecord.fromJson(key, value));
        }
      });
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    } catch (_) {
      return const [];
    }
  }

  /// Fetches a specific user's real live GPS record by phone number
  Future<LiveGpsUserRecord?> fetchByPhone(String phone) async {
    final key = normalizePhone(phone);
    if (key.length < 6) return null;
    try {
      final uri = Uri.parse('$firebaseDatabaseUrl/live_locations/$key.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200 || resp.body == 'null' || resp.body.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(resp.body);
      if (decoded is Map<String, dynamic>) {
        return LiveGpsUserRecord.fromJson(key, decoded);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
