import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/booking_model.dart';

/// Lightweight Firebase Realtime Database REST Sync Service (100% Free Spark Plan)
/// Syncs Bookings, Status Notifications (🔔), Loyalty Gift Vouchers, and Permanent Technician Stars
/// across all devices (Android APK ↔ Chrome Web ↔ multiple phones) in real time.
class FirebaseSyncService {
  static const String baseUrl =
      'https://profixlaos-default-rtdb.asia-southeast1.firebasedatabase.app';

  static String _safeKey(String raw) {
    return raw.replaceAll(RegExp(r'[.#$\[\]/]'), '_').trim();
  }

  // ===========================================================================
  // 1. BOOKINGS & REAL-TIME NOTIFICATIONS SYNC (`/bookings`)
  // ===========================================================================

  /// Fetches all bookings from Firebase Realtime Database.
  /// Returns `null` if network fails (caller keeps local cache); returns `[]` if node is empty.
  static Future<List<BookingModel>?> fetchBookings() async {
    try {
      final uri = Uri.parse('$baseUrl/bookings.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 7));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const [];

      final decoded = jsonDecode(resp.body);
      final list = <BookingModel>[];
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((_, value) {
          if (value is Map<String, dynamic>) {
            list.add(BookingModel.fromJson(value));
          }
        });
      } else if (decoded is List) {
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            list.add(BookingModel.fromJson(item));
          }
        }
      }
      // Sort newest bookings first
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (_) {
      return null;
    }
  }

  /// Pushes/updates a single booking record to Firebase (`/bookings/<id>.json`)
  static Future<bool> pushBooking(BookingModel booking) async {
    try {
      final key = _safeKey(booking.id);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/bookings/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(booking.toJson()),
          )
          .timeout(const Duration(seconds: 8));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  /// Seeds multiple bookings into Firebase when `/bookings` is initially empty
  static Future<bool> seedBookings(List<BookingModel> bookings) async {
    try {
      final Map<String, dynamic> map = {};
      for (final b in bookings) {
        final key = _safeKey(b.id);
        if (key.isNotEmpty) {
          map[key] = b.toJson();
        }
      }
      final uri = Uri.parse('$baseUrl/bookings.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(map),
          )
          .timeout(const Duration(seconds: 10));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 2. LOYALTY GIFT VOUCHERS SYNC (`/vouchers`)
  // ===========================================================================

  static Future<List<Map<String, dynamic>>?> fetchVouchersRaw() async {
    try {
      final uri = Uri.parse('$baseUrl/vouchers.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 7));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const [];

      final decoded = jsonDecode(resp.body);
      final list = <Map<String, dynamic>>[];
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((_, value) {
          if (value is Map<String, dynamic>) {
            list.add(value);
          }
        });
      }
      return list;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> pushVoucher(
    String voucherCode,
    Map<String, dynamic> voucherJson,
  ) async {
    try {
      final key = _safeKey(voucherCode);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/vouchers/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(voucherJson),
          )
          .timeout(const Duration(seconds: 8));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 3. PERMANENT TECHNICIAN STARS & REVIEWS SYNC (`/tech_stars`)
  // ===========================================================================

  static Future<Map<String, Map<String, dynamic>>?> fetchAllTechStars() async {
    try {
      final uri = Uri.parse('$baseUrl/tech_stars.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 7));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const {};

      final decoded = jsonDecode(resp.body);
      if (decoded is! Map<String, dynamic>) return const {};

      final result = <String, Map<String, dynamic>>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          result[key] = value;
        }
      });
      return result;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> pushTechStars(
    String technicianId,
    Map<String, dynamic> starData,
  ) async {
    try {
      final key = _safeKey(technicianId);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/tech_stars/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(starData),
          )
          .timeout(const Duration(seconds: 8));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 4. PERMANENT CUSTOMER LOYALTY & RATINGS LEDGER (`/customer_loyalty`)
  // ===========================================================================

  static Future<Map<String, Map<String, dynamic>>?>
      fetchAllCustomerLoyalty() async {
    try {
      final uri = Uri.parse('$baseUrl/customer_loyalty.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 7));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const {};

      final decoded = jsonDecode(resp.body);
      if (decoded is! Map<String, dynamic>) return const {};

      final result = <String, Map<String, dynamic>>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          result[key] = value;
        }
      });
      return result;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> pushCustomerLoyalty(
    String customerId,
    Map<String, dynamic> loyaltyData,
  ) async {
    try {
      final key = _safeKey(customerId);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/customer_loyalty/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(loyaltyData),
          )
          .timeout(const Duration(seconds: 8));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 5. PERMANENT SYSTEM AUDIT LOGS (`/audit_logs`) & SNAPSHOTS (`/admin_snapshots`)
  // ===========================================================================

  static Future<List<Map<String, dynamic>>?> fetchAuditLogsRaw() async {
    try {
      final uri = Uri.parse('$baseUrl/audit_logs.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const [];

      final decoded = jsonDecode(resp.body);
      final list = <Map<String, dynamic>>[];
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((_, value) {
          if (value is Map<String, dynamic>) {
            list.add(value);
          }
        });
      }
      return list;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> pushAuditLog(
    String logId,
    Map<String, dynamic> logJson,
  ) async {
    try {
      final key = _safeKey(logId);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/audit_logs/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(logJson),
          )
          .timeout(const Duration(seconds: 8));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> pushAdminSnapshot(
    String snapshotId,
    Map<String, dynamic> snapshotJson,
  ) async {
    try {
      final key = _safeKey(snapshotId);
      final uri = Uri.parse('$baseUrl/admin_snapshots/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(snapshotJson),
          )
          .timeout(const Duration(seconds: 10));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 6. PERMANENT USER PROFILES SYNC (`/user_profiles`) — SURVIVES NEW BUILDS & PORTS
  // ===========================================================================

  static Future<Map<String, Map<String, dynamic>>?>
      fetchAllUserProfiles() async {
    try {
      final uri = Uri.parse('$baseUrl/user_profiles.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 20));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const {};

      final decoded = jsonDecode(resp.body);
      if (decoded is! Map<String, dynamic>) return const {};

      final result = <String, Map<String, dynamic>>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          result[key] = value;
        }
      });
      return result;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> pushUserProfile(
    String userId,
    Map<String, dynamic> profileJson,
  ) async {
    try {
      final key = _safeKey(userId);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/user_profiles/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(profileJson),
          )
          .timeout(const Duration(seconds: 12));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> deleteUserProfile(String userId) async {
    try {
      final key = _safeKey(userId);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/user_profiles/$key.json');
      final resp = await http.delete(uri).timeout(const Duration(seconds: 10));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 7. PERMANENT PAYMENT TRANSACTIONS LEDGER (`/payments`)
  // ===========================================================================

  static Future<bool> pushPayment(
    String referenceCode,
    Map<String, dynamic> paymentJson,
  ) async {
    try {
      final key = _safeKey(referenceCode);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/payments/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(paymentJson),
          )
          .timeout(const Duration(seconds: 12));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 8. REAL-TIME SERVICE CATEGORIES SYNC (`/service_categories`)
  // ===========================================================================

  static Future<List<Map<String, dynamic>>?> fetchCustomCategoriesRaw() async {
    try {
      final uri = Uri.parse('$baseUrl/service_categories.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const [];

      final decoded = jsonDecode(resp.body);
      final list = <Map<String, dynamic>>[];
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((_, value) {
          if (value is Map<String, dynamic>) {
            list.add(value);
          }
        });
      }
      return list;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> pushCustomCategory(
    String categoryId,
    Map<String, dynamic> categoryJson,
  ) async {
    try {
      final key = _safeKey(categoryId);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/service_categories/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(categoryJson),
          )
          .timeout(const Duration(seconds: 10));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 9. TECHNICIAN PARTNER APPLICATIONS SYNC (`/technician_applications`)
  // ===========================================================================

  static Future<Map<String, Map<String, dynamic>>?>
      fetchTechnicianApplications() async {
    try {
      final uri = Uri.parse('$baseUrl/technician_applications.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const {};

      final decoded = jsonDecode(resp.body);
      if (decoded is! Map<String, dynamic>) return const {};

      final result = <String, Map<String, dynamic>>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          result[key] = value;
        }
      });
      return result;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> pushTechnicianApplication(
    String appId,
    Map<String, dynamic> appJson,
  ) async {
    try {
      final key = _safeKey(appId);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/technician_applications/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(appJson),
          )
          .timeout(const Duration(seconds: 10));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // 10. APPROVED TECHNICIANS SYNC (`/technicians`)
  // ===========================================================================

  static Future<List<Map<String, dynamic>>?> fetchApprovedTechniciansRaw() async {
    try {
      final uri = Uri.parse('$baseUrl/technicians.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      if (resp.body == 'null' || resp.body.trim().isEmpty) return const [];

      final decoded = jsonDecode(resp.body);
      final list = <Map<String, dynamic>>[];
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((_, value) {
          if (value is Map<String, dynamic>) {
            list.add(value);
          }
        });
      }
      return list;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> pushApprovedTechnician(
    String techId,
    Map<String, dynamic> techJson,
  ) async {
    try {
      final key = _safeKey(techId);
      if (key.isEmpty) return false;
      final uri = Uri.parse('$baseUrl/technicians/$key.json');
      final resp = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(techJson),
          )
          .timeout(const Duration(seconds: 10));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
