import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/technician_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'services/auth_service.dart';
import 'services/booking_service.dart';
import 'services/technician_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();

  runApp(
    ProfixLaosApp(apiClient: apiClient),
  );
}

/// Root Application Widget for ProfixLaos (ແອັບຄົ້ນຫາຊ່າງ ແລະ ຈອງບໍລິການຊ່າງສ້ອມແປງບ້ານ)
class ProfixLaosApp extends StatelessWidget {
  final ApiClient apiClient;

  const ProfixLaosApp({
    super.key,
    required this.apiClient,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(apiClient)),
        ),
        ChangeNotifierProvider(
          create: (_) => TechnicianProvider(TechnicianService(apiClient)),
        ),
        ChangeNotifierProvider(
          create: (_) => BookingProvider(BookingService(apiClient)),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) => MaterialApp(
          title:
              'ແອັບພີເຄຊັ້ນ ProfixLaos ສຳລັບຄົ້ນຫາຊ່າງ, ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: auth.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: const _AuthGate(),
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }
    return const MainNavigationScreen();
  }
}
