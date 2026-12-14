import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';
import '../services/firebase_sync_service.dart';

/// Redeemed gift voucher record saved permanently for company office pickup
class RedeemedGiftVoucher {
  final String voucherCode;
  final String customerId;
  final String giftId;
  final String giftTitleLo;
  final String giftTitleTh;
  final String giftTitleEn;
  final int pointsUsed;
  final DateTime redeemedAt;
  final bool isHandedOver;
  final DateTime? handedOverAt;

  const RedeemedGiftVoucher({
    required this.voucherCode,
    required this.customerId,
    required this.giftId,
    required this.giftTitleLo,
    required this.giftTitleTh,
    required this.giftTitleEn,
    required this.pointsUsed,
    required this.redeemedAt,
    this.isHandedOver = false,
    this.handedOverAt,
  });

  RedeemedGiftVoucher copyWith({
    bool? isHandedOver,
    DateTime? handedOverAt,
  }) {
    return RedeemedGiftVoucher(
      voucherCode: voucherCode,
      customerId: customerId,
      giftId: giftId,
      giftTitleLo: giftTitleLo,
      giftTitleTh: giftTitleTh,
      giftTitleEn: giftTitleEn,
      pointsUsed: pointsUsed,
      redeemedAt: redeemedAt,
      isHandedOver: isHandedOver ?? this.isHandedOver,
      handedOverAt: handedOverAt ?? this.handedOverAt,
    );
  }

