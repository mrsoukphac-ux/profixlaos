/// Review item left by a customer for a technician (with detailed customer & job audit info)
class TechnicianReviewModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final String serviceAddress;
  final String bookingId;
  final String serviceTitle;
  final double rating;
  final String comment;
  final String dateText;

  const TechnicianReviewModel({
    required this.id,
    required this.customerName,
    this.customerPhone = '',
    this.serviceAddress = '',
    this.bookingId = '',
    this.serviceTitle = '',
    required this.rating,
    required this.comment,
    required this.dateText,
  });

  factory TechnicianReviewModel.fromJson(Map<String, dynamic> json) {
    return TechnicianReviewModel(
      id: (json['id'] ?? '').toString(),
      customerName: (json['customer_name'] ?? 'ລູກຄ້າ').toString(),
      customerPhone: (json['customer_phone'] ?? '').toString(),
      serviceAddress: (json['service_address'] ?? '').toString(),
      bookingId: (json['booking_id'] ?? '').toString(),
      serviceTitle: (json['service_title'] ?? '').toString(),
      rating: double.tryParse(json['rating']?.toString() ?? '5.0') ?? 5.0,
      comment: (json['comment'] ?? '').toString(),
      dateText: (json['date_text'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'service_address': serviceAddress,
      'booking_id': bookingId,
      'service_title': serviceTitle,
      'rating': rating,
      'comment': comment,
      'date_text': dateText,
    };
  }
}

/// Model representing a Technician / Repair & Cleaning Service Provider (ຊ່າງສ້ອມແປງ & ອະນາໄມ)
class TechnicianModel {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final String categoryId;
  final String categoryNameLao;
  final List<String> skills;
  final double rating;
  final int totalStars;
  final int reviewCount;
  final int completedJobs;
  final int startingPriceKip;
  final String district;
  final String province;
  final double distanceKm;
  final bool isAvailable;
  final bool isVerified;
  final String bioLao;
  final int experienceYears;
  final String? avatarUrl;
  final List<TechnicianReviewModel> reviews;

  const TechnicianModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.categoryId,
    required this.categoryNameLao,
    required this.skills,
    required this.rating,
    this.totalStars = 0,
    required this.reviewCount,
    required this.completedJobs,
    required this.startingPriceKip,
    required this.district,
    required this.province,
    required this.distanceKm,
    required this.isAvailable,
    required this.isVerified,
    required this.bioLao,
    required this.experienceYears,
    this.avatarUrl,
    this.reviews = const [],
  });

  String get fullLocation => '$district, $province';

  factory TechnicianModel.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'];
    List<String> parsedSkills = [];
    if (rawSkills is List) {
      parsedSkills = rawSkills.map((e) => e.toString()).toList();
    } else if (rawSkills is String && rawSkills.isNotEmpty) {
      parsedSkills = rawSkills.split(',').map((e) => e.trim()).toList();
    }

    final rawReviews = json['reviews'];
    List<TechnicianReviewModel> parsedReviews = [];
    if (rawReviews is List) {
      parsedReviews = rawReviews
          .whereType<Map<String, dynamic>>()
          .map(TechnicianReviewModel.fromJson)
          .toList();
    }

    return TechnicianModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      categoryId: (json['category_id'] ?? '').toString(),
      categoryNameLao: (json['category_name_lao'] ?? '').toString(),
      skills: parsedSkills,
      rating: double.tryParse(json['rating']?.toString() ?? '0.0') ?? 0.0,
      totalStars: int.tryParse(json['total_stars']?.toString() ?? '0') ?? 0,
      reviewCount: int.tryParse(json['review_count']?.toString() ?? '0') ?? 0,
      completedJobs:
          int.tryParse(json['completed_jobs']?.toString() ?? '0') ?? 0,
      startingPriceKip:
          int.tryParse(json['starting_price_kip']?.toString() ?? '100000') ??
              100000,
      district: (json['district'] ?? 'ເມືອງໄຊເສດຖາ').toString(),
      province: (json['province'] ?? 'ນະຄອນຫຼວງວຽງຈັນ').toString(),
      distanceKm:
          double.tryParse(json['distance_km']?.toString() ?? '2.5') ?? 2.5,
      isAvailable: json['is_available'] == true ||
          json['is_available'] == 1 ||
          json['is_available'] == '1',
      isVerified: json['is_verified'] == true ||
          json['is_verified'] == 1 ||
          json['is_verified'] == '1',
      bioLao: (json['bio_lao'] ?? '').toString(),
      experienceYears:
          int.tryParse(json['experience_years']?.toString() ?? '3') ?? 3,
      avatarUrl: json['avatar_url']?.toString(),
      reviews: parsedReviews,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'phone': phone,
      'category_id': categoryId,
      'category_name_lao': categoryNameLao,
      'skills': skills,
      'rating': rating,
      'total_stars': totalStars,
      'review_count': reviewCount,
      'completed_jobs': completedJobs,
      'starting_price_kip': startingPriceKip,
      'district': district,
      'province': province,
      'distance_km': distanceKm,
      'is_available': isAvailable,
      'is_verified': isVerified,
      'bio_lao': bioLao,
      'experience_years': experienceYears,
      'avatar_url': avatarUrl,
      'reviews': reviews.map((r) => r.toJson()).toList(),
    };
  }

  TechnicianModel copyWith({
    String? name,
    String? phone,
    String? categoryId,
    String? categoryNameLao,
    List<String>? skills,
    double? rating,
    int? totalStars,
    int? reviewCount,
    int? startingPriceKip,
    String? district,
    String? province,
    bool? isAvailable,
    String? bioLao,
    int? experienceYears,
    int? completedJobs,
    String? avatarUrl,
    List<TechnicianReviewModel>? reviews,
  }) {
    return TechnicianModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      categoryId: categoryId ?? this.categoryId,
      categoryNameLao: categoryNameLao ?? this.categoryNameLao,
      skills: skills ?? this.skills,
      rating: rating ?? this.rating,
      totalStars: totalStars ?? this.totalStars,
      reviewCount: reviewCount ?? this.reviewCount,
      completedJobs: completedJobs ?? this.completedJobs,
      startingPriceKip: startingPriceKip ?? this.startingPriceKip,
      district: district ?? this.district,
      province: province ?? this.province,
      distanceKm: distanceKm,
      isAvailable: isAvailable ?? this.isAvailable,
      isVerified: isVerified,
      bioLao: bioLao ?? this.bioLao,
      experienceYears: experienceYears ?? this.experienceYears,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      reviews: reviews ?? this.reviews,
    );
  }
}
