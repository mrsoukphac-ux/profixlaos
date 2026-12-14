import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/api_config.dart';
import '../core/localization/app_language.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firebase_sync_service.dart';
import '../services/mock_data.dart';

/// State Management Provider for Authentication, Role Switching (Customer / Technician / Admin),
/// Persistent Avatar Storage (survives role switch, logout, and app restart), and API Config.
class AuthProvider extends ChangeNotifier {
  static const String _userAvatarsPrefsKey = 'profix_saved_user_avatars';
  static const String _userCoversPrefsKey = 'profix_saved_user_covers';
  static const String _userProfilesPrefsKey = 'profix_saved_user_profiles';
  static const String _registeredUsersPrefsKey = 'profix_registered_users_v1';
  static const String _lastLoginIdPrefsKey = 'profix_last_login_identifier_v1';
  static const String _deletedUsersPrefsKey = 'profix_deleted_user_ids_v1';

  /// 5 months inactivity threshold (150 days) for Admin deletion alert
  static const int inactivityThresholdDays = 150;

  final AuthService _authService;

  UserModel? _currentUser;
  String? _lastLoginIdentifier;
  Map<String, String> _savedUserAvatars = {};
  Map<String, String> _savedUserCovers = {};
  Map<String, Map<String, String>> _savedUserProfiles = {};
  Map<String, Map<String, dynamic>> _registeredUsers = {};
  Set<String> _deletedUserIds = {};
  bool _isDarkMode = false;
  AppLanguage _language = AppLanguage.lo;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._authService) {
    _loadSavedSession();
  }

  UserModel? get currentUser => _currentUser;
  String? get lastLoginIdentifier => _lastLoginIdentifier;
  List<UserModel> get allUsers {
    final map = <String, UserModel>{};
    for (final u in _authService.mockUsers) {
      if (_deletedUserIds.contains(u.id)) continue;
      map[u.id] = _applyPersistedAvatar(u);
    }
    _registeredUsers.forEach((id, raw) {
      if (_deletedUserIds.contains(id)) return;
      final parsed = UserModel.fromJson(raw);
      map[parsed.id] = _applyPersistedAvatar(parsed);
    });
    return map.values.toList();
  }

  /// Exact registration timestamp (`created_at`) for a user account
  DateTime? registeredAtForUser(String userId) {
    final raw = _registeredUsers[userId];
    final iso = (raw?['created_at'] ?? '').toString();
    if (iso.isEmpty) return null;
    return DateTime.tryParse(iso);
  }

  /// True if this account was created via the real Registration screen (`user_...`)
  bool isNewlyRegisteredUser(String userId) => userId.startsWith('user_');

  /// Last recorded activity timestamp for a user (registration, login, or profile update)
  DateTime lastActiveAtForUser(String userId) {
    final raw = _registeredUsers[userId];
    final iso = (raw?['last_active_at'] ??
            raw?['updated_at'] ??
            raw?['created_at'] ??
            '')
        .toString();
    return DateTime.tryParse(iso) ?? DateTime.now();
  }

  /// Days since last activity (considers both account activity and latest booking activity)
  int inactiveDaysForUser(String userId, {DateTime? latestBookingAt}) {
    DateTime latest = lastActiveAtForUser(userId);
    if (latestBookingAt != null && latestBookingAt.isAfter(latest)) {
      latest = latestBookingAt;
    }
    final diff = DateTime.now().difference(latest).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// True if the customer has been inactive for >= 5 months (150 days)
  bool isUserInactiveFiveMonths(String userId, {DateTime? latestBookingAt}) {
    return inactiveDaysForUser(userId, latestBookingAt: latestBookingAt) >=
        inactivityThresholdDays;
  }

  /// Permanently delete a customer account from local storage & Firebase Cloud (Admin action)
  Future<void> deleteUserAccount(String userId) async {
    _deletedUserIds.add(userId);
    _registeredUsers.remove(userId);
    _savedUserProfiles.remove(userId);
    _savedUserAvatars.remove(userId);
    _savedUserCovers.remove(userId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _deletedUsersPrefsKey,
        _deletedUserIds.toList(),
      );
      await prefs.setString(
        _registeredUsersPrefsKey,
        jsonEncode(_registeredUsers),
      );
      await prefs.setString(
        _userProfilesPrefsKey,
        jsonEncode(_savedUserProfiles),
      );
    } catch (_) {}
    await FirebaseSyncService.deleteUserProfile(userId);
    notifyListeners();
  }
  bool get isAuthenticated => _currentUser != null;
  bool get isDarkMode => _isDarkMode;
  AppLanguage get language => _language;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isCustomer => _currentUser?.role == UserRole.customer;
  bool get isTechnician => _currentUser?.role == UserRole.technician;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get useMockData => ApiConfig.useMockData;
  String get baseUrl => ApiConfig.baseUrl;

  /// Apply any persisted custom profile info (name, phone, address, avatar & cover) to a UserModel
  UserModel _applyPersistedAvatar(UserModel user) {
    var result = user;
    if (_savedUserProfiles.containsKey(user.id)) {
      final p = _savedUserProfiles[user.id]!;
      final savedName = (p['name'] ?? '').trim();
      final savedPhone = (p['phone'] ?? '').trim();
      final savedAddress = (p['address'] ?? '').trim();
      result = result.copyWith(
        name: savedName.isNotEmpty ? savedName : result.name,
        phone: savedPhone.isNotEmpty ? savedPhone : result.phone,
        address: savedAddress.isNotEmpty ? savedAddress : result.address,
      );
    }
    if (_savedUserAvatars.containsKey(user.id)) {
      final savedUrl = _savedUserAvatars[user.id];
      result = result.copyWith(avatarUrl: savedUrl);
    }
    if (_savedUserCovers.containsKey(user.id)) {
      final savedCover = _savedUserCovers[user.id];
      result = result.copyWith(coverImageUrl: savedCover);
    }
    return result;
  }

  Future<void> _loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load permanent user avatar map
      final rawAvatars = prefs.getString(_userAvatarsPrefsKey);
      if (rawAvatars != null && rawAvatars.isNotEmpty) {
        final decodedMap = jsonDecode(rawAvatars) as Map<String, dynamic>;
        _savedUserAvatars = decodedMap.map(
          (key, value) => MapEntry(key, value?.toString() ?? ''),
        );
      }

      // Load permanent user cover background map
      final rawCovers = prefs.getString(_userCoversPrefsKey);
      if (rawCovers != null && rawCovers.isNotEmpty) {
        final decodedCovers = jsonDecode(rawCovers) as Map<String, dynamic>;
        _savedUserCovers = decodedCovers.map(
          (key, value) => MapEntry(key, value?.toString() ?? ''),
        );
      }

      // Load permanent user profile info map (name, phone, address)
      final rawProfiles = prefs.getString(_userProfilesPrefsKey);
      if (rawProfiles != null && rawProfiles.isNotEmpty) {
        final decodedProfiles = jsonDecode(rawProfiles) as Map<String, dynamic>;
        _savedUserProfiles = decodedProfiles.map((key, value) {
          final inner = (value is Map)
              ? value.map((k, v) => MapEntry(k.toString(), v?.toString() ?? ''))
              : <String, String>{};
          return MapEntry(key, inner);
        });
      }

      // Load permanently registered user accounts
      final rawReg = prefs.getString(_registeredUsersPrefsKey);
      if (rawReg != null && rawReg.isNotEmpty) {
        final decodedReg = jsonDecode(rawReg) as Map<String, dynamic>;
        _registeredUsers = decodedReg.map((key, value) {
          final inner = (value is Map)
              ? value.map((k, v) => MapEntry(k.toString(), v))
              : <String, dynamic>{};
          return MapEntry(key, inner);
        });
      }

      // Load saved theme mode, language, last login identifier & deleted user IDs
      _isDarkMode = prefs.getBool('profix_dark_mode') ?? false;
      _language = AppLanguage.fromCode(prefs.getString('profix_language'));
      _lastLoginIdentifier = prefs.getString(_lastLoginIdPrefsKey);
      final delList = prefs.getStringList(_deletedUsersPrefsKey);
      if (delList != null) {
        _deletedUserIds = delList.toSet();
      }

      // Load active session user
      final savedUserJson = prefs.getString('profix_user');
      if (savedUserJson != null && savedUserJson.isNotEmpty) {
        final decoded = jsonDecode(savedUserJson) as Map<String, dynamic>;
        _currentUser = _applyPersistedAvatar(UserModel.fromJson(decoded));
        notifyListeners();
      }
    } catch (_) {
      // Ignore corrupt session cache
    }

    // Immediately pull permanently saved Cloud Profiles from Firebase so edits
    // survive new Chrome ports, new APK builds, and cross-device logins!
    await syncProfilesFromFirebase();
  }

  /// Fetch all permanently saved user profiles (name, phone, address, avatar, cover)
  /// from Firebase Cloud (`/user_profiles`) and apply them to local cache & active user.
  Future<void> syncProfilesFromFirebase() async {
    try {
      final cloudProfiles = await FirebaseSyncService.fetchAllUserProfiles();
      if (cloudProfiles == null || cloudProfiles.isEmpty) return;

      bool changed = false;
      cloudProfiles.forEach((userId, data) {
        final name = (data['name'] ?? '').toString().trim();
        final phone = (data['phone'] ?? '').toString().trim();
        final address = (data['address'] ?? '').toString().trim();
        final email = (data['email'] ?? '').toString().trim();
        final roleStr = (data['role'] ?? '').toString().trim();
        final avatarUrl = data['avatar_url']?.toString();
        final coverUrl = data['cover_image_url']?.toString();

        if (name.isNotEmpty || phone.isNotEmpty || address.isNotEmpty) {
          _savedUserProfiles[userId] = {
            'name': name,
            'phone': phone,
            'address': address,
          };
          changed = true;
        }
        // If this cloud node is a full registered user account (has email/role), store it for Login & Admin!
        if (!_deletedUserIds.contains(userId) &&
            (email.isNotEmpty ||
                roleStr.isNotEmpty ||
                userId.startsWith('user_'))) {
          _registeredUsers[userId] = {
            'id': userId,
            'name': name,
            'email': email,
            'phone': phone,
            'role': roleStr.isNotEmpty ? roleStr : 'customer',
            'address': address.isNotEmpty ? address : 'ນະຄອນຫຼວງວຽງຈັນ',
            'avatar_url': avatarUrl ?? '',
            'cover_image_url': coverUrl ?? '',
            'technician_id': data['technician_id']?.toString(),
            if (data['password'] != null) 'password': data['password'].toString(),
            if (data['created_at'] != null)
              'created_at': data['created_at'].toString(),
            if (data['last_active_at'] != null)
              'last_active_at': data['last_active_at'].toString(),
            if (data['updated_at'] != null)
              'updated_at': data['updated_at'].toString(),
          };
          changed = true;
        }
        if (avatarUrl != null) {
          if (avatarUrl.trim().isEmpty) {
            _savedUserAvatars.remove(userId);
          } else {
            _savedUserAvatars[userId] = avatarUrl.trim();
          }
          changed = true;
        }
        if (coverUrl != null) {
          if (coverUrl.trim().isEmpty) {
            _savedUserCovers.remove(userId);
          } else {
            _savedUserCovers[userId] = coverUrl.trim();
          }
          changed = true;
        }
      });

      if (changed) {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            _userProfilesPrefsKey,
            jsonEncode(_savedUserProfiles),
          );
          await prefs.setString(
            _userAvatarsPrefsKey,
            jsonEncode(_savedUserAvatars),
          );
          await prefs.setString(
            _userCoversPrefsKey,
            jsonEncode(_savedUserCovers),
          );
          await prefs.setString(
            _registeredUsersPrefsKey,
            jsonEncode(_registeredUsers),
          );
        } catch (_) {}

        if (_currentUser != null) {
          _currentUser = _applyPersistedAvatar(_currentUser!);
          await _saveSession(_currentUser);
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _pushUserProfileToCloud(
    UserModel user, {
    String? password,
  }) async {
    try {
      final nowIso = DateTime.now().toIso8601String();
      final existingPass =
          password ?? _registeredUsers[user.id]?['password']?.toString();
      final createdAt =
          _registeredUsers[user.id]?['created_at']?.toString() ?? nowIso;
      await FirebaseSyncService.pushUserProfile(user.id, {
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'phone': user.phone,
        'role': user.role.value,
        'address': user.address,
        'avatar_url': user.avatarUrl ?? '',
        'cover_image_url': user.coverImageUrl ?? '',
        if (user.technicianId != null) 'technician_id': user.technicianId,
        if (existingPass != null && existingPass.isNotEmpty)
          'password': existingPass,
        'created_at': createdAt,
        'last_active_at': nowIso,
        'updated_at': nowIso,
      });
    } catch (_) {}
  }

  Future<void> _saveLastLoginIdentifier(String identifier) async {
    final clean = identifier.trim();
    if (clean.isEmpty) return;
    _lastLoginIdentifier = clean;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastLoginIdPrefsKey, clean);
    } catch (_) {}
  }

  Future<void> _saveRegisteredUsersToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _registeredUsersPrefsKey,
        jsonEncode(_registeredUsers),
      );
    } catch (_) {}
  }

  Future<void> _saveSession(UserModel? user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (user == null) {
        await prefs.remove('profix_user');
      } else {
        await prefs.setString('profix_user', jsonEncode(user.toJson()));
      }
    } catch (_) {}
  }

  Future<void> _persistUserAvatar(String userId, String? avatarUrl) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final clean = (avatarUrl ?? '').trim();
      if (clean.isEmpty) {
        _savedUserAvatars.remove(userId);
      } else {
        _savedUserAvatars[userId] = clean;
      }
      await prefs.setString(
        _userAvatarsPrefsKey,
        jsonEncode(_savedUserAvatars),
      );
    } catch (_) {}
  }

  Future<void> _persistUserCover(String userId, String? coverUrl) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final clean = (coverUrl ?? '').trim();
      if (clean.isEmpty) {
        _savedUserCovers.remove(userId);
      } else {
        _savedUserCovers[userId] = clean;
      }
      await prefs.setString(
        _userCoversPrefsKey,
        jsonEncode(_savedUserCovers),
      );
    } catch (_) {}
  }

  Future<void> _persistUserProfileFields({
    required String userId,
    required String name,
    required String phone,
    required String address,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _savedUserProfiles[userId] = {
        'name': name,
        'phone': phone,
        'address': address,
      };
      await prefs.setString(
        _userProfilesPrefsKey,
        jsonEncode(_savedUserProfiles),
      );
    } catch (_) {}
  }

  Future<bool> login({
    required String identifier,
    required String password,
    UserRole? preferredRole,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Pull latest registered accounts from Firebase so users can log in on ANY device!
      await syncProfilesFromFirebase();

      String norm(String v) =>
          v.trim().toLowerCase().replaceAll(RegExp(r'[\s\-\(\)]'), '');

      final cleanId = norm(identifier);
      final cleanPass = password.trim();

      // 1. Check real registered accounts (matched by Email or Phone).
      //    If multiple accounts match the same phone, ALWAYS prefer the newest
      //    real registered account (`user_...`) over older demo accounts (`cust_01`)!
      final matches = <Map<String, dynamic>>[];
      for (final raw in _registeredUsers.values) {
        final uid = (raw['id'] ?? '').toString();
        if (_deletedUserIds.contains(uid)) continue;
        final regEmail = norm((raw['email'] ?? '').toString());
        final regPhone = norm((raw['phone'] ?? '').toString());
        if ((regEmail.isNotEmpty && regEmail == cleanId) ||
            (regPhone.isNotEmpty && regPhone == cleanId)) {
          matches.add(raw);
        }
      }

      if (matches.isNotEmpty) {
        matches.sort((a, b) {
          final aIsNew = (a['id'] ?? '').toString().startsWith('user_') ? 1 : 0;
          final bIsNew = (b['id'] ?? '').toString().startsWith('user_') ? 1 : 0;
          if (aIsNew != bIsNew) return bIsNew.compareTo(aIsNew);
          final aTime = (a['created_at'] ?? a['updated_at'] ?? '').toString();
          final bTime = (b['created_at'] ?? b['updated_at'] ?? '').toString();
          return bTime.compareTo(aTime);
        });
        final matchedReg = matches.first;
        final savedPass = (matchedReg['password'] ?? '').toString();
        if (savedPass.isNotEmpty && savedPass != cleanPass) {
          throw Exception('ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ ກະລຸນາກວດສອບຄືນ');
        }
        final user = _applyPersistedAvatar(UserModel.fromJson(matchedReg));
        final nowIso = DateTime.now().toIso8601String();
        matchedReg['last_active_at'] = nowIso;
        _registeredUsers[user.id] = matchedReg;
        await _saveRegisteredUsersToPrefs();
        await _saveLastLoginIdentifier(identifier);
        await _pushUserProfileToCloud(user, password: savedPass);

        _currentUser = user;
        await _saveSession(_currentUser);
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // 2. Fallback to Demo / REST API login
      final result = await _authService.login(
        identifier: identifier,
        password: password,
        preferredRole: preferredRole,
      );
      _currentUser = _applyPersistedAvatar(result.user);
      await _saveLastLoginIdentifier(identifier);
      await _saveSession(_currentUser);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Quick one-tap demo login for Customer, Technician, or Admin role
  Future<void> loginAsDemoRole(UserRole role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 250));
    final UserModel baseUser;
    switch (role) {
      case UserRole.technician:
        baseUser = MockData.demoTechnicianUser;
        break;
      case UserRole.admin:
        baseUser = MockData.demoAdminUser;
        break;
      case UserRole.customer:
        baseUser = MockData.demoCustomer;
        break;
    }
    _currentUser = _applyPersistedAvatar(baseUser);
    await _saveSession(_currentUser);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    required String address,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        role: role,
        address: address,
      );
      final nowIso = DateTime.now().toIso8601String();
      final newUser = result.user;
      _registeredUsers[newUser.id] = {
        ...newUser.toJson(),
        'password': password.trim(),
        'created_at': nowIso,
        'last_active_at': nowIso,
        'updated_at': nowIso,
      };
      await _saveRegisteredUsersToPrefs();
      await _saveLastLoginIdentifier(
        phone.trim().isNotEmpty ? phone.trim() : email.trim(),
      );
      await _persistUserProfileFields(
        userId: newUser.id,
        name: newUser.name,
        phone: newUser.phone,
        address: newUser.address,
      );
      // Save newly registered customer/technician permanently to Firebase Cloud (`/user_profiles`)
      await _pushUserProfileToCloud(newUser, password: password.trim());

      // Also push a permanent registration Audit Log to Firebase (`/audit_logs`) for Admin tracking
      final regLogId = 'LOG-REG-${DateTime.now().millisecondsSinceEpoch}';
      await FirebaseSyncService.pushAuditLog(regLogId, {
        'id': regLogId,
        'event_type': 'register',
        'title':
            'ສະໝັກສະມາຊິກໃໝ່ (${newUser.role.shortLaoLabel}): ${newUser.name}',
        'details':
            'ເບີໂທ: ${newUser.phone} • ອີເມວ: ${newUser.email} • ທີ່ຢູ່: ${newUser.address} • ລະຫັດ: ${newUser.id}',
        'actor_name': newUser.name,
        'booking_id': '',
        'amount_kip': 0,
        'timestamp': nowIso,
      });

      _currentUser = _applyPersistedAvatar(newUser);
      await _saveSession(_currentUser);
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

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
    String? avatarUrl,
    String? coverImageUrl,
  }) async {
    if (_currentUser == null) return false;
    _errorMessage = null;

    final cleanName = name.trim().isNotEmpty ? name.trim() : _currentUser!.name;
    final cleanPhone =
        phone.trim().isNotEmpty ? phone.trim() : _currentUser!.phone;
    final cleanAddress =
        address.trim().isNotEmpty ? address.trim() : _currentUser!.address;

    final nextAvatar = avatarUrl ?? _currentUser!.avatarUrl;
    final nextCover = coverImageUrl ?? _currentUser!.coverImageUrl;

    // 1. Update UI state IMMEDIATELY so the new name/phone/address shows instantly
    final updated = _currentUser!.copyWith(
      name: cleanName,
      phone: cleanPhone,
      address: cleanAddress,
      avatarUrl: nextAvatar,
      coverImageUrl: nextCover,
    );
    _currentUser = updated;
    notifyListeners();

    // 2. Persist permanently to SharedPreferences & sync to AuthService
    await _persistUserProfileFields(
      userId: updated.id,
      name: cleanName,
      phone: cleanPhone,
      address: cleanAddress,
    );
    if (avatarUrl != null) {
      await _persistUserAvatar(updated.id, avatarUrl);
    }
    if (coverImageUrl != null) {
      await _persistUserCover(updated.id, coverImageUrl);
    }
    await _saveSession(_currentUser);

    // 3. Push permanently to Firebase Cloud (`/user_profiles/<id>`) so edits survive
    //    new Chrome ports, new APK builds, and sync across Phone <-> PC!
    await _pushUserProfileToCloud(updated);

    try {
      await _authService.updateProfile(updated);
    } catch (_) {
      // Keep local & cloud saved profile even if remote REST API is offline
    }

    return true;
  }

  Future<void> updateAvatarUrl(String? newAvatarUrl) async {
    if (_currentUser == null) return;
    await _persistUserAvatar(_currentUser!.id, newAvatarUrl);
    await updateProfile(
      name: _currentUser!.name,
      phone: _currentUser!.phone,
      address: _currentUser!.address,
      avatarUrl: newAvatarUrl ?? '',
    );
  }

  Future<void> updateCoverImageUrl(String? newCoverUrl) async {
    if (_currentUser == null) return;
    await _persistUserCover(_currentUser!.id, newCoverUrl);
    await updateProfile(
      name: _currentUser!.name,
      phone: _currentUser!.phone,
      address: _currentUser!.address,
      coverImageUrl: newCoverUrl ?? '',
    );
  }

  /// Login or reset password via 6-digit SMS OTP code sent to phone number
  Future<bool> loginWithPhoneOtp({
    required String phone,
    required String otpCode,
    String? newPassword,
    UserRole role = UserRole.customer,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 350));
      if (otpCode.trim().length < 4) {
        throw Exception('ລະຫັດ OTP ບໍ່ຖືກຕ້ອງ');
      }

      final cleanPhone = phone.trim();
      final baseUser = role == UserRole.technician
          ? MockData.demoTechnicianUser.copyWith(phone: cleanPhone)
          : MockData.demoCustomer.copyWith(phone: cleanPhone);

      _currentUser = _applyPersistedAvatar(baseUser);
      await _saveSession(_currentUser);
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

  /// Switch between Customer, Technician, and Admin view while preserving each account's saved avatar
  Future<void> switchRole(UserRole targetRole) async {
    if (_currentUser == null) return;
    if (_currentUser!.role == targetRole) return;

    final UserModel baseUser;
    switch (targetRole) {
      case UserRole.technician:
        baseUser = MockData.demoTechnicianUser;
        break;
      case UserRole.admin:
        baseUser = MockData.demoAdminUser;
        break;
      case UserRole.customer:
        baseUser = MockData.demoCustomer;
        break;
    }
    _currentUser = _applyPersistedAvatar(baseUser);
    await _saveSession(_currentUser);
    notifyListeners();
  }

  void updateApiSettings({required bool useMock, required String newBaseUrl}) {
    ApiConfig.useMockData = useMock;
    if (newBaseUrl.trim().isNotEmpty) {
      ApiConfig.baseUrl = newBaseUrl.trim();
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('profix_dark_mode', isDark);
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage newLang) async {
    if (_language == newLang) return;
    _language = newLang;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profix_language', newLang.code);
    } catch (_) {}
  }

  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    await _saveSession(null);
    notifyListeners();
  }

  /// Delete the currently logged-in account and clear saved session/avatar
  Future<void> deleteCurrentAccount() async {
    final userId = _currentUser?.id;
    if (userId != null) {
      await _persistUserAvatar(userId, null);
    }
    _currentUser = null;
    _errorMessage = null;
    await _saveSession(null);
    notifyListeners();
  }
}
