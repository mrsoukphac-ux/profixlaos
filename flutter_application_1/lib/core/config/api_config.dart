/// API Configuration for ProfixLaos
/// (ແອັບພີເຄຊັ້ນ ProfixLaos ສຳລັບຄົ້ນຫາຊ່າງ, ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ ແລະ ອະນາໄມບ້ານ)
class ApiConfig {
  ApiConfig._();

  /// Toggle between Mock Mode (offline demo/testing) and Real REST API Mode.
  /// Can also be toggled dynamically at runtime via AuthProvider / Profile settings.
  static bool useMockData = true;

  /// Base URL for REST API backend (PHP/MySQL `papayashot_technic`).
  /// - Android Emulator localhost: 'http://10.0.2.2/profixlaos_api/api'
  /// - iOS Simulator / Windows / Web localhost: 'http://localhost/profixlaos_api/api'
  /// - Production server: 'https://api.profixlaos.la/v1'
  static String baseUrl = 'http://10.0.2.2/profixlaos_api/api';

  /// Default timeout duration for HTTP calls
  static const Duration timeout = Duration(seconds: 15);

  // Auth Endpoints
  static const String loginEndpoint = '/auth/login.php';
  static const String registerEndpoint = '/auth/register.php';
  static const String profileEndpoint = '/auth/profile.php';

  // Categories & Technicians Endpoints
  static const String categoriesEndpoint = '/categories/list.php';
  static const String techniciansEndpoint = '/technicians/list.php';
  static const String technicianDetailEndpoint = '/technicians/detail.php';
  static const String technicianAvailabilityEndpoint =
      '/technicians/availability.php';

  // Bookings & Payments Endpoints
  static const String bookingsListEndpoint = '/bookings/list.php';
  static const String bookingCreateEndpoint = '/bookings/create.php';
  static const String bookingStatusEndpoint = '/bookings/update_status.php';
  static const String bookingPaymentEndpoint = '/bookings/pay.php';
}
