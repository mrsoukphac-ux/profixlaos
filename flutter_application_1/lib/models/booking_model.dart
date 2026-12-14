import 'package:flutter/material.dart';

/// Status of a repair/cleaning booking (ສະຖານະການຈອງຊ່າງ ແລະ ບໍລິການ)
enum BookingStatus {
  pending,
  accepted,
  onTheWay,
  inProgress,
  completed,
  rejected,
  cancelled;

  String get apiValue {
    switch (this) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.accepted:
        return 'accepted';
      case BookingStatus.onTheWay:
        return 'on_the_way';
      case BookingStatus.inProgress:
        return 'in_progress';
      case BookingStatus.completed:
        return 'completed';
      case BookingStatus.rejected:
        return 'rejected';
      case BookingStatus.cancelled:
        return 'cancelled';
    }
  }

  String get laoLabel {
    switch (this) {
      case BookingStatus.pending:
        return 'ລໍຖ້າຕອບຮັບ';
      case BookingStatus.accepted:
        return 'ຮັບງານແລ້ວ';
      case BookingStatus.onTheWay:
        return 'ກຳລັງເດີນທາງ';
      case BookingStatus.inProgress:
        return 'ກຳລັງດຳເນີນການ';
      case BookingStatus.completed:
        return 'ສຳເລັດແລ້ວ';
      case BookingStatus.rejected:
        return 'ປະຕິເສດງານ';
      case BookingStatus.cancelled:
        return 'ຍົກເລີກແລ້ວ';
    }
  }

  Color get badgeColor {
    switch (this) {
      case BookingStatus.pending:
        return const Color(0xFFF57C00); // Orange
      case BookingStatus.accepted:
        return const Color(0xFF1976D2); // Blue
      case BookingStatus.onTheWay:
        return const Color(0xFF00838F); // Cyan/Teal
      case BookingStatus.inProgress:
        return const Color(0xFF7B1FA2); // Purple
      case BookingStatus.completed:
        return const Color(0xFF2E7D32); // Green
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return const Color(0xFFC62828); // Red
    }
  }

  IconData get icon {
    switch (this) {
      case BookingStatus.pending:
        return Icons.hourglass_top_rounded;
      case BookingStatus.accepted:
        return Icons.thumb_up_alt_rounded;
      case BookingStatus.onTheWay:
        return Icons.directions_car_filled_rounded;
      case BookingStatus.inProgress:
        return Icons.build_circle_rounded;
      case BookingStatus.completed:
        return Icons.check_circle_rounded;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }

  bool get isActiveJob =>
      this == BookingStatus.accepted ||
      this == BookingStatus.onTheWay ||
      this == BookingStatus.inProgress;

  static BookingStatus fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'accepted':
      case 'accept':
        return BookingStatus.accepted;
      case 'on_the_way':
      case 'ontheway':
        return BookingStatus.onTheWay;
      case 'in_progress':
      case 'inprogress':
        return BookingStatus.inProgress;
      case 'completed':
      case 'complete':
        return BookingStatus.completed;
      case 'rejected':
      case 'reject':
        return BookingStatus.rejected;
      case 'cancelled':
      case 'cancel':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }
}

/// Supported Payment Methods (ຊ່ອງທາງການຊຳລະເງິນ)
enum PaymentMethod {
  cash,
  bankQr,
  wallet;

  String get apiValue {
    switch (this) {
      case PaymentMethod.cash:
        return 'cash';
      case PaymentMethod.bankQr:
        return 'bank_qr';
      case PaymentMethod.wallet:
        return 'wallet';
    }
  }

  String get laoLabel {
    switch (this) {
      case PaymentMethod.cash:
        return 'ເງິນສົດ (ຈ່າຍໜ້າງານ)';
      case PaymentMethod.bankQr:
        return 'ໂອນຜ່ານທະນາຄານ / LAO QR (BCEL One)';
      case PaymentMethod.wallet:
        return 'ກະເປົາເງິນອີເລັກໂທຣນິກ (E-Wallet)';
    }
  }

  String get shortLaoLabel {
    switch (this) {
      case PaymentMethod.cash:
        return 'ເງິນສົດ';
      case PaymentMethod.bankQr:
        return 'ໂອນທະນາຄານ / QR';
      case PaymentMethod.wallet:
        return 'E-Wallet';
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentMethod.cash:
        return Icons.payments_outlined;
      case PaymentMethod.bankQr:
        return Icons.qr_code_scanner_rounded;
      case PaymentMethod.wallet:
        return Icons.account_balance_wallet_outlined;
    }
  }

  static PaymentMethod fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'bank_qr':
      case 'qr':
      case 'bank':
        return PaymentMethod.bankQr;
      case 'wallet':
      case 'ewallet':
        return PaymentMethod.wallet;
      default:
        return PaymentMethod.cash;
    }
  }
}

/// Payment Status for a Booking (ສະຖານະການຊຳລະເງິນ)
enum PaymentStatus {
  unpaid,
  paid;

  String get apiValue => name;

  String get laoLabel {
    switch (this) {
      case PaymentStatus.unpaid:
        return 'ລໍຖ້າຊຳລະເງິນ';
      case PaymentStatus.paid:
        return 'ຊຳລະເງິນແລ້ວ';
    }
  }

  Color get color {
    switch (this) {
      case PaymentStatus.unpaid:
        return const Color(0xFFF57C00);
      case PaymentStatus.paid:
        return const Color(0xFF2E7D32);
    }
  }

  static PaymentStatus fromString(String? value) {
    if (value?.toLowerCase().trim() == 'paid') {
      return PaymentStatus.paid;
    }
    return PaymentStatus.unpaid;
  }
}

