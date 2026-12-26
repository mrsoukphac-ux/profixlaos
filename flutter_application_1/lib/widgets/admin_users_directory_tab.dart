import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/booking_model.dart';
import '../models/technician_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/technician_provider.dart';
import 'status_badge.dart';
import 'user_avatar.dart';

/// Unified Admin Accounts & Activity Directory Tab:
/// - Cleanly separates Customers (ລູກຄ້າ) and Technicians (ຊ່າງ / ຜູ້ໃຫ້ບໍລິການ) inside one module
/// - Syncs live with real registrations from Login/Register screen via Firebase (`/user_profiles`)
/// - Shows exact registration Date & Time (`dd/MM/yyyy • HH:mm:ss`) and Last Active timestamp
/// - Supports live keyword search + tap any account to inspect their full activity history
/// - Includes 5-Month (150-day) Inactivity Auto-Alert + 1-tap Delete for Admin
class AdminUsersDirectoryTab extends StatefulWidget {
  const AdminUsersDirectoryTab({super.key});

  @override
  State<AdminUsersDirectoryTab> createState() => _AdminUsersDirectoryTabState();
}

class _AdminUsersDirectoryTabState extends State<AdminUsersDirectoryTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _roleFilter = 'all'; // 'all' | 'customer' | 'technician' | 'new'
  bool _isSyncing = false;
  Timer? _autoSyncTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshNow(silent: true);
    });
    _autoSyncTimer = Timer.periodic(
      const Duration(seconds: 6),
      (_) => _refreshNow(silent: true),
    );
  }

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshNow({bool silent = false}) async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final bookingProvider = context.read<BookingProvider>();
    if (!silent) setState(() => _isSyncing = true);
    try {
      await auth.syncAllWithCloud();
      await bookingProvider.syncFromFirebase();
    } finally {
      if (mounted && !silent) setState(() => _isSyncing = false);
    }
  }

  void _showCustomerActivityModal({
    required BuildContext context,
    required UserModel user,
    required AuthProvider auth,
    required BookingProvider bookingProvider,
  }) {
    final custBookings = bookingProvider.bookingsForCustomer(user.id);
    final custVouchers = bookingProvider.vouchersForCustomer(user.id);
    final regAt = auth.registeredAtForUser(user.id);
    final lastActive = auth.lastActiveAtForUser(user.id);
    DateTime? latestBookingAt;
    for (final b in custBookings) {
      if (latestBookingAt == null || b.createdAt.isAfter(latestBookingAt)) {
        latestBookingAt = b.createdAt;
      }
    }
    final inactiveDays = auth.inactiveDaysForUser(
      user.id,
      latestBookingAt: latestBookingAt,
    );
    final totalSpent = custBookings
        .where((b) => b.paymentStatus == PaymentStatus.paid)
        .fold<int>(0, (sum, b) => sum + b.estimatedPriceKip);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            UserAvatar(
              avatarUrl: user.avatarUrl,
              fallbackText: user.name,
              radius: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'ລູກຄ້າ • ລະຫັດ ${user.id}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _infoLine('ເບີໂທລະສັບ', user.phone),
                if (user.email.isNotEmpty) _infoLine('ອີເມວ', user.email),
                _infoLine('ທີ່ຢູ່', user.address),
                _infoLine(
                  'ວັນ-ເວລາສະໝັກ',
                  regAt != null
                      ? DateFormat('dd/MM/yyyy • ເວລາ HH:mm:ss').format(regAt)
                      : 'ບັນຊີຫຼັກໃນລະບົບ',
                ),
                _infoLine(
                  'ເຄື່ອນໄຫວຫຼ້າສຸດ',
                  '${DateFormat('dd/MM/yyyy • HH:mm').format(lastActive)} (ຂາດ $inactiveDays/150 ວັນ)',
                ),
                const Divider(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _miniStatChip(
                      'ການຈອງທັງໝົດ',
                      '${custBookings.length} ຄັ້ງ',
                      AppTheme.primaryColor,
                    ),
                    _miniStatChip(
                      'ຍອດຊຳລະແລ້ວ',
                      AppTheme.formatKip(totalSpent),
                      AppTheme.successColor,
                    ),
                    _miniStatChip(
                      'ບັດຂອງລາງວັນ',
                      '${custVouchers.length} ບັດ',
                      const Color(0xFFD97706),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '📋 ປະຫວັດການເຄື່ອນໄຫວ & ການຈອງ (${custBookings.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                if (custBookings.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'ຍັງບໍ່ມີປະຫວັດການຈອງຊ່າງ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  )
                else
                  ...custBookings.map((b) => _bookingMiniRow(b)),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ປິດ'),
          ),
        ],
      ),
    );
  }

  void _showTechnicianActivityModal({
    required BuildContext context,
    required String name,
    required String id,
    required String phone,
    required String email,
    required String address,
    String? avatarUrl,
    DateTime? registeredAt,
    String? categoryLabel,
    int? totalStars,
    int? reviewCount,
    required List<BookingModel> jobs,
  }) {
    final earned = jobs
        .where((b) =>
            b.status == BookingStatus.completed ||
            b.paymentStatus == PaymentStatus.paid)
        .fold<int>(0, (sum, b) => sum + b.estimatedPriceKip);
    final completed =
        jobs.where((b) => b.status == BookingStatus.completed).length;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            UserAvatar(
              avatarUrl: avatarUrl,
              fallbackText: name,
              fallbackIcon: Icons.engineering_rounded,
              radius: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${categoryLabel ?? "ຊ່າງ / ຜູ້ໃຫ້ບໍລິການ"} • ລະຫັດ $id',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _infoLine('ເບີໂທລະສັບ', phone),
                if (email.isNotEmpty) _infoLine('ອີເມວ', email),
                _infoLine('ພື້ນທີ່ / ທີ່ຢູ່', address),
                _infoLine(
                  'ວັນ-ເວລາສະໝັກ',
                  registeredAt != null
                      ? DateFormat('dd/MM/yyyy • ເວລາ HH:mm:ss')
                          .format(registeredAt)
                      : 'ຊ່າງຫຼັກໃນລະບົບ ProfixLaos',
                ),
                const Divider(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _miniStatChip(
                      'ງານທັງໝົດ',
                      '${jobs.length} ງານ ($completed ສຳເລັດ)',
                      AppTheme.primaryColor,
                    ),
                    _miniStatChip(
                      'ລາຍຮັບສະສົມ',
                      AppTheme.formatKip(earned),
                      AppTheme.successColor,
                    ),
                    if (totalStars != null)
                      _miniStatChip(
                        'ດາວສະສົມ',
                        '★ $totalStars (${reviewCount ?? 0} ຣີວິວ)',
                        const Color(0xFFD97706),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '🛠️ ປະຫວັດງານທີ່ຮັບ & ການເຄື່ອນໄຫວ (${jobs.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                if (jobs.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'ຍັງບໍ່ມີລາຍການຮັບງານ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  )
                else
                  ...jobs.map((b) => _bookingMiniRow(b)),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ປິດ'),
          ),
        ],
      ),
    );
  }

  Widget _bookingMiniRow(BookingModel b) {
    final ts = DateFormat('dd/MM/yyyy HH:mm').format(b.createdAt);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '#${b.id} • ${b.categoryNameLao}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              StatusBadge(status: b.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'ລູກຄ້າ: ${b.customerName} ➔ ຊ່າງ: ${b.technicianName}',
            style: const TextStyle(fontSize: 11.5),
          ),
          const SizedBox(height: 2),
          Text(
            '🕒 $ts • 💰 ${AppTheme.formatKip(b.estimatedPriceKip)} (${b.paymentStatus.laoLabel})',
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppTheme.textSecondary),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteUser(
    BuildContext context,
    AuthProvider auth,
    UserModel u,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ຢືນຢັນລົບບັນຊີຜູ້ໃຊ້'),
        content: Text(
          'ຕ້ອງການລົບບັນຊີ "${u.name}" (${u.phone}) ອອກຈາກລະບົບ ແລະ Firebase ຖາວອນແທ້ບໍ່?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ຍົກເລີກ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerColor,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('ລົບບັນຊີທັນທີ'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await auth.deleteUserAccount(u.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ລົບບັນຊີ "${u.name}" ອອກຈາກລະບົບແລ້ວ!'),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final techProvider = context.watch<TechnicianProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    final query = _searchCtrl.text.trim().toLowerCase();

    // 1. Separate Customers & Newly Registered Technicians from AuthProvider
    final allCustomers = auth.allUsers
        .where((u) => u.role == UserRole.customer)
        .toList()
      ..sort((a, b) {
        final aNew = auth.isNewlyRegisteredUser(a.id) ? 1 : 0;
        final bNew = auth.isNewlyRegisteredUser(b.id) ? 1 : 0;
        if (aNew != bNew) return bNew.compareTo(aNew);
        final aTs = auth.registeredAtForUser(a.id) ?? DateTime(2020);
        final bTs = auth.registeredAtForUser(b.id) ?? DateTime(2020);
        return bTs.compareTo(aTs);
      });

    final newlyRegisteredTechUsers = auth.allUsers
        .where(
          (u) =>
              u.role == UserRole.technician && auth.isNewlyRegisteredUser(u.id),
        )
        .toList()
      ..sort((a, b) {
        final aTs = auth.registeredAtForUser(a.id) ?? DateTime(2020);
        final bTs = auth.registeredAtForUser(b.id) ?? DateTime(2020);
        return bTs.compareTo(aTs);
      });

    final allDirectoryTechs = techProvider.technicians;

    // Count newly registered accounts (both Customers & Technicians)
    final totalNewRegistrations = allCustomers
            .where((u) => auth.isNewlyRegisteredUser(u.id))
            .length +
        newlyRegisteredTechUsers.length;

    // 5-Month Inactivity check for all Customers
    final inactiveCustomers = allCustomers.where((u) {
      final custBookings = bookingProvider.bookingsForCustomer(u.id);
      DateTime? latestBookingAt;
      for (final b in custBookings) {
        if (latestBookingAt == null || b.createdAt.isAfter(latestBookingAt)) {
          latestBookingAt = b.createdAt;
        }
      }
      return auth.isUserInactiveFiveMonths(
        u.id,
        latestBookingAt: latestBookingAt,
      );
    }).toList();

    // Apply Search + Role Filter
    bool matchesUser(UserModel u) {
      if (_roleFilter == 'new' && !auth.isNewlyRegisteredUser(u.id)) {
        return false;
      }
      if (query.isEmpty) return true;
      final hay = '${u.name} ${u.phone} ${u.email} ${u.address} ${u.id}'
          .toLowerCase();
      return hay.contains(query);
    }

    bool matchesTech(TechnicianModel t) {
      if (_roleFilter == 'new') return false;
      if (query.isEmpty) return true;
      final hay =
          '${t.name} ${t.phone} ${t.categoryNameLao} ${t.district} ${t.province} ${t.id}'
              .toLowerCase();
      return hay.contains(query);
    }

    final filteredCustomers = (_roleFilter == 'technician')
        ? <UserModel>[]
        : allCustomers.where(matchesUser).toList();

    final filteredNewTechUsers = (_roleFilter == 'customer')
        ? <UserModel>[]
        : newlyRegisteredTechUsers.where(matchesUser).toList();

    final filteredDirectoryTechs = (_roleFilter == 'customer')
        ? <TechnicianModel>[]
        : allDirectoryTechs.where(matchesTech).toList();

    final totalTechCount =
        allDirectoryTechs.length + newlyRegisteredTechUsers.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Top Header Banner + Live Sync Button
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF06385B), Color(0xFF0D47A1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 19,
                    backgroundColor: Color(0xFFDBEAFE),
                    child: Icon(
                      Icons.people_alt_rounded,
                      color: AppTheme.primaryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ສູນຈັດການຂໍ້ມູນລູກຄ້າ & ຊ່າງ (ຊິງສົດຈາກການສະໝັກ)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'ແຍກຂໍ້ມູນລູກຄ້າ-ຊ່າງຊັດເຈນ • ບອກວັນ-ເວລາສະໝັກ • ຄົ້ນຫາ & ກວດສອບການເຄື່ອນໄຫວໄດ້ທັນທີ',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _bannerPill('👥 ລູກຄ້າ: ${allCustomers.length}'),
                  _bannerPill('👷 ຊ່າງ: $totalTechCount'),
                  _bannerPill('🆕 ສະໝັກໃໝ່: $totalNewRegistrations'),
                  ElevatedButton.icon(
                    onPressed: _isSyncing ? null : () => _refreshNow(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: _isSyncing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync_rounded, size: 16),
                    label: const Text(
                      'ດຶງຂໍ້ມູນສະມາຊິກຫຼ້າສຸດ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. 5-Month Inactivity Auto-Alert Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: inactiveCustomers.isNotEmpty
                ? const Color(0xFFFEF2F2)
                : const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: inactiveCustomers.isNotEmpty
                  ? const Color(0xFFFCA5A5)
                  : const Color(0xFF86EFAC),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                inactiveCustomers.isNotEmpty
                    ? Icons.warning_amber_rounded
                    : Icons.verified_user_rounded,
                color: inactiveCustomers.isNotEmpty
                    ? AppTheme.dangerColor
                    : AppTheme.successColor,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inactiveCustomers.isNotEmpty
                          ? '⚠️ ແຈ້ງເຕືອນ: ພົບ ${inactiveCustomers.length} ບັນຊີລູກຄ້າບໍ່ມີການເຄື່ອນໄຫວເກີນ 5 ເດືອນ (150 ວັນ)!'
                          : '✅ ລະບົບກວດສອບບັນຊີບໍ່ເຄື່ອນໄຫວ 5 ເດືອນ (150 ວັນ)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: inactiveCustomers.isNotEmpty
                            ? AppTheme.dangerColor
                            : const Color(0xFF047857),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      inactiveCustomers.isNotEmpty
                          ? 'ແນະນຳໃຫ້ Admin ກົດປຸ່ມ “🗑️ ລົບບັນຊີ” ທາງຂວາຂອງບັນຊີທີ່ໝົດອາຍຸທັນທີ.'
                          : 'ຍັງບໍ່ມີບັນຊີລູກຄ້າທີ່ຂາດການເຄື່ອນໄຫວເກີນ 5 ເດືອນ (ຖ້າຄົບ 150 ວັນ ລະບົບຈະແຈ້ງເຕືອນໃຫ້ Admin ລົບທັນທີ).',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2.5 Pending & Recent Technician Partner Applications (Admin Approval + 6-digit Code)
        if (auth.technicianApplications.isNotEmpty) ...[
          _buildTechnicianApplicationsSection(context, auth, techProvider),
          const SizedBox(height: 12),
        ],

        // 3. Search Bar & Role Separation Filter Chips
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText:
                        'ຄົ້ນຫາຊື່ລູກຄ້າ, ຊື່ຊ່າງ, ເບີໂທ, ອີເມວ ຫຼື ທີ່ຢູ່...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip(
                        'all',
                        '📋 ທັງໝົດ (${allCustomers.length + totalTechCount})',
                      ),
                      _filterChip(
                        'customer',
                        '👥 ລູກຄ້າ (${allCustomers.length})',
                      ),
                      _filterChip(
                        'technician',
                        '👷 ຊ່າງ / ບໍລິການ ($totalTechCount)',
                      ),
                      _filterChip(
                        'new',
                        '🆕 ສະໝັກໃໝ່ ($totalNewRegistrations)',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // =====================================================================
        // SECTION A: CUSTOMERS (ລູກຄ້າ)
        // =====================================================================
        if (_roleFilter != 'technician') ...[
          _sectionHeader(
            icon: Icons.person_rounded,
            color: AppTheme.successColor,
            title: '👥 ຂໍ້ມູນລູກຄ້າ (${filteredCustomers.length} ບັນຊີ)',
            subtitle: 'ແຕະໃສ່ລາຍຊື່ເພື່ອກວດສອບປະຫວັດການຈອງ & ການເຄື່ອນໄຫວ',
          ),
          const SizedBox(height: 8),
          if (filteredCustomers.isEmpty)
            _emptyBox('ບໍ່ພົບຂໍ້ມູນລູກຄ້າທີ່ຄົ້ນຫາ')
          else
            ...filteredCustomers.map((u) {
              final custBookings = bookingProvider.bookingsForCustomer(u.id);
              DateTime? latestBookingAt;
              for (final b in custBookings) {
                if (latestBookingAt == null ||
                    b.createdAt.isAfter(latestBookingAt)) {
                  latestBookingAt = b.createdAt;
                }
              }
              final regAt = auth.registeredAtForUser(u.id);
              final isNew = auth.isNewlyRegisteredUser(u.id);
              final inactiveDays = auth.inactiveDaysForUser(
                u.id,
                latestBookingAt: latestBookingAt,
              );
              final isInactive5m =
                  inactiveDays >= AuthProvider.inactivityThresholdDays;
              final lastActiveStr = DateFormat('dd/MM/yyyy HH:mm')
                  .format(auth.lastActiveAtForUser(u.id));
              final regStr = regAt != null
                  ? DateFormat('dd/MM/yyyy • HH:mm:ss').format(regAt)
                  : 'ບັນຊີຫຼັກໃນລະບົບ';

              final completedUses =
                  bookingProvider.totalCompletedUsesForCustomer(u.id);
              final availablePts =
                  bookingProvider.availableLoyaltyPointsForCustomer(u.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: isInactive5m
                      ? const BorderSide(color: AppTheme.dangerColor, width: 1.5)
                      : isNew
                          ? const BorderSide(
                              color: Color(0xFF93C5FD),
                              width: 1.2,
                            )
                          : BorderSide.none,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showCustomerActivityModal(
                    context: context,
                    user: u,
                    auth: auth,
                    bookingProvider: bookingProvider,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            UserAvatar(
                              avatarUrl: u.avatarUrl,
                              fallbackText: u.name,
                              radius: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        u.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      if (isNew)
                                        _statusPill(
                                          '🆕 ສະໝັກໃໝ່',
                                          AppTheme.primaryColor,
                                        ),
                                      if (isInactive5m)
                                        _statusPill(
                                          '⚠️ ບໍ່ເຄື່ອນໄຫວ ${inactiveDays}d',
                                          AppTheme.dangerColor,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '📞 ${u.phone}${u.email.isNotEmpty ? " • ✉️ ${u.email}" : ""}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    '📍 ${u.address}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'ລົບບັນຊີລູກຄ້າ',
                              onPressed: () =>
                                  _confirmDeleteUser(context, auth, u),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppTheme.dangerColor,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            Text(
                              '📅 ສະໝັກ: $regStr',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            Text(
                              '🕒 ເຄື່ອນໄຫວຫຼ້າສຸດ: $lastActiveStr ($inactiveDays/150 ວັນ)',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '✅ ສຳເລັດ $completedUses ຄັ້ງ • 🎁 ຄະແນນ $availablePts/50 • 📋 ຈອງ ${custBookings.length} ຄັ້ງ',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _showCustomerActivityModal(
                                context: context,
                                user: u,
                                auth: auth,
                                bookingProvider: bookingProvider,
                              ),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              icon: const Icon(
                                Icons.manage_search_rounded,
                                size: 15,
                              ),
                              label: const Text(
                                'ເບິ່ງການເຄື່ອນໄຫວ',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 18),
        ],

        // =====================================================================
        // SECTION B: TECHNICIANS (ຊ່າງ / ຜູ້ໃຫ້ບໍລິການ)
        // =====================================================================
        if (_roleFilter != 'customer') ...[
          _sectionHeader(
            icon: Icons.engineering_rounded,
            color: AppTheme.primaryColor,
            title:
                '👷 ຂໍ້ມູນຊ່າງ & ຜູ້ໃຫ້ບໍລິການ (${filteredNewTechUsers.length + filteredDirectoryTechs.length} ຄົນ)',
            subtitle:
                'ລວມທັງຊ່າງທີ່ສະໝັກໃໝ່ຈາກໜ້າລັອກອິນ ແລະ ຊ່າງຫຼັກໃນລະບົບ • ແຕະເພື່ອກວດງານ',
          ),
          const SizedBox(height: 8),

          // B1. Newly Registered Technicians from Login/Register screen
          ...filteredNewTechUsers.map((u) {
            final regAt = auth.registeredAtForUser(u.id);
            final regStr = regAt != null
                ? DateFormat('dd/MM/yyyy • HH:mm:ss').format(regAt)
                : '-';
            final techJobs = bookingProvider.bookings
                .where((b) =>
                    b.technicianId == (u.technicianId ?? u.id) ||
                    b.technicianName == u.name)
                .toList();
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFF93C5FD), width: 1.4),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _showTechnicianActivityModal(
                  context: context,
                  name: u.name,
                  id: u.id,
                  phone: u.phone,
                  email: u.email,
                  address: u.address,
                  avatarUrl: u.avatarUrl,
                  registeredAt: regAt,
                  jobs: techJobs,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          UserAvatar(
                            avatarUrl: u.avatarUrl,
                            fallbackText: u.name,
                            fallbackIcon: Icons.engineering_rounded,
                            radius: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      u.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    _statusPill(
                                      '🆕 ຊ່າງສະໝັກໃໝ່',
                                      const Color(0xFF7C3AED),
                                    ),
                                  ],
                                ),
                                Text(
                                  '📞 ${u.phone} • ✉️ ${u.email}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  '📍 ${u.address}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'ລົບບັນຊີຊ່າງ',
                            onPressed: () =>
                                _confirmDeleteUser(context, auth, u),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppTheme.dangerColor,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '📅 ສະໝັກ: $regStr',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _showTechnicianActivityModal(
                              context: context,
                              name: u.name,
                              id: u.id,
                              phone: u.phone,
                              email: u.email,
                              address: u.address,
                              avatarUrl: u.avatarUrl,
                              registeredAt: regAt,
                              jobs: techJobs,
                            ),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(
                              Icons.manage_search_rounded,
                              size: 15,
                            ),
                            label: const Text(
                              'ເບິ່ງການເຄື່ອນໄຫວ',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          // B2. Directory Technicians (with Live Working Status + Availability Toggle)
          if (filteredDirectoryTechs.isEmpty && filteredNewTechUsers.isEmpty)
            _emptyBox('ບໍ່ພົບຂໍ້ມູນຊ່າງທີ່ຄົ້ນຫາ')
          else
            ...filteredDirectoryTechs.map((tech) {
              final techJobs = bookingProvider.bookings
                  .where((b) => b.technicianId == tech.id)
                  .toList();
              final isWorkingNow =
                  bookingProvider.isTechnicianWorkingNow(tech.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showTechnicianActivityModal(
                    context: context,
                    name: tech.name,
                    id: tech.id,
                    phone: tech.phone,
                    email: '',
                    address: '${tech.district}, ${tech.province}',
                    avatarUrl: tech.avatarUrl,
                    categoryLabel: tech.categoryNameLao,
                    totalStars: tech.totalStars,
                    reviewCount: tech.reviewCount,
                    jobs: techJobs,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            UserAvatar(
                              avatarUrl: tech.avatarUrl,
                              fallbackText: tech.name,
                              radius: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        tech.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      _statusPill(
                                        isWorkingNow
                                            ? '🟣 ກຳລັງດຳເນີນງານ'
                                            : tech.isAvailable
                                                ? '🟢 ພ້ອມຮັບງານ'
                                                : '🔴 ບໍ່ວ່າງ',
                                        isWorkingNow
                                            ? const Color(0xFF7C3AED)
                                            : tech.isAvailable
                                                ? AppTheme.successColor
                                                : AppTheme.dangerColor,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${tech.categoryNameLao} • 📞 ${tech.phone} • 📍 ${tech.district}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: tech.isAvailable,
                              onChanged: (_) => techProvider
                                  .toggleTechnicianAvailability(tech.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '★ ${tech.totalStars} ດາວ (${tech.reviewCount}) • 💰 ເລີ່ມ ${AppTheme.formatKip(tech.startingPriceKip)} • 📋 ງານ ${techJobs.length}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _showTechnicianActivityModal(
                                context: context,
                                name: tech.name,
                                id: tech.id,
                                phone: tech.phone,
                                email: '',
                                address: '${tech.district}, ${tech.province}',
                                avatarUrl: tech.avatarUrl,
                                categoryLabel: tech.categoryNameLao,
                                totalStars: tech.totalStars,
                                reviewCount: tech.reviewCount,
                                jobs: techJobs,
                              ),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              icon: const Icon(
                                Icons.manage_search_rounded,
                                size: 15,
                              ),
                              label: const Text(
                                'ເບິ່ງການເຄື່ອນໄຫວ',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ],
    );
  }

  Widget _bannerPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _filterChip(String key, String label) {
    final selected = _roleFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        selected: selected,
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppTheme.textPrimary,
          ),
        ),
        selectedColor: AppTheme.primaryColor,
        onSelected: (_) => setState(() => _roleFilter = key),
      ),
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTechnicianApplicationsSection(
    BuildContext context,
    AuthProvider auth,
    TechnicianProvider techProvider,
  ) {
    final apps = auth.technicianApplications;
    final pendingCount = auth.pendingTechnicianApplications.length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pendingCount > 0
            ? const Color(0xFFFFFBEB)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: pendingCount > 0
              ? const Color(0xFFFCD34D)
              : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.engineering_rounded,
                color: pendingCount > 0
                    ? const Color(0xFFD97706)
                    : AppTheme.primaryColor,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ຄຳຂໍສະໝັກເປັນຊ່າງ (${apps.length})',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (pendingCount > 0)
                _statusPill('ລໍຖ້າອະນຸມັດ $pendingCount', AppTheme.warningColor),
            ],
          ),
          const SizedBox(height: 10),
          ...apps.map((app) {
            final appId = (app['id'] ?? '').toString();
            final status = (app['status'] ?? 'pending').toString();
            final code = (app['approval_code'] ?? '').toString();
            final isPending = status == 'pending';
            final isApproved = status == 'approved';

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        UserAvatar(
                          avatarUrl: (app['avatar_url'] ?? '').toString(),
                          fallbackText: (app['name'] ?? 'ຊ').toString(),
                          radius: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (app['name'] ?? '').toString(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${app['category_name_lao'] ?? ''} • ${app['phone'] ?? ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              Text(
                                '${app['district'] ?? ''}, ${app['province'] ?? ''} • ເລີ່ມຕົ້ນ ${AppTheme.formatKip(int.tryParse(app['starting_price_kip']?.toString() ?? '150000') ?? 150000)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _statusPill(
                          isApproved
                              ? 'ອະນຸມັດແລ້ວ'
                              : isPending
                                  ? 'ລໍຖ້າອະນຸມັດ'
                                  : 'ປະຕິເສດ',
                          isApproved
                              ? AppTheme.successColor
                              : isPending
                                  ? AppTheme.warningColor
                                  : AppTheme.dangerColor,
                        ),
                      ],
                    ),
                    if (isApproved && code.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.key_rounded,
                              size: 16,
                              color: AppTheme.successColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'ລະຫັດສຳລັບຊ່າງ: $code',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.successColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (isPending) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              await auth.rejectTechnicianApplication(
                                appId,
                                adminName: auth.currentUser?.name ?? 'Admin',
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.dangerColor,
                              side: const BorderSide(
                                color: AppTheme.dangerColor,
                              ),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 16),
                            label: const Text('ປະຕິເສດ'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final rawSkills = app['skills'];
                              final skillsList = rawSkills is List
                                  ? rawSkills.map((e) => e.toString()).toList()
                                  : <String>[
                                      (app['category_name_lao'] ?? '').toString(),
                                    ];
                              final createdTech =
                                  await techProvider.registerTechnician(
                                name: (app['name'] ?? '').toString(),
                                phone: (app['phone'] ?? '').toString(),
                                categoryId:
                                    (app['category_id'] ?? 'cat_weld')
                                        .toString(),
                                categoryNameLao:
                                    (app['category_name_lao'] ?? '').toString(),
                                skills: skillsList,
                                startingPriceKip: int.tryParse(
                                        app['starting_price_kip']?.toString() ??
                                            '150000') ??
                                    150000,
                                district: (app['district'] ?? '').toString(),
                                province: (app['province'] ?? '').toString(),
                                bioLao: (app['bio_lao'] ?? '').toString(),
                                experienceYears: int.tryParse(
                                        app['experience_years']?.toString() ??
                                            '3') ??
                                    3,
                                avatarUrl:
                                    (app['avatar_url'] ?? '').toString(),
                              );

                              final issuedCode =
                                  await auth.approveTechnicianApplication(
                                appId,
                                adminName: auth.currentUser?.name ?? 'Admin',
                                assignedTechnicianId: createdTech.id,
                              );

                              if (!context.mounted || issuedCode == null) {
                                return;
                              }
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Row(
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        color: AppTheme.successColor,
                                      ),
                                      SizedBox(width: 8),
                                      Text('ອະນຸມັດຮັບຊ່າງສຳເລັດ!'),
                                    ],
                                  ),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'ລະຫັດສຳລັບຊ່າງ "${app['name']}" ແມ່ນ:',
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryColor
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Text(
                                          issuedCode,
                                          style: const TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 6,
                                            color: AppTheme.primaryColor,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      const Text(
                                        'ຊ່າງສາມາດນຳລະຫັດ 6 ຕົວເລກນີ້ໄປປ້ອນເພື່ອເຂົ້າສູ່ໜ້າຊ່າງໄດ້ທັນທີ.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    ElevatedButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: const Text('ຕົກລົງ'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.successColor,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.check_circle_rounded,
                                size: 16),
                            label: const Text('ກົດຮັບເປັນຊ່າງ (ອອກລະຫັດ)'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _statusPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _emptyBox(String msg) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Center(
        child: Text(
          msg,
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
