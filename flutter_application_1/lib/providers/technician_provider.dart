import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/service_category_model.dart';
import '../models/technician_model.dart';
import '../services/firebase_sync_service.dart';
import '../services/technician_service.dart';

/// State Management Provider for Categories, Technician Search/Filtering,
/// Persistent Technician Avatars & Profile Edits (survives category filter, refresh, and app restart),
/// and Admin Category Management.
class TechnicianProvider extends ChangeNotifier {
  static const String _techAvatarsPrefsKey = 'profix_saved_tech_avatars';
  static const String _techEditsPrefsKey = 'profix_saved_tech_edits';
  static const String _techStarsPrefsKey = 'profix_permanent_tech_stars_v1';
  static const String _customCategoriesPrefsKey =
      'profix_custom_service_categories_v1';

  final TechnicianService _technicianService;

  List<ServiceCategoryModel> _categories = [];
  List<ServiceCategoryModel> _customCategories = [];
  List<TechnicianModel> _technicians = [];
  Map<String, String> _savedTechAvatars = {};
  Map<String, Map<String, dynamic>> _savedTechEdits = {};
  Map<String, Map<String, dynamic>> _savedTechStars = {};
  String? _selectedCategoryId;
  String _selectedProvince = 'ທຸກແຂວງທົ່ວປະເທດ';
  String _searchQuery = '';
  bool _onlyAvailable = false;
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _starsSyncTimer;
  bool _isSyncingStars = false;

