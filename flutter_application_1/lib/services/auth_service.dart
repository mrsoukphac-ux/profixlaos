import '../core/config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';
import 'mock_data.dart';

/// Authentication result containing UserModel and JWT/session token
class AuthResponse {
  final UserModel user;
  final String token;

  const AuthResponse({
    required this.user,
    required this.token,
  });
}

/// Service handling Login, Registration, and Profile Updates via REST API or Mock fallback
class AuthService {
  final ApiClient _apiClient;
  final List<UserModel> _mockUsers =
      List<UserModel>.from(MockData.initialUsers);

  AuthService(this._apiClient);

  List<UserModel> get mockUsers => List.unmodifiable(_mockUsers);

  Future<AuthResponse> login({
    required String identifier, // email or phone
    required String password,
    UserRole? preferredRole,
  }) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (identifier.trim().isEmpty || password.trim().isEmpty) {
        throw const ApiException('ກະລຸນາປ້ອນອີເມວ/ເບີໂທ ແລະ ລະຫັດຜ່ານ');
      }

      final cleanId = identifier.trim().toLowerCase();
      final isAdmin = preferredRole == UserRole.admin ||
          cleanId.contains('admin');
      final isTech = !isAdmin &&
          (preferredRole == UserRole.technician ||
              cleanId.contains('tech') ||
              cleanId.contains('kham') ||
              cleanId.contains('9988'));

      final UserModel user;
      if (isAdmin) {
        user = MockData.demoAdminUser;
      } else if (isTech) {
        user = MockData.demoTechnicianUser;
      } else {
        user = MockData.demoCustomer;
      }

      const token = 'mock_jwt_token_profixlaos_2026';
      _apiClient.setAuthToken(token);
      return AuthResponse(user: user, token: token);
    }

    final response = await _apiClient.post(
      ApiConfig.loginEndpoint,
      body: {
        'identifier': identifier,
        'email': identifier,
        'password': password,
        if (preferredRole != null) 'role': preferredRole.value,
      },
    );

    final userMap = (response['user'] ?? response['data'] ?? response)
        as Map<String, dynamic>;
    final token = (response['token'] ?? '').toString();
    _apiClient.setAuthToken(token);

    return AuthResponse(
      user: UserModel.fromJson(userMap),
      token: token,
    );
  }

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    required String address,
  }) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      final newId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      final techId = role == UserRole.technician ? 'tech_01' : null;
      final user = UserModel(
        id: newId,
        name: name,
        email: email,
        phone: phone,
        role: role,
        address: address,
        technicianId: techId,
      );
      _mockUsers.add(user);
      const token = 'mock_jwt_token_profixlaos_new';
      _apiClient.setAuthToken(token);
      return AuthResponse(user: user, token: token);
    }

    final response = await _apiClient.post(
      ApiConfig.registerEndpoint,
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role.value,
        'address': address,
      },
    );

    final userMap = (response['user'] ?? response['data'] ?? response)
        as Map<String, dynamic>;
    final token = (response['token'] ?? '').toString();
    _apiClient.setAuthToken(token);

    return AuthResponse(
      user: UserModel.fromJson(userMap),
      token: token,
    );
  }

  Future<UserModel> updateProfile(UserModel updatedUser) async {
    if (ApiConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      final idx = _mockUsers.indexWhere((u) => u.id == updatedUser.id);
      if (idx != -1) {
        _mockUsers[idx] = updatedUser;
      }
      return updatedUser;
    }

    final response = await _apiClient.put(
      ApiConfig.profileEndpoint,
      body: updatedUser.toJson(),
    );

    final userMap = (response['user'] ?? response['data'] ?? response)
        as Map<String, dynamic>;
    return UserModel.fromJson(userMap);
  }
}
