import '../core/config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/booking_model.dart';
import 'mock_data.dart';

/// Service managing Customer Bookings, Technician Job Queue, Double-Booking Prevention & Payments
class BookingService {
  final ApiClient _apiClient;
  final List<BookingModel> _mockBookings =
      List<BookingModel>.from(MockData.initialBookings);

  BookingService(this._apiClient);

  /// Keeps the in-memory service cache synced with live Firebase bookings across all devices
  void syncLocalCache(List<BookingModel> syncedBookings) {
    _mockBookings
      ..clear()
      ..addAll(syncedBookings);
  }

  Future<List<BookingModel>> getBookings({
    String? customerId,
    String? technicianId,
  }) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      final results = _mockBookings.where((b) {
        if (customerId != null && customerId.isNotEmpty) {
          return b.customerId == customerId;
        }
        if (technicianId != null && technicianId.isNotEmpty) {
          return b.technicianId == technicianId;
        }
        return true;
      }).toList();

      results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return results;
    }

    final response = await _apiClient.get(
      ApiConfig.bookingsListEndpoint,
      queryParams: {
        'customer_id': ?customerId,
        'technician_id': ?technicianId,
      },
    );

    final list = (response['data'] ?? response['bookings'] ?? []) as List;
    return list
        .whereType<Map<String, dynamic>>()
        .map(BookingModel.fromJson)
        .toList();
  }

  Future<BookingModel> createBooking({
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
    required PaymentMethod paymentMethod,
    List<String> attachmentUrls = const [],
  }) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 350));

      // Prevent duplicate active booking for the same technician, date, and time slot
      final hasConflict = _mockBookings.any((b) =>
          b.technicianId == technicianId &&
          b.scheduledDate.year == scheduledDate.year &&
          b.scheduledDate.month == scheduledDate.month &&
          b.scheduledDate.day == scheduledDate.day &&
          b.scheduledTimeSlot == scheduledTimeSlot &&
          b.status.isActiveJob);

      if (hasConflict) {
        throw const ApiException(
          'ຊ່າງມີຄິວງານໃນວັນທີ ແລະ ຊ່ວງເວລານີ້ແລ້ວ ກະລຸນາເລືອກຊ່ວງເວລາອື່ນ',
        );
      }

      final now = DateTime.now();
      final uniqueSeq =
          (now.millisecondsSinceEpoch % 100000).toString().padLeft(5, '0');
      final newBooking = BookingModel(
        id: 'BK-${now.year}-$uniqueSeq',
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
        status: BookingStatus.pending,
        paymentMethod: paymentMethod,
        paymentStatus: PaymentStatus.unpaid,
        attachmentUrls: attachmentUrls,
        createdAt: DateTime.now(),
      );
      _mockBookings.insert(0, newBooking);
      return newBooking;
    }

    final response = await _apiClient.post(
      ApiConfig.bookingCreateEndpoint,
      body: {
        'customer_id': customerId,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'technician_id': technicianId,
        'technician_name': technicianName,
        'technician_phone': technicianPhone,
        'category_name_lao': categoryNameLao,
        'problem_description': problemDescription,
        'service_address': serviceAddress,
        'scheduled_date': scheduledDate.toIso8601String(),
        'scheduled_time_slot': scheduledTimeSlot,
        'estimated_price_kip': estimatedPriceKip,
        'payment_method': paymentMethod.apiValue,
        'attachment_urls': attachmentUrls,
      },
    );

    final map = (response['data'] ?? response['booking'] ?? response)
        as Map<String, dynamic>;
    return BookingModel.fromJson(map);
  }

  Future<BookingModel> updateBookingStatus({
    required String bookingId,
    required BookingStatus newStatus,
    String? technicianNote,
  }) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      final index = _mockBookings.indexWhere((b) => b.id == bookingId);
      if (index == -1) {
        throw const ApiException('ບໍ່ພົບຂໍ້ມູນການຈອງນີ້');
      }
      final target = _mockBookings[index];

      // Double-booking prevention when technician accepts a job
      if (newStatus == BookingStatus.accepted) {
        final hasScheduleConflict = _mockBookings.any((other) =>
            other.id != target.id &&
            other.technicianId == target.technicianId &&
            other.scheduledDate.year == target.scheduledDate.year &&
            other.scheduledDate.month == target.scheduledDate.month &&
            other.scheduledDate.day == target.scheduledDate.day &&
            other.scheduledTimeSlot == target.scheduledTimeSlot &&
            other.status.isActiveJob);

        if (hasScheduleConflict) {
          throw const ApiException(
            'ບໍ່ສາມາດຮັບງານຊ້ຳຊ້ອນໄດ້: ທ່ານມີຄິວງານອື່ນໃນວັນທີ ແລະ ຊ່ວງເວລານີ້ແລ້ວ',
          );
        }
      }

      final updated = target.copyWith(
        status: newStatus,
        technicianNote: technicianNote ?? target.technicianNote,
      );
      _mockBookings[index] = updated;
      return updated;
    }

    final response = await _apiClient.put(
      ApiConfig.bookingStatusEndpoint,
      body: {
        'booking_id': bookingId,
        'status': newStatus.apiValue,
        'technician_note': ?technicianNote,
      },
    );

    final map = (response['data'] ?? response['booking'] ?? response)
        as Map<String, dynamic>;
    return BookingModel.fromJson(map);
  }

  /// Record or confirm payment for a booking (ຊຳລະຄ່າບໍລິການ)
  Future<BookingModel> recordPayment({
    required String bookingId,
    required PaymentMethod paymentMethod,
    String? paymentReference,
    String? receiptImageUrl,
  }) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      final index = _mockBookings.indexWhere((b) => b.id == bookingId);
      if (index == -1) {
        throw const ApiException('ບໍ່ພົບຂໍ້ມູນການຈອງນີ້');
      }
      final ref = paymentReference ??
          'TXN-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
      final updated = _mockBookings[index].copyWith(
        paymentMethod: paymentMethod,
        paymentStatus: PaymentStatus.paid,
        paidAt: DateTime.now(),
        paymentReference: ref,
        receiptImageUrl: receiptImageUrl,
      );
      _mockBookings[index] = updated;
      return updated;
    }

    final response = await _apiClient.put(
      ApiConfig.bookingPaymentEndpoint,
      body: {
        'booking_id': bookingId,
        'payment_method': paymentMethod.apiValue,
        'payment_status': PaymentStatus.paid.apiValue,
        'payment_reference': ?paymentReference,
        'receipt_image_url': ?receiptImageUrl,
      },
    );

    final map = (response['data'] ?? response['booking'] ?? response)
        as Map<String, dynamic>;
    return BookingModel.fromJson(map);
  }
}
