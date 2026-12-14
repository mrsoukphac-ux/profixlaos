import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../widgets/app_user_guide_dialog.dart';
import 'admin/admin_dashboard_screen.dart';
import 'customer/customer_bookings_screen.dart';
import 'customer/customer_home_screen.dart';
import 'profile/profile_screen.dart';
import 'technician/technician_dashboard_screen.dart';
import 'technician/technician_jobs_screen.dart';

/// Main Bottom Navigation Shell that adapts tabs based on UserRole (Customer, Technician, or Admin)
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  UserRole? _lastRole;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bookingProvider = context.watch<BookingProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    // Reset tab index if user switches between Customer, Technician, and Admin roles
    if (_lastRole != user.role) {
      _lastRole = user.role;
      _currentIndex = 0;
    }

    final techId = user.technicianId ?? 'tech_01';
    final pendingTechCount =
        bookingProvider.incomingRequestsForTechnician(techId).length;
    final lang = auth.language;

    final List<Widget> pages;
    final List<NavigationDestination> destinations;

    switch (user.role) {
      case UserRole.customer:
        pages = const [
          CustomerHomeScreen(),
          CustomerBookingsScreen(),
          ProfileScreen(),
        ];
        destinations = [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: AppStrings.tr(
              lang,
              lo: 'ຄົ້ນຫາຊ່າງສ້ອມແປງ',
              th: 'ค้นหาช่างซ่อม',
              en: 'Find Technicians',
            ),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month_rounded),
            label: AppStrings.tr(
              lang,
              lo: 'ການຈອງ & ຊຳລະເງິນ',
              th: 'การจอง & ชำระเงิน',
              en: 'Bookings & Pay',
            ),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: AppStrings.tr(
              lang,
              lo: 'ໂປຣໄຟລ໌',
              th: 'โปรไฟล์',
              en: 'Profile',
            ),
          ),
        ];
        break;

      case UserRole.technician:
        pages = const [
          TechnicianDashboardScreen(),
          TechnicianJobsScreen(),
          ProfileScreen(),
        ];
        destinations = [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingTechCount > 0,
              label: Text('$pendingTechCount'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingTechCount > 0,
              label: Text('$pendingTechCount'),
              child: const Icon(Icons.notifications_active_rounded),
            ),
            label: 'ຮັບງານໃໝ່',
          ),
          const NavigationDestination(
            icon: Icon(Icons.handyman_outlined),
            selectedIcon: Icon(Icons.handyman_rounded),
            label: 'ວຽກຂອງຂ້ອຍ',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'ໂປຣໄຟລ໌ຊ່າງ',
          ),
        ];
        break;

      case UserRole.admin:
        pages = const [
          AdminDashboardScreen(),
          ProfileScreen(),
        ];
        destinations = const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'ຈັດການລະບົບ (Admin)',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'ໂປຣໄຟລ໌ຜູ້ດູແລ',
          ),
        ];
        break;
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: Colors.grey.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              // Far Bottom-Left Corner: App User Guide Button ("ຄູ່ມືນຳໃຊ້ ລູກຄ້າ & ຊ່າງ")
              Padding(
                padding: EdgeInsets.only(
                  left: MediaQuery.sizeOf(context).width < 600 ? 6 : 10,
                  right: MediaQuery.sizeOf(context).width < 600 ? 0 : 4,
                ),
                child: AppUserGuideCornerButton(
                  initialRoleTab: user.role == UserRole.technician ? 1 : 0,
                ),
              ),
              Expanded(
                child: NavigationBar(
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (idx) {
                    setState(() => _currentIndex = idx);
                  },
                  destinations: destinations,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
