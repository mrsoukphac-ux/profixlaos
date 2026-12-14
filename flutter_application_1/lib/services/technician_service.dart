import '../core/config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/service_category_model.dart';
import '../models/technician_model.dart';
import 'mock_data.dart';

/// Service for fetching repair & cleaning categories, searching technicians, and managing availability
class TechnicianService {
  final ApiClient _apiClient;
  final List<ServiceCategoryModel> _mockCategories =
      List<ServiceCategoryModel>.from(MockData.categories);
  final List<TechnicianModel> _mockTechnicians =
      List<TechnicianModel>.from(MockData.initialTechnicians);

  TechnicianService(this._apiClient);

  Future<List<ServiceCategoryModel>> getCategories() async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      return List<ServiceCategoryModel>.from(_mockCategories);
    }

    final response = await _apiClient.get(ApiConfig.categoriesEndpoint);
    final list = (response['data'] ?? response['categories'] ?? []) as List;
    return list
        .whereType<Map<String, dynamic>>()
        .map(ServiceCategoryModel.fromJson)
        .toList();
  }

  Future<ServiceCategoryModel> addCategory({
    required String nameLao,
    required String nameEn,
    required String descriptionLao,
    required String iconName,
    required int colorHex,
  }) async {
    final newCat = ServiceCategoryModel(
      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
      nameLao: nameLao,
      nameEn: nameEn,
      descriptionLao: descriptionLao,
      iconName: iconName,
      colorHex: colorHex,
    );
    _mockCategories.add(newCat);
    return newCat;
  }

  Future<List<TechnicianModel>> getTechnicians({
    String? categoryId,
    String? searchQuery,
    String? province,
    bool onlyAvailable = false,
  }) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      return _mockTechnicians.where((tech) {
        if (categoryId != null &&
            categoryId.isNotEmpty &&
            tech.categoryId != categoryId) {
          return false;
        }
        if (province != null &&
            province.isNotEmpty &&
            province != 'ທຸກແຂວງທົ່ວປະເທດ' &&
            tech.province != province) {
          return false;
        }
        if (onlyAvailable && !tech.isAvailable) {
          return false;
        }
        if (searchQuery != null && searchQuery.trim().isNotEmpty) {
          final q = searchQuery.trim().toLowerCase();
          final matchesName = tech.name.toLowerCase().contains(q);
          final matchesCategory =
              tech.categoryNameLao.toLowerCase().contains(q);
          final matchesDistrict = tech.district.toLowerCase().contains(q);
          final matchesProvince = tech.province.toLowerCase().contains(q);
          final matchesSkill =
              tech.skills.any((s) => s.toLowerCase().contains(q));
          return matchesName ||
              matchesCategory ||
              matchesDistrict ||
              matchesProvince ||
              matchesSkill;
        }
        return true;
      }).toList();
    }

    final response = await _apiClient.get(
      ApiConfig.techniciansEndpoint,
      queryParams: {
        if (categoryId != null && categoryId.isNotEmpty)
          'category_id': categoryId,
        if (searchQuery != null && searchQuery.isNotEmpty) 'q': searchQuery,
        if (onlyAvailable) 'available': '1',
      },
    );

    final list = (response['data'] ?? response['technicians'] ?? []) as List;
    return list
        .whereType<Map<String, dynamic>>()
        .map(TechnicianModel.fromJson)
        .toList();
  }

  Future<TechnicianModel> updateAvailability({
    required String technicianId,
    required bool isAvailable,
  }) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      final index =
          _mockTechnicians.indexWhere((t) => t.id == technicianId);
      if (index != -1) {
        final updated =
            _mockTechnicians[index].copyWith(isAvailable: isAvailable);
        _mockTechnicians[index] = updated;
        return updated;
      }
      return _mockTechnicians.first.copyWith(isAvailable: isAvailable);
    }

    final response = await _apiClient.put(
      ApiConfig.technicianAvailabilityEndpoint,
      body: {
        'technician_id': technicianId,
        'is_available': isAvailable ? 1 : 0,
      },
    );

    final map = (response['data'] ?? response['technician'] ?? response)
        as Map<String, dynamic>;
    return TechnicianModel.fromJson(map);
  }

  Future<TechnicianModel> updateTechnicianProfile(
    TechnicianModel updatedTech,
  ) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      final index =
          _mockTechnicians.indexWhere((t) => t.id == updatedTech.id);
      if (index != -1) {
        _mockTechnicians[index] = updatedTech;
      }
      return updatedTech;
    }

    final response = await _apiClient.put(
      ApiConfig.technicianDetailEndpoint,
      body: updatedTech.toJson(),
    );

    final map = (response['data'] ?? response['technician'] ?? response)
        as Map<String, dynamic>;
    return TechnicianModel.fromJson(map);
  }

  Future<TechnicianModel> registerNewTechnician({
    required String name,
    required String phone,
    required String categoryId,
    required String categoryNameLao,
    required List<String> skills,
    required int startingPriceKip,
    required String district,
    required String province,
    required String bioLao,
    required int experienceYears,
  }) async {
    final newTech = TechnicianModel(
      id: 'tech_${_mockTechnicians.length + 1}',
      userId: 'user_tech_${_mockTechnicians.length + 1}',
      name: name,
      phone: phone,
      categoryId: categoryId,
      categoryNameLao: categoryNameLao,
      skills: skills,
      rating: 0.0,
      totalStars: 0,
      reviewCount: 0,
      completedJobs: 0,
      startingPriceKip: startingPriceKip,
      district: district,
      province: province,
      distanceKm: 1.5,
      isAvailable: true,
      isVerified: true,
      bioLao: bioLao,
      experienceYears: experienceYears,
    );
    _mockTechnicians.insert(0, newTech);
    return newTech;
  }
}