  factory RedeemedGiftVoucher.fromJson(Map<String, dynamic> json) {
    return RedeemedGiftVoucher(
      voucherCode: (json['voucher_code'] ?? '').toString(),
      customerId: (json['customer_id'] ?? '').toString(),
      giftId: (json['gift_id'] ?? '').toString(),
      giftTitleLo: (json['gift_title_lo'] ?? '').toString(),
      giftTitleTh: (json['gift_title_th'] ?? '').toString(),
      giftTitleEn: (json['gift_title_en'] ?? '').toString(),
      pointsUsed: int.tryParse(json['points_used']?.toString() ?? '10') ?? 10,
      redeemedAt: DateTime.tryParse(json['redeemed_at']?.toString() ?? '') ??
          DateTime.now(),
      isHandedOver: json['is_handed_over'] == true ||
          json['is_handed_over']?.toString() == '1',
      handedOverAt: json['handed_over_at'] != null
          ? DateTime.tryParse(json['handed_over_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'voucher_code': voucherCode,
        'customer_id': customerId,
        'gift_id': giftId,
        'gift_title_lo': giftTitleLo,
        'gift_title_th': giftTitleTh,
        'gift_title_en': giftTitleEn,
        'points_used': pointsUsed,
        'redeemed_at': redeemedAt.toIso8601String(),
        'is_handed_over': isHandedOver,
        'handed_over_at': handedOverAt?.toIso8601String(),
      };
}

/// Permanent system audit log entry saved to Firebase (`/audit_logs`) & SharedPreferences
class SystemAuditLogRecord {
  final String id;
  final String eventType; // booking | status | payment | rating | voucher | snapshot
  final String title;
  final String details;
  final String actorName;
  final String bookingId;
  final int amountKip;
  final DateTime timestamp;

  const SystemAuditLogRecord({
    required this.id,
    required this.eventType,
    required this.title,
    required this.details,
    this.actorName = '',
    this.bookingId = '',
    this.amountKip = 0,
    required this.timestamp,
  });

  factory SystemAuditLogRecord.fromJson(Map<String, dynamic> json) {
    return SystemAuditLogRecord(
      id: (json['id'] ?? '').toString(),
      eventType: (json['event_type'] ?? 'booking').toString(),
      title: (json['title'] ?? '').toString(),
      details: (json['details'] ?? '').toString(),
      actorName: (json['actor_name'] ?? '').toString(),
      bookingId: (json['booking_id'] ?? '').toString(),
      amountKip: int.tryParse(json['amount_kip']?.toString() ?? '0') ?? 0,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'event_type': eventType,
        'title': title,
        'details': details,
        'actor_name': actorName,
        'booking_id': bookingId,
        'amount_kip': amountKip,
        'timestamp': timestamp.toIso8601String(),
      };
}

/// State Management Provider for Customer Bookings, Technician Job Queue, Payments, Loyalty Points & Admin Analytics.
/// Persists booking, payment, rating, loyalty & system audit logs in SharedPreferences & Firebase Realtime Database.
class BookingProvider extends ChangeNotifier {
  static const String _bookingsPrefsKey = 'profix_saved_bookings_v1';
  static const String _vouchersPrefsKey = 'profix_customer_gift_vouchers_v1';
  static const String _loyaltyPrefsKey = 'profix_customer_loyalty_ledger_v1';
  static const String _auditLogsPrefsKey = 'profix_system_audit_logs_v1';

  final BookingService _bookingService;

  List<BookingModel> _bookings = [];
  List<RedeemedGiftVoucher> _redeemedVouchers = [];
  List<SystemAuditLogRecord> _auditLogs = [];
  Map<String, Map<String, dynamic>> _savedCustomerLoyalty = {};
  final Set<String> _autoPromptedRatingIds = {};
  Timer? _firebaseSyncTimer;
  bool _isSyncingFirebase = false;
  bool _isLoading = false;
  String? _errorMessage;

  BookingProvider(this._bookingService) {
    loadBookings();
    _startRealtimeSync();
  }

  void _startRealtimeSync() {
    _firebaseSyncTimer?.cancel();
    _firebaseSyncTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => syncFromFirebase(),
    );
  }

  @override
  void dispose() {
    _firebaseSyncTimer?.cancel();
    super.dispose();
  }

  /// Pulls latest bookings, notifications & gift vouchers from Firebase Realtime Database
  Future<void> syncFromFirebase({bool seedIfEmpty = false}) async {
    if (_isSyncingFirebase) return;
    _isSyncingFirebase = true;
    try {
      final remoteBookings = await FirebaseSyncService.fetchBookings();
      bool changed = false;

      if (remoteBookings != null) {
        if (remoteBookings.isEmpty && seedIfEmpty && _bookings.isNotEmpty) {
          await FirebaseSyncService.seedBookings(_bookings);
        } else if (remoteBookings.isNotEmpty) {
          final oldSig = jsonEncode(_bookings.map((b) => b.toJson()).toList());
          final newSig =
              jsonEncode(remoteBookings.map((b) => b.toJson()).toList());
          if (oldSig != newSig) {
            _bookings = remoteBookings;
            _bookingService.syncLocalCache(_bookings);
            await _saveBookingsToPrefs();
            changed = true;
          }
        }
      }

      final remoteVouchersRaw = await FirebaseSyncService.fetchVouchersRaw();
      if (remoteVouchersRaw != null && remoteVouchersRaw.isNotEmpty) {
        final remoteVouchers =
            remoteVouchersRaw.map(RedeemedGiftVoucher.fromJson).toList()
              ..sort((a, b) => b.redeemedAt.compareTo(a.redeemedAt));
        final oldVSig =
            jsonEncode(_redeemedVouchers.map((v) => v.toJson()).toList());
        final newVSig =
            jsonEncode(remoteVouchers.map((v) => v.toJson()).toList());
        if (oldVSig != newVSig) {
          _redeemedVouchers = remoteVouchers;
          await _saveVouchersToPrefs();
          changed = true;
        }
      }

      // Also sync permanent customer loyalty ledger from Firebase (`/customer_loyalty`)
      final remoteLoyalty = await FirebaseSyncService.fetchAllCustomerLoyalty();
      if (remoteLoyalty != null && remoteLoyalty.isNotEmpty) {
        final oldLSig = jsonEncode(_savedCustomerLoyalty);
        final merged =
            Map<String, Map<String, dynamic>>.from(_savedCustomerLoyalty)
              ..addAll(remoteLoyalty);
        final newLSig = jsonEncode(merged);
        if (oldLSig != newLSig) {
          _savedCustomerLoyalty = merged;
          await _saveLoyaltyToPrefs();
          changed = true;
        }
      }

      // Also sync permanent system audit logs from Firebase (`/audit_logs`)
      final remoteAuditRaw = await FirebaseSyncService.fetchAuditLogsRaw();
      if (remoteAuditRaw != null && remoteAuditRaw.isNotEmpty) {
        final remoteLogs =
            remoteAuditRaw.map(SystemAuditLogRecord.fromJson).toList()
              ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        final oldASig =
            jsonEncode(_auditLogs.map((l) => l.toJson()).toList());
        final newASig =
            jsonEncode(remoteLogs.map((l) => l.toJson()).toList());
        if (oldASig != newASig) {
          _auditLogs = remoteLogs;
          await _saveAuditLogsToPrefs();
          changed = true;
        }
      }

      if (changed) {
        notifyListeners();
      }
    } catch (_) {
      // Offline-safe: keep local SharedPreferences data untouched
    } finally {
      _isSyncingFirebase = false;
    }
  }

  List<BookingModel> get bookings => _bookings;
  List<RedeemedGiftVoucher> get allRedeemedVouchers =>
      List.unmodifiable(_redeemedVouchers);
  List<SystemAuditLogRecord> get auditLogs => List.unmodifiable(_auditLogs);
  int get pendingPickupVouchersCount =>
      _redeemedVouchers.where((v) => !v.isHandedOver).length;
  int get totalCompletedBookingsCount =>
      _bookings.where((b) => b.status == BookingStatus.completed).length;
  int get totalBookingsWithPhotosCount =>
      _bookings.where((b) => b.attachmentUrls.isNotEmpty).length;
  int get totalRatedBookingsCount =>
      _bookings.where((b) => b.customerRating != null).length;

  /// Live real-time check: returns true if this technician currently has an accepted or in-progress job
  bool isTechnicianWorkingNow(String technicianId) {
    return _bookings.any(
      (b) =>
          b.technicianId == technicianId &&
          (b.status == BookingStatus.accepted ||
              b.status == BookingStatus.inProgress),
    );
  }

  /// Number of active jobs (`accepted` or `inProgress`) currently assigned to this technician
  int activeJobsCountForTechnician(String technicianId) {
    return _bookings
        .where(
          (b) =>
              b.technicianId == technicianId &&
              (b.status == BookingStatus.accepted ||
                  b.status == BookingStatus.inProgress),
        )
        .length;
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _saveBookingsToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_bookings.map((b) => b.toJson()).toList());
      await prefs.setString(_bookingsPrefsKey, encoded);
    } catch (_) {}
  }

  Future<void> _saveVouchersToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded =
          jsonEncode(_redeemedVouchers.map((v) => v.toJson()).toList());
      await prefs.setString(_vouchersPrefsKey, encoded);
    } catch (_) {}
  }

  Future<void> _saveLoyaltyToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _loyaltyPrefsKey,
        jsonEncode(_savedCustomerLoyalty),
      );
    } catch (_) {}
  }

  Future<void> _saveAuditLogsToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _auditLogsPrefsKey,
        jsonEncode(_auditLogs.map((l) => l.toJson()).toList()),
      );
    } catch (_) {}
  }

  /// Records a permanent timestamped system audit log entry in local storage + Firebase `/audit_logs`
  Future<void> recordAuditEvent({
    required String eventType,
    required String title,
    required String details,
    String actorName = '',
    String bookingId = '',
    int amountKip = 0,
  }) async {
    final now = DateTime.now();
    final id = 'LOG-${now.millisecondsSinceEpoch}';
    final entry = SystemAuditLogRecord(
      id: id,
      eventType: eventType,
      title: title,
      details: details,
      actorName: actorName,
      bookingId: bookingId,
      amountKip: amountKip,
      timestamp: now,
    );
    _auditLogs.insert(0, entry);
    await _saveAuditLogsToPrefs();
    unawaited(FirebaseSyncService.pushAuditLog(id, entry.toJson()));
  }

  /// Persists customer's permanent loyalty & stars-given summary to both SharedPreferences and Firebase
  Future<void> _persistCustomerLoyaltyToCloud(
    String customerId, {
    String? customerName,
    String? customerPhone,
  }) async {
    final custBookings =
        _bookings.where((b) => b.customerId == customerId).toList();
    final completedUses = totalCompletedUsesForCustomer(customerId);
    final redeemedPts = redeemedPointsForCustomer(customerId);
    final availablePts = availableLoyaltyPointsForCustomer(customerId);
    final ratedBookings =
        custBookings.where((b) => b.customerRating != null).toList();
    final totalStarsGiven = ratedBookings.fold<int>(
      0,
      (sum, b) => sum + (b.customerRating?.round() ?? 0),
    );
    final fallbackName = custBookings.isNotEmpty
        ? custBookings.first.customerName
        : (_savedCustomerLoyalty[customerId]?['customer_name']?.toString() ??
            'ລູກຄ້າ ProfixLaos');
    final fallbackPhone = custBookings.isNotEmpty
        ? custBookings.first.customerPhone
        : (_savedCustomerLoyalty[customerId]?['customer_phone']?.toString() ??
            '');

    final payload = <String, dynamic>{
      'customer_id': customerId,
      'customer_name': (customerName != null && customerName.isNotEmpty)
          ? customerName
          : fallbackName,
      'customer_phone': (customerPhone != null && customerPhone.isNotEmpty)
          ? customerPhone
          : fallbackPhone,
      'total_bookings': custBookings.length,
      'completed_uses': completedUses,
      'redeemed_points': redeemedPts,
      'available_points': availablePts,
      'total_stars_given': totalStarsGiven,
      'ratings_count': ratedBookings.length,
      'updated_at': DateTime.now().toIso8601String(),
    };

    _savedCustomerLoyalty[customerId] = payload;
    await _saveLoyaltyToPrefs();
    unawaited(FirebaseSyncService.pushCustomerLoyalty(customerId, payload));
  }

  /// Total completed service uses for a customer (+1 automatically whenever technician completes a job,
  /// permanently preserved in Firebase so it never resets!)
  int totalCompletedUsesForCustomer(String customerId) {
    final fromBookings = _bookings
        .where((b) =>
            b.customerId == customerId && b.status == BookingStatus.completed)
        .length;
    final persisted = int.tryParse(
          _savedCustomerLoyalty[customerId]?['completed_uses']?.toString() ??
              '0',
        ) ??
        0;
    return fromBookings > persisted ? fromBookings : persisted;
  }

  /// Redeemed gift vouchers belonging to a customer
  List<RedeemedGiftVoucher> vouchersForCustomer(String customerId) {
    return _redeemedVouchers
        .where((v) => v.customerId == customerId)
        .toList();
  }

  /// Total loyalty points already redeemed for company gifts
  int redeemedPointsForCustomer(String customerId) {
    return vouchersForCustomer(customerId)
        .fold(0, (sum, v) => sum + v.pointsUsed);
  }

  /// Available loyalty points ready to redeem at ProfixLaos Company
  int availableLoyaltyPointsForCustomer(String customerId) {
    final diff = totalCompletedUsesForCustomer(customerId) -
        redeemedPointsForCustomer(customerId);
    return diff < 0 ? 0 : diff;
  }

  /// Redeem a loyalty gift voucher for pickup at ProfixLaos Company Office (1 redemption per tier)
  Future<RedeemedGiftVoucher?> redeemCompanyGift({
    required String customerId,
    required String giftId,
    required String giftTitleLo,
    required String giftTitleTh,
    required String giftTitleEn,
    required int requiredPoints,
  }) async {
    final alreadyRedeemed = _redeemedVouchers.any(
      (v) => v.customerId == customerId && v.giftId == giftId,
    );
    if (alreadyRedeemed ||
        availableLoyaltyPointsForCustomer(customerId) < requiredPoints) {
      return null;
    }
    final now = DateTime.now();
    final shortCode =
        now.millisecondsSinceEpoch.toString().substring(7);
    final voucher = RedeemedGiftVoucher(
      voucherCode: 'GIFT-PFL-$shortCode',
      customerId: customerId,
      giftId: giftId,
      giftTitleLo: giftTitleLo,
      giftTitleTh: giftTitleTh,
      giftTitleEn: giftTitleEn,
      pointsUsed: requiredPoints,
      redeemedAt: now,
    );
    _redeemedVouchers.insert(0, voucher);
    await _saveVouchersToPrefs();
    unawaited(FirebaseSyncService.pushVoucher(
      voucher.voucherCode,
      voucher.toJson(),
    ));
    unawaited(_persistCustomerLoyaltyToCloud(customerId));
    unawaited(recordAuditEvent(
      eventType: 'voucher',
      title: 'ແລກຂອງລາງວັນ: ${voucher.giftTitleLo}',
      details:
          'ລະຫັດບັດ ${voucher.voucherCode} • ໃຊ້ ${voucher.pointsUsed} ຄະແນນ (ລໍຖ້າມາຮັບທີ່ບໍລິສັດ)',
      actorName: customerId,
    ));
    notifyListeners();
    return voucher;
  }

  /// Admin confirms (or toggles) that a customer has picked up their redeemed gift at ProfixLaos Office
  Future<void> toggleVoucherHandedOver(String voucherCode) async {
    final idx =
        _redeemedVouchers.indexWhere((v) => v.voucherCode == voucherCode);
    if (idx == -1) return;
    final current = _redeemedVouchers[idx];
    final nextVal = !current.isHandedOver;
    final updatedVoucher = current.copyWith(
      isHandedOver: nextVal,
      handedOverAt: nextVal ? DateTime.now() : null,
    );
    _redeemedVouchers[idx] = updatedVoucher;
    await _saveVouchersToPrefs();
    unawaited(FirebaseSyncService.pushVoucher(
      updatedVoucher.voucherCode,
      updatedVoucher.toJson(),
    ));
    unawaited(recordAuditEvent(
      eventType: 'voucher',
      title: nextVal
          ? 'Admin ຢືນຢັນມອບຂອງລາງວັນ: ${updatedVoucher.giftTitleLo}'
          : 'Admin ປ່ຽນສະຖານະບັດເປັນລໍຖ້າມາຮັບ: ${updatedVoucher.giftTitleLo}',
      details:
          'ລະຫັດບັດ ${updatedVoucher.voucherCode} • ລູກຄ້າ ${updatedVoucher.customerId}',
      actorName: 'Admin',
    ));
    notifyListeners();
  }

  /// Filter bookings for a specific customer
  List<BookingModel> bookingsForCustomer(String customerId) {
    return _bookings.where((b) => b.customerId == customerId).toList();
  }

  /// Filter paid bookings for a specific customer (ປະຫວັດການຊຳລະເງິນ)
  List<BookingModel> paidBookingsForCustomer(String customerId) {
    return _bookings
        .where((b) =>
            b.customerId == customerId &&
            b.paymentStatus == PaymentStatus.paid)
        .toList();
  }

  /// Completed bookings for a customer that have NOT been rated yet (ແຈ້ງເຕືອນໃຫ້ດາວຊ່າງ)
  List<BookingModel> unratedCompletedBookingsForCustomer(String customerId) {
    return _bookings
        .where((b) => b.customerId == customerId && b.needsCustomerRating)
        .toList();
  }

  /// Returns the newest completed booking that has not auto-popped up a rating dialog yet
  BookingModel? nextUnpromptedRatingBooking(String customerId) {
    for (final b in _bookings) {
      if (b.customerId == customerId &&
          b.needsCustomerRating &&
          !_autoPromptedRatingIds.contains(b.id)) {
        return b;
      }
    }
    return null;
  }

  /// Mark that the auto rating popup has already been presented for this booking in this session
  void markRatingPromptShown(String bookingId) {
    _autoPromptedRatingIds.add(bookingId);
  }

  /// Filter incoming pending job requests for a technician
  List<BookingModel> incomingRequestsForTechnician(String technicianId) {
    return _bookings
        .where((b) =>
            b.technicianId == technicianId &&
            b.status == BookingStatus.pending)
        .toList();
  }

  /// Filter active & past jobs for a technician
  List<BookingModel> activeAndHistoryJobsForTechnician(String technicianId) {
    return _bookings
        .where((b) =>
            b.technicianId == technicianId &&
            b.status != BookingStatus.pending)
        .toList();
  }

  /// Calculate total completed earnings for a technician (ສະຫຼຸບລາຍຮັບຊ່າງ)
  int totalEarningsForTechnician(String technicianId) {
    return _bookings
        .where((b) =>
            b.technicianId == technicianId &&
            (b.status == BookingStatus.completed ||
                b.paymentStatus == PaymentStatus.paid))
        .fold(0, (sum, item) => sum + item.estimatedPriceKip);
  }

  /// Calculate total paid earnings for a technician
  int paidEarningsForTechnician(String technicianId) {
    return _bookings
        .where((b) =>
            b.technicianId == technicianId &&
            b.paymentStatus == PaymentStatus.paid)
        .fold(0, (sum, item) => sum + item.estimatedPriceKip);
  }

  /// Calculate total platform revenue across all paid bookings (for Admin Dashboard)
  int get totalPaidRevenueKip {
    return _bookings
        .where((b) => b.paymentStatus == PaymentStatus.paid)
        .fold(0, (sum, item) => sum + item.estimatedPriceKip);
  }

  /// Calculate total pending payment amount across active/completed bookings
  int get totalPendingPaymentKip {
    return _bookings
        .where((b) =>
            b.paymentStatus == PaymentStatus.unpaid &&
            b.status != BookingStatus.rejected &&
            b.status != BookingStatus.cancelled)
        .fold(0, (sum, item) => sum + item.estimatedPriceKip);
  }

  BookingModel? getBookingById(String bookingId) {
    try {
      return _bookings.firstWhere((b) => b.id == bookingId);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadBookings({
    String? customerId,
    String? technicianId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedVouchersJson = prefs.getString(_vouchersPrefsKey);
      if (savedVouchersJson != null && savedVouchersJson.isNotEmpty) {
        final decodedVouchers = jsonDecode(savedVouchersJson) as List;
        _redeemedVouchers = decodedVouchers
            .whereType<Map<String, dynamic>>()
            .map(RedeemedGiftVoucher.fromJson)
            .toList();
      }

      final savedLoyaltyJson = prefs.getString(_loyaltyPrefsKey);
      if (savedLoyaltyJson != null && savedLoyaltyJson.isNotEmpty) {
        final decodedLoyalty =
            jsonDecode(savedLoyaltyJson) as Map<String, dynamic>;
        _savedCustomerLoyalty = decodedLoyalty.map(
          (k, v) => MapEntry(
            k,
            (v is Map<String, dynamic>) ? v : <String, dynamic>{},
          ),
        );
      }

      final savedAuditJson = prefs.getString(_auditLogsPrefsKey);
      if (savedAuditJson != null && savedAuditJson.isNotEmpty) {
        final decodedAudit = jsonDecode(savedAuditJson) as List;
        _auditLogs = decodedAudit
            .whereType<Map<String, dynamic>>()
            .map(SystemAuditLogRecord.fromJson)
            .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      }

      final savedJson = prefs.getString(_bookingsPrefsKey);
      if (savedJson != null && savedJson.isNotEmpty) {
        final decoded = jsonDecode(savedJson) as List;
        _bookings = decoded
            .whereType<Map<String, dynamic>>()
            .map(BookingModel.fromJson)
            .toList();
      } else {
        _bookings = await _bookingService.getBookings(
          customerId: customerId,
          technicianId: technicianId,
        );
        await _saveBookingsToPrefs();
      }
      _bookingService.syncLocalCache(_bookings);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    // Pull live cross-device bookings & notifications from Firebase (and seed if first launch)
    await syncFromFirebase(seedIfEmpty: true);
  }

  Future<BookingModel?> createBooking({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String technicianId,
    required String technicianName,
    required String technicianPhone,
    required String categoryNameLao,
    required String problemDescription,
    required String serviceAddress,
    required DateTime scheduledDate,
    required String scheduledTimeSlot,
    required int estimatedPriceKip,
    PaymentMethod paymentMethod = PaymentMethod.cash,
    List<String> attachmentUrls = const [],
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookingService.syncLocalCache(_bookings);
      final created = await _bookingService.createBooking(
        customerId: customerId,
        customerName: customerName,
        customerPhone: customerPhone,
        technicianId: technicianId,
        technicianName: technicianName,
        technicianPhone: technicianPhone,
        categoryNameLao: categoryNameLao,
        problemDescription: problemDescription,
        serviceAddress: serviceAddress,
        scheduledDate: scheduledDate,
        scheduledTimeSlot: scheduledTimeSlot,
        estimatedPriceKip: estimatedPriceKip,
        paymentMethod: paymentMethod,
        attachmentUrls: attachmentUrls,
      );
      _bookings.insert(0, created);
      await _saveBookingsToPrefs();
      unawaited(FirebaseSyncService.pushBooking(created));
      unawaited(_persistCustomerLoyaltyToCloud(
        created.customerId,
        customerName: created.customerName,
        customerPhone: created.customerPhone,
      ));
      unawaited(recordAuditEvent(
        eventType: 'booking',
        title: 'ຈອງຊ່າງໃໝ່: ${created.customerName} ➔ ${created.technicianName}',
        details:
            '#${created.id} • ${created.categoryNameLao} • ${created.problemDescription} • ${created.serviceAddress}',
        actorName: created.customerName,
        bookingId: created.id,
        amountKip: created.estimatedPriceKip,
      ));
      _isLoading = false;
      notifyListeners();
      return created;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateStatus({
    required String bookingId,
    required BookingStatus newStatus,
    String? technicianNote,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookingService.syncLocalCache(_bookings);
      final updated = await _bookingService.updateBookingStatus(
        bookingId: bookingId,
        newStatus: newStatus,
        technicianNote: technicianNote,
      );
      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx != -1) {
        _bookings[idx] = _bookings[idx].copyWith(
          status: updated.status,
          technicianNote: updated.technicianNote,
        );
        // When a technician marks a job completed, ensure the customer gets the auto rating popup!
        if (newStatus == BookingStatus.completed) {
          _autoPromptedRatingIds.remove(bookingId);
        }
      }
      await _saveBookingsToPrefs();
      if (idx != -1) {
        unawaited(FirebaseSyncService.pushBooking(_bookings[idx]));
        unawaited(_persistCustomerLoyaltyToCloud(
          _bookings[idx].customerId,
          customerName: _bookings[idx].customerName,
          customerPhone: _bookings[idx].customerPhone,
        ));
        final b = _bookings[idx];
        unawaited(recordAuditEvent(
          eventType: 'status',
          title: 'ອັບເດດສະຖານະ #${b.id}: ${b.status.laoLabel}',
          details:
              'ຊ່າງ: ${b.technicianName} • ລູກຄ້າ: ${b.customerName} • ${b.categoryNameLao}${newStatus == BookingStatus.completed ? " (+1 ຄະແນນສະສົມລູກຄ້າ)" : ""}',
          actorName: b.technicianName,
          bookingId: b.id,
          amountKip: b.estimatedPriceKip,
        ));
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> payForBooking({
    required String bookingId,
    required PaymentMethod paymentMethod,
    String? paymentReference,
    String? receiptImageUrl,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookingService.syncLocalCache(_bookings);
      final updated = await _bookingService.recordPayment(
        bookingId: bookingId,
        paymentMethod: paymentMethod,
        paymentReference: paymentReference,
        receiptImageUrl: receiptImageUrl,
      );
      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx != -1) {
        _bookings[idx] = _bookings[idx].copyWith(
          paymentMethod: updated.paymentMethod,
          paymentStatus: PaymentStatus.paid,
          paidAt: updated.paidAt ?? DateTime.now(),
          paymentReference: updated.paymentReference,
          receiptImageUrl: updated.receiptImageUrl,
        );
      }
      await _saveBookingsToPrefs();
      if (idx != -1) {
        final b = _bookings[idx];
        final refKey = (b.paymentReference ?? 'PAY-${b.id}').trim();
        // Await real Firebase Cloud sync immediately so Customer <-> Technician <-> Admin update live!
        await Future.wait([
          FirebaseSyncService.pushBooking(b),
          FirebaseSyncService.pushPayment(refKey, {
            'reference_code': refKey,
            'booking_id': b.id,
            'customer_id': b.customerId,
            'customer_name': b.customerName,
            'customer_phone': b.customerPhone,
            'technician_id': b.technicianId,
            'technician_name': b.technicianName,
            'category_name': b.categoryNameLao,
            'amount_kip': b.estimatedPriceKip,
            'payment_method': b.paymentMethod.apiValue,
            'payment_status': 'paid',
            'paid_at': (b.paidAt ?? DateTime.now()).toIso8601String(),
            'receipt_image_url': b.receiptImageUrl ?? '',
          }),
        ]);
        unawaited(_persistCustomerLoyaltyToCloud(
          b.customerId,
          customerName: b.customerName,
          customerPhone: b.customerPhone,
        ));
        unawaited(recordAuditEvent(
          eventType: 'payment',
          title: 'ຊຳລະເງິນແລ້ວ #${b.id} (${b.paymentMethod.shortLaoLabel})',
          details:
              'ລູກຄ້າ: ${b.customerName} ➔ ຊ່າງ: ${b.technicianName} • ລະຫັດອ້າງອີງ: $refKey',
          actorName: b.customerName,
          bookingId: b.id,
          amountKip: b.estimatedPriceKip,
        ));
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Allow customer or technician to reschedule date & time slot anytime
  void rescheduleBooking({
    required String bookingId,
    required DateTime newDate,
    required String newTimeSlot,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      _bookings[idx] = _bookings[idx].copyWith(
        scheduledDate: newDate,
        scheduledTimeSlot: newTimeSlot,
      );
      _saveBookingsToPrefs();
      unawaited(FirebaseSyncService.pushBooking(_bookings[idx]));
      notifyListeners();
    }
  }

  /// Submit a customer's star rating (1–5 stars) and review comment for a completed booking
  Future<bool> submitRating({
    required String bookingId,
    required double rating,
    required String comment,
  }) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return false;

    _bookings[idx] = _bookings[idx].copyWith(
      customerRating: rating,
      customerReview: comment.trim(),
      ratedAt: DateTime.now(),
    );
    _autoPromptedRatingIds.add(bookingId);
    await _saveBookingsToPrefs();
    unawaited(FirebaseSyncService.pushBooking(_bookings[idx]));
    unawaited(_persistCustomerLoyaltyToCloud(
      _bookings[idx].customerId,
      customerName: _bookings[idx].customerName,
      customerPhone: _bookings[idx].customerPhone,
    ));
    final b = _bookings[idx];
    unawaited(recordAuditEvent(
      eventType: 'rating',
      title: 'ໃຫ້ຄະແນນ ${rating.round()}/5 ດາວ ➔ ${b.technicianName}',
      details:
          '#${b.id} • ລູກຄ້າ: ${b.customerName}${comment.trim().isNotEmpty ? " • “${comment.trim()}”" : ""}',
      actorName: b.customerName,
      bookingId: b.id,
    ));
    notifyListeners();
    return true;
  }
}