/// Booking model connecting Customer, Technician, Service Progress, and Payment
class BookingModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String technicianId;
  final String technicianName;
  final String technicianPhone;
  final String categoryNameLao;
  final String problemDescription;
  final String serviceAddress;
  final DateTime scheduledDate;
  final String scheduledTimeSlot;
  final int estimatedPriceKip;
  final BookingStatus status;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final DateTime? paidAt;
  final String? paymentReference;
  final String? receiptImageUrl;
  final List<String> attachmentUrls;
  final DateTime createdAt;
  final String? technicianNote;
  final double? customerRating;
  final String? customerReview;
  final DateTime? ratedAt;

  const BookingModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.technicianId,
    required this.technicianName,
    required this.technicianPhone,
    required this.categoryNameLao,
    required this.problemDescription,
    required this.serviceAddress,
    required this.scheduledDate,
    required this.scheduledTimeSlot,
    required this.estimatedPriceKip,
    required this.status,
    this.paymentMethod = PaymentMethod.cash,
    this.paymentStatus = PaymentStatus.unpaid,
    this.paidAt,
    this.paymentReference,
    this.receiptImageUrl,
    this.attachmentUrls = const [],
    required this.createdAt,
    this.technicianNote,
    this.customerRating,
    this.customerReview,
    this.ratedAt,
  });

  /// Whether this completed booking is still waiting for the customer to submit a star rating
  bool get needsCustomerRating =>
      status == BookingStatus.completed && customerRating == null;

  /// Customer can cancel when booking is still pending or accepted (before technician is on the way/working)
  bool get canCustomerCancel =>
      status == BookingStatus.pending || status == BookingStatus.accepted;

  /// Customer can open payment screen when unpaid and not cancelled/rejected.
  /// For cash, payment is collected on-site upon completion, or user can switch method / confirm cash once completed.
  bool get canCustomerPay =>
      paymentStatus == PaymentStatus.unpaid &&
      status != BookingStatus.rejected &&
      status != BookingStatus.cancelled;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: (json['id'] ?? '').toString(),
      customerId: (json['customer_id'] ?? '').toString(),
      customerName: (json['customer_name'] ?? '').toString(),
      customerPhone: (json['customer_phone'] ?? '').toString(),
      technicianId: (json['technician_id'] ?? '').toString(),
      technicianName: (json['technician_name'] ?? '').toString(),
      technicianPhone: (json['technician_phone'] ?? '').toString(),
      categoryNameLao: (json['category_name_lao'] ?? '').toString(),
      problemDescription: (json['problem_description'] ?? '').toString(),
      serviceAddress: (json['service_address'] ?? '').toString(),
      scheduledDate:
          DateTime.tryParse(json['scheduled_date']?.toString() ?? '') ??
              DateTime.now(),
      scheduledTimeSlot:
          (json['scheduled_time_slot'] ?? '09:00 - 11:00').toString(),
      estimatedPriceKip:
          int.tryParse(json['estimated_price_kip']?.toString() ?? '150000') ??
              150000,
      status: BookingStatus.fromString(json['status']?.toString()),
      paymentMethod:
          PaymentMethod.fromString(json['payment_method']?.toString()),
      paymentStatus:
          PaymentStatus.fromString(json['payment_status']?.toString()),
      paidAt: json['paid_at'] != null
          ? DateTime.tryParse(json['paid_at'].toString())
          : null,
      paymentReference: json['payment_reference']?.toString(),
      receiptImageUrl: json['receipt_image_url']?.toString(),
      attachmentUrls: (json['attachment_urls'] is List)
          ? (json['attachment_urls'] as List).map((e) => e.toString()).toList()
          : const [],
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      technicianNote: json['technician_note']?.toString(),
      customerRating: json['customer_rating'] != null
          ? double.tryParse(json['customer_rating'].toString())
          : null,
      customerReview: json['customer_review']?.toString(),
      ratedAt: json['rated_at'] != null
          ? DateTime.tryParse(json['rated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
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
      'status': status.apiValue,
      'payment_method': paymentMethod.apiValue,
      'payment_status': paymentStatus.apiValue,
      'paid_at': paidAt?.toIso8601String(),
      'payment_reference': paymentReference,
      'receipt_image_url': receiptImageUrl,
      'attachment_urls': attachmentUrls,
      'created_at': createdAt.toIso8601String(),
      'technician_note': technicianNote,
      'customer_rating': customerRating,
      'customer_review': customerReview,
      'rated_at': ratedAt?.toIso8601String(),
    };
  }

  BookingModel copyWith({
    BookingStatus? status,
    String? technicianNote,
    int? estimatedPriceKip,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    DateTime? paidAt,
    String? paymentReference,
    String? receiptImageUrl,
    List<String>? attachmentUrls,
    DateTime? scheduledDate,
    String? scheduledTimeSlot,
    double? customerRating,
    String? customerReview,
    DateTime? ratedAt,
  }) {
    return BookingModel(
      id: id,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      technicianId: technicianId,
      technicianName: technicianName,
      technicianPhone: technicianPhone,
      categoryNameLao: categoryNameLao,
      problemDescription: problemDescription,
      serviceAddress: serviceAddress,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTimeSlot: scheduledTimeSlot ?? this.scheduledTimeSlot,
      estimatedPriceKip: estimatedPriceKip ?? this.estimatedPriceKip,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paidAt: paidAt ?? this.paidAt,
      paymentReference: paymentReference ?? this.paymentReference,
      receiptImageUrl: receiptImageUrl ?? this.receiptImageUrl,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      createdAt: createdAt,
      technicianNote: technicianNote ?? this.technicianNote,
      customerRating: customerRating ?? this.customerRating,
      customerReview: customerReview ?? this.customerReview,
      ratedAt: ratedAt ?? this.ratedAt,
    );
  }
}