  TechnicianProvider(this._technicianService) {
    loadInitialData();
    _starsSyncTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) {
        syncStarsFromFirebase();
        syncCategoriesFromFirebase();
        syncTechniciansFromFirebase();
      },
    );
  }

  @override
  void dispose() {
    _starsSyncTimer?.cancel();
    super.dispose();
  }

  /// Syncs permanent cumulative technician stars & reviews from Firebase across all devices
  Future<void> syncStarsFromFirebase() async {
    if (_isSyncingStars || _technicians.isEmpty) return;
    _isSyncingStars = true;
    try {
      final remoteStars = await FirebaseSyncService.fetchAllTechStars();
      if (remoteStars != null && remoteStars.isNotEmpty) {
        final oldSig = jsonEncode(_savedTechStars);
        final merged = Map<String, Map<String, dynamic>>.from(_savedTechStars)
          ..addAll(remoteStars);
        final newSig = jsonEncode(merged);
        if (oldSig != newSig) {
          _savedTechStars = merged;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_techStarsPrefsKey, newSig);
          _technicians = _applyPersistedAvatars(_technicians);
          notifyListeners();
        }
      }
    } catch (_) {
    } finally {
      _isSyncingStars = false;
    }
  }

  List<ServiceCategoryModel> get categories => _categories;
  List<TechnicianModel> get technicians => _technicians;
  String? get selectedCategoryId => _selectedCategoryId;
  String get selectedProvince => _selectedProvince;
  String get searchQuery => _searchQuery;
  bool get onlyAvailable => _onlyAvailable;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _loadSavedTechAvatars() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_techAvatarsPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _savedTechAvatars = decoded.map(
          (key, value) => MapEntry(key, value?.toString() ?? ''),
        );
      }

      final rawEdits = prefs.getString(_techEditsPrefsKey);
      if (rawEdits != null && rawEdits.isNotEmpty) {
        final decodedEdits = jsonDecode(rawEdits) as Map<String, dynamic>;
        _savedTechEdits = decodedEdits.map(
          (key, value) => MapEntry(
            key,
            (value is Map<String, dynamic>) ? value : <String, dynamic>{},
          ),
        );
      }

      // Load permanent cumulative technician stars & reviews (survives logout/login/refresh)
      final rawStars = prefs.getString(_techStarsPrefsKey);
      if (rawStars != null && rawStars.isNotEmpty) {
        final decodedStars = jsonDecode(rawStars) as Map<String, dynamic>;
        _savedTechStars = decodedStars.map(
          (key, value) => MapEntry(
            key,
            (value is Map<String, dynamic>) ? value : <String, dynamic>{},
          ),
        );
      }

      // Load persisted custom service categories added by Technicians or Admin
      final rawCats = prefs.getString(_customCategoriesPrefsKey);
      if (rawCats != null && rawCats.isNotEmpty) {
        final decodedCats = jsonDecode(rawCats) as List<dynamic>;
        _customCategories = decodedCats
            .whereType<Map<String, dynamic>>()
            .map(ServiceCategoryModel.fromJson)
            .toList();
      }
    } catch (_) {}
  }

  void _mergeCustomCategoriesIntoList() {
    final existingIds = _categories.map((c) => c.id).toSet();
    bool addedAny = false;
    for (final custom in _customCategories) {
      if (!existingIds.contains(custom.id)) {
        _categories = [..._categories, custom];
        existingIds.add(custom.id);
        addedAny = true;
      }
    }
    if (addedAny) {
      notifyListeners();
    }
  }

  Future<void> _saveCustomCategoriesToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _customCategoriesPrefsKey,
        jsonEncode(_customCategories.map((c) => c.toJson()).toList()),
      );
    } catch (_) {}
  }

  /// Auto-sync custom service categories from Firebase (`/service_categories`) across all devices
  Future<void> syncCategoriesFromFirebase() async {
    try {
      final remote = await FirebaseSyncService.fetchCustomCategoriesRaw();
      if (remote == null || remote.isEmpty) return;

      final parsed = remote.map(ServiceCategoryModel.fromJson).toList();
      final oldSig =
          jsonEncode(_customCategories.map((c) => c.toJson()).toList());
      final byId = <String, ServiceCategoryModel>{
        for (final c in _customCategories) c.id: c,
        for (final c in parsed) c.id: c,
      };
      final merged = byId.values.toList();
      final newSig = jsonEncode(merged.map((c) => c.toJson()).toList());
      if (oldSig != newSig) {
        _customCategories = merged;
        await _saveCustomCategoriesToPrefs();
        _mergeCustomCategoriesIntoList();
      }
    } catch (_) {}
  }

  Future<void> _persistTechStars(
    String technicianId, {
    required int totalStars,
    required int reviewCount,
    required double rating,
    required List<TechnicianReviewModel> reviews,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'total_stars': totalStars,
        'review_count': reviewCount,
        'rating': rating,
        'reviews': reviews.map((r) => r.toJson()).toList(),
      };
      _savedTechStars[technicianId] = payload;
      await prefs.setString(_techStarsPrefsKey, jsonEncode(_savedTechStars));
      unawaited(FirebaseSyncService.pushTechStars(technicianId, payload));
    } catch (_) {}
  }

  Future<void> _persistTechEdit(TechnicianModel tech) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _savedTechEdits[tech.id] = tech.toJson();
      await prefs.setString(_techEditsPrefsKey, jsonEncode(_savedTechEdits));
    } catch (_) {}
  }

  Future<void> _persistTechAvatar(String technicianId, String? avatarUrl) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final clean = (avatarUrl ?? '').trim();
      if (clean.isEmpty) {
        _savedTechAvatars.remove(technicianId);
      } else {
        _savedTechAvatars[technicianId] = clean;
      }
      await prefs.setString(
        _techAvatarsPrefsKey,
        jsonEncode(_savedTechAvatars),
      );
    } catch (_) {}
  }

  List<TechnicianModel> _applyPersistedAvatars(List<TechnicianModel> list) {
    return list.map((tech) {
      // Every technician starts at 0 stars & 0 reviews until customers rate them;
      // once rated, stars accumulate permanently in _savedTechStars!
      TechnicianModel result = tech.copyWith(
        totalStars: 0,
        rating: 0.0,
        reviewCount: 0,
        reviews: const [],
      );

      if (_savedTechEdits.containsKey(tech.id)) {
        final editMap = _savedTechEdits[tech.id]!;
        final parsed = TechnicianModel.fromJson(editMap);
        result = result.copyWith(
          name: parsed.name,
          phone: parsed.phone,
          categoryId: parsed.categoryId,
          categoryNameLao: parsed.categoryNameLao,
          skills: parsed.skills,
          completedJobs: parsed.completedJobs,
          startingPriceKip: parsed.startingPriceKip,
          district: parsed.district,
          province: parsed.province,
          bioLao: parsed.bioLao,
          experienceYears: parsed.experienceYears,
          avatarUrl: parsed.avatarUrl,
        );
      }

      if (_savedTechStars.containsKey(tech.id)) {
        final starMap = _savedTechStars[tech.id]!;
        final savedTotalStars =
            int.tryParse(starMap['total_stars']?.toString() ?? '0') ?? 0;
        final savedReviewCount =
            int.tryParse(starMap['review_count']?.toString() ?? '0') ?? 0;
        final savedRating =
            double.tryParse(starMap['rating']?.toString() ?? '0.0') ?? 0.0;
        final rawReviews = starMap['reviews'];
        final savedReviews = (rawReviews is List)
            ? rawReviews
                .whereType<Map<String, dynamic>>()
                .map(TechnicianReviewModel.fromJson)
                .toList()
            : <TechnicianReviewModel>[];
        final cleanReviewCount =
            (savedTotalStars == 0 && savedReviews.isEmpty) ? 0 : savedReviewCount;
        result = result.copyWith(
          totalStars: savedTotalStars,
          reviewCount: cleanReviewCount,
          rating: savedTotalStars == 0 ? 0.0 : savedRating,
          reviews: savedReviews,
        );
      }

      if (_savedTechAvatars.containsKey(tech.id)) {
        result = result.copyWith(avatarUrl: _savedTechAvatars[tech.id]);
      }
      return result;
    }).toList();
  }

  Future<void> loadInitialData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _loadSavedTechAvatars();
      _categories = await _technicianService.getCategories();
      _mergeCustomCategoriesIntoList();
      final fetched = await _technicianService.getTechnicians(
        categoryId: _selectedCategoryId,
        searchQuery: _searchQuery,
        province: _selectedProvince,
        onlyAvailable: _onlyAvailable,
      );
      _technicians = _applyPersistedAvatars(fetched);
      unawaited(syncStarsFromFirebase());
      unawaited(syncCategoriesFromFirebase());
      unawaited(syncTechniciansFromFirebase());
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshTechnicians() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _technicianService.getTechnicians(
        categoryId: _selectedCategoryId,
        searchQuery: _searchQuery,
        province: _selectedProvince,
        onlyAvailable: _onlyAvailable,
      );
      _technicians = _applyPersistedAvatars(fetched);
      unawaited(syncStarsFromFirebase());
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(String? categoryId) {
    if (_selectedCategoryId == categoryId) {
      _selectedCategoryId = null;
    } else {
      _selectedCategoryId = categoryId;
    }
    refreshTechnicians();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    refreshTechnicians();
  }

  void setProvince(String province) {
    _selectedProvince = province;
    refreshTechnicians();
  }

  void toggleOnlyAvailable(bool value) {
    _onlyAvailable = value;
    refreshTechnicians();
  }

  void clearFilters() {
    _selectedCategoryId = null;
    _selectedProvince = 'ທຸກແຂວງທົ່ວປະເທດ';
    _searchQuery = '';
    _onlyAvailable = false;
    refreshTechnicians();
  }

  TechnicianModel? getTechnicianById(String? id) {
    if (id == null) return null;
    try {
      return _technicians.firstWhere((t) => t.id == id);
    } catch (_) {
      return _technicians.isNotEmpty ? _technicians.first : null;
    }
  }

  Future<void> toggleTechnicianAvailability(String technicianId) async {
    final current = getTechnicianById(technicianId);
    if (current == null) return;

    try {
      final updated = await _technicianService.updateAvailability(
        technicianId: technicianId,
        isAvailable: !current.isAvailable,
      );
      final withSavedAvatar = _savedTechAvatars.containsKey(technicianId)
          ? updated.copyWith(avatarUrl: _savedTechAvatars[technicianId])
          : updated;
      final idx = _technicians.indexWhere((t) => t.id == technicianId);
      if (idx != -1) {
        _technicians[idx] = withSavedAvatar;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> updateTechnicianDetails(TechnicianModel updatedTech) async {
    try {
      await _persistTechEdit(updatedTech);
      final saved =
          await _technicianService.updateTechnicianProfile(updatedTech);
      final idx = _technicians.indexWhere((t) => t.id == saved.id);
      if (idx != -1) {
        _technicians[idx] = saved;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Permanently save the technician's chosen avatar until changed again
  Future<void> updateTechnicianAvatar({
    required String technicianId,
    required String? avatarUrl,
  }) async {
    await _persistTechAvatar(technicianId, avatarUrl);
    final current = getTechnicianById(technicianId);
    if (current == null) return;
    final updated = current.copyWith(avatarUrl: avatarUrl ?? '');
    await updateTechnicianDetails(updated);
  }

  /// Record a new customer star rating (1..5 stars) — cumulatively adds stars permanently
  /// with detailed customer & booking info so reviews can be audited in List or Dashboard view.
  Future<void> addCustomerReview({
    required String technicianId,
    required String customerName,
    String customerPhone = '',
    String serviceAddress = '',
    String bookingId = '',
    String serviceTitle = '',
    required double rating,
    required String comment,
  }) async {
    final current = getTechnicianById(technicianId);
    if (current == null) return;

    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final givenStars = rating.round().clamp(1, 5);
    final newReview = TechnicianReviewModel(
      id: 'rev_${now.millisecondsSinceEpoch}',
      customerName: customerName,
      customerPhone: customerPhone,
      serviceAddress: serviceAddress,
      bookingId: bookingId,
      serviceTitle: serviceTitle,
      rating: givenStars.toDouble(),
      comment: comment.trim().isEmpty
          ? 'ບໍລິການດີ ປະທັບໃຈຫຼາຍ!'
          : comment.trim(),
      dateText: dateStr,
    );

    final nextTotalStars = current.totalStars + givenStars;
    final nextReviewCount = current.reviewCount + 1;
    final roundedAvg =
        double.parse((nextTotalStars / nextReviewCount).toStringAsFixed(1));
    final nextReviews = [newReview, ...current.reviews];

    final updated = current.copyWith(
      totalStars: nextTotalStars,
      rating: roundedAvg,
      reviewCount: nextReviewCount,
      completedJobs: current.completedJobs + 1,
      reviews: nextReviews,
    );

    await _persistTechStars(
      technicianId,
      totalStars: nextTotalStars,
      reviewCount: nextReviewCount,
      rating: roundedAvg,
      reviews: nextReviews,
    );
    await _persistTechEdit(updated);
    await _technicianService.updateTechnicianProfile(updated);
    final idx = _technicians.indexWhere((t) => t.id == technicianId);
    if (idx != -1) {
      _technicians[idx] = updated;
    }
    notifyListeners();
  }

  Future<void> addNewCategory({
    required String nameLao,
    required String nameEn,
    required String descriptionLao,
    String iconName = 'general',
    int colorHex = 0xFF1976D2,
    String addedBy = 'ຊ່າງ / Admin',
  }) async {
    final created = await _technicianService.addCategory(
      nameLao: nameLao,
      nameEn: nameEn,
      descriptionLao: descriptionLao,
      iconName: iconName,
      colorHex: colorHex,
    );
    _categories = [..._categories, created];
    _customCategories = [..._customCategories, created];
    notifyListeners();

    await _saveCustomCategoriesToPrefs();
    await FirebaseSyncService.pushCustomCategory(created.id, {
      ...created.toJson(),
      'added_by': addedBy,
      'created_at': DateTime.now().toIso8601String(),
    });
    final logId = 'LOG-CAT-${DateTime.now().millisecondsSinceEpoch}';
    unawaited(FirebaseSyncService.pushAuditLog(logId, {
      'id': logId,
      'event_type': 'snapshot',
      'title': 'ເພີ່ມປະເພດວຽກໃໝ່: ${created.nameLao}',
      'details':
          'ເພີ່ມໂດຍ: $addedBy • ຊື່ອັງກິດ: ${created.nameEn} • ${created.descriptionLao}',
      'actor_name': addedBy,
      'booking_id': '',
      'amount_kip': 0,
      'timestamp': DateTime.now().toIso8601String(),
    }));
  }

  /// Auto-sync approved technicians from Firebase (`/technicians`) across all devices
  Future<void> syncTechniciansFromFirebase() async {
    try {
      final remote = await FirebaseSyncService.fetchApprovedTechniciansRaw();
      if (remote == null || remote.isEmpty) return;

      final byId = <String, TechnicianModel>{
        for (final t in _technicians) t.id: t,
      };
      bool addedOrUpdated = false;
      for (final raw in remote) {
        final tech = TechnicianModel.fromJson(raw);
        if (tech.id.isEmpty) continue;
        if (!byId.containsKey(tech.id)) {
          await _persistTechEdit(tech);
          if (tech.avatarUrl != null && tech.avatarUrl!.isNotEmpty) {
            await _persistTechAvatar(tech.id, tech.avatarUrl);
          }
          byId[tech.id] = tech;
          addedOrUpdated = true;
        }
      }
      if (addedOrUpdated) {
        _technicians = _applyPersistedAvatars(byId.values.toList());
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<TechnicianModel> registerTechnician({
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
    String? avatarUrl,
  }) async {
    final created = await _technicianService.registerNewTechnician(
      name: name,
      phone: phone,
      categoryId: categoryId,
      categoryNameLao: categoryNameLao,
      skills: skills,
      startingPriceKip: startingPriceKip,
      district: district,
      province: province,
      bioLao: bioLao,
      experienceYears: experienceYears,
    );
    final withAvatar = (avatarUrl != null && avatarUrl.isNotEmpty)
        ? created.copyWith(avatarUrl: avatarUrl)
        : created;
    await _persistTechEdit(withAvatar);
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      await _persistTechAvatar(withAvatar.id, avatarUrl);
    }
    await FirebaseSyncService.pushApprovedTechnician(
      withAvatar.id,
      withAvatar.toJson(),
    );
    await refreshTechnicians();
    return withAvatar;
  }
}
