import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/technician_provider.dart';
import '../../widgets/admin_audit_history_tab.dart';
import '../../widgets/admin_loyalty_rewards_tab.dart';
import '../../widgets/admin_reviews_audit_tab.dart';
import '../../widgets/admin_users_directory_tab.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/top_account_logout_bar.dart';
import '../../widgets/work_site_photo_picker.dart';

class _AdminActivityEvent {
  final DateTime timestamp;
  final IconData icon;
  final Color color;
  final String badge;
  final String title;
  final String subtitle;

  const _AdminActivityEvent({
    required this.timestamp,
    required this.icon,
    required this.color,
    required this.badge,
    required this.title,
    required this.subtitle,
  });
}

/// Admin Management & Live System Activity Control Center (ຜູ້ດູແລລະບົບ - Admin)
/// Monitors every feature across ProfixLaos:
/// 1. Overview KPIs, Live System Activity Feed & Bookings / Phone Work-Site Photos / Payments Audit
/// 2. Permanent Technician Cumulative Stars (0-start) & Detailed Customer Reviews Audit (Row + Dashboard)
/// 3. Customer Loyalty Accumulation (10–100 uses) & Company Gift Voucher Pickup Verification
/// 4. Manage Service Categories
/// 5. Manage Technicians & Inspect All Registered Accounts
class AdminDashboardScreen extends StatefulWidget {
  final int initialTabIndex;

  const AdminDashboardScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _bookingFilter = 'all';
  bool _showAllActivity = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 6,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 5),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthProvider>().syncAllWithCloud();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddCategoryDialog(BuildContext context) {
    final nameLaoCtrl = TextEditingController();
    final nameEnCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedIcon = 'cleaning';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('ເພີ່ມໝວດໝູ່ບໍລິການໃໝ່'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameLaoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ຊື່ໝວດໝູ່ (ພາສາລາວ)',
                    hintText: 'ເຊັ່ນ: ອະນາໄມສວນ / ຕັດຫຍ້າ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameEnCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ຊື່ໝວດໝູ່ (ພາສາອັງກິດ)',
                    hintText: 'ເຊັ່ນ: Garden Cleaning',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'ຄຳອະທິບາຍບໍລິການ',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedIcon,
                  decoration: const InputDecoration(labelText: 'ໄອຄອນໝວດໝູ່'),
                  items: const [
                    DropdownMenuItem(
                      value: 'cleaning',
                      child: Text('ອະນາໄມ / ທຳຄວາມສະອາດ'),
                    ),
                    DropdownMenuItem(
                      value: 'general',
                      child: Text('ສ້ອມແປງທົ່ວໄປ'),
                    ),
                    DropdownMenuItem(
                      value: 'electrical',
                      child: Text('ໄຟຟ້າ'),
                    ),
                    DropdownMenuItem(
                      value: 'plumbing',
                      child: Text('ປະປາ'),
                    ),
                    DropdownMenuItem(
                      value: 'ac',
                      child: Text('ແອ'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedIcon = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('ຍົກເລີກ'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameLaoCtrl.text.trim().isEmpty) return;
                await context.read<TechnicianProvider>().addNewCategory(
                      nameLao: nameLaoCtrl.text.trim(),
                      nameEn: nameEnCtrl.text.trim().isEmpty
                          ? 'Service'
                          : nameEnCtrl.text.trim(),
                      descriptionLao: descCtrl.text.trim(),
                      iconName: selectedIcon,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('ບັນທຶກໝວດໝູ່'),
            ),
          ],
        ),
      ),
    );
  }

  List<_AdminActivityEvent> _buildLiveActivityFeed({
    required BookingProvider bookingProvider,
    required AuthProvider auth,
    required AppLanguage lang,
  }) {
    final events = <_AdminActivityEvent>[];

    String customerNameById(String customerId) {
      for (final u in auth.allUsers) {
        if (u.id == customerId) {
          return AppStrings.personName(lang, u.name);
        }
      }
      for (final b in bookingProvider.bookings) {
        if (b.customerId == customerId) {
          return AppStrings.personName(lang, b.customerName);
        }
      }
      return customerId;
    }

    // 1. Company Gift Redemptions
    for (final v in bookingProvider.allRedeemedVouchers) {
      final giftTitle = AppStrings.tr(
        lang,
        lo: v.giftTitleLo,
        th: v.giftTitleTh,
        en: v.giftTitleEn,
      );
      events.add(
        _AdminActivityEvent(
          timestamp: v.redeemedAt,
          icon: Icons.card_giftcard_rounded,
          color: const Color(0xFFD97706),
          badge: v.isHandedOver
              ? AppStrings.tr(lang, lo: 'ມອບຂອງລາງວັນແລ້ວ', th: 'มอบแล้ว', en: 'Handed Over')
              : AppStrings.tr(lang, lo: 'ແລກຂອງລາງວັນໃໝ່', th: 'แลกของรางวัลใหม่', en: 'Gift Redeemed'),
          title: '${customerNameById(v.customerId)} ແລກ $giftTitle (${v.pointsUsed} ຄະແນນ)',
          subtitle: 'ລະຫັດບັດ ${v.voucherCode} • ${v.isHandedOver ? '✅ ມອບຢູ່ບໍລິສັດແລ້ວ' : '⏳ ລໍຖ້າມາຮັບຢູ່ບໍລິສັດ ProfixLaos'}',
        ),
      );
    }

    // 2. Bookings, Work-Site Photos, Payments, Completions & Customer Ratings
    for (final b in bookingProvider.bookings) {
      final custName = AppStrings.personName(lang, b.customerName);
      final techName = AppStrings.personName(lang, b.technicianName);
      final catName = AppStrings.categoryName(lang, b.categoryNameLao);

      // Customer star rating event
      if (b.customerRating != null) {
        final stars = b.customerRating!.round().clamp(1, 5);
        events.add(
          _AdminActivityEvent(
            timestamp: b.ratedAt ?? b.createdAt,
            icon: Icons.star_rounded,
            color: const Color(0xFFF59E0B),
            badge: 'ໃຫ້ $stars ★',
            title: '$custName ໃຫ້ $stars/5 ດາວ ➔ $techName',
            subtitle:
                '#${b.id} • ${b.customerReview != null && b.customerReview!.trim().isNotEmpty ? b.customerReview!.trim() : 'ບັນທຶກດາວສະສົມຖາວອນແລ້ວ'}',
          ),
        );
      }

      // Payment confirmed event
      if (b.paymentStatus == PaymentStatus.paid) {
        events.add(
          _AdminActivityEvent(
            timestamp: b.paidAt ?? b.createdAt,
            icon: Icons.payments_rounded,
            color: AppTheme.successColor,
            badge: 'ຊຳລະເງິນແລ້ວ',
            title:
                '$custName ຊຳລະ ${AppTheme.formatKip(b.estimatedPriceKip)} (#${b.id})',
            subtitle:
                'ຊ່ອງທາງ: ${b.paymentMethod.shortLaoLabel} • ຊ່າງ: $techName',
          ),
        );
      }

      // Completed job event (+1 loyalty point)
      if (b.status == BookingStatus.completed) {
        events.add(
          _AdminActivityEvent(
            timestamp: b.paidAt ?? b.scheduledDate,
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF059669),
            badge: '+1 ສະສົມ',
            title: '$techName ສຳເລັດງານ #$catName (#${b.id})',
            subtitle:
                'ເພີ່ມ +1 ຄະແນນສະສົມໃຫ້ $custName • ${b.customerRating != null ? 'ໃຫ້ດາວແລ້ວ (${b.customerRating!.round()}★)' : '🔔 ແຈ້ງເຕືອນໃຫ້ລູກຄ້າໃຫ້ດາວແລ້ວ'}',
          ),
        );
      }

      // Booking created (+ work-site photos from customer phone)
      events.add(
        _AdminActivityEvent(
          timestamp: b.createdAt,
          icon: b.attachmentUrls.isNotEmpty
              ? Icons.photo_camera_rounded
              : Icons.calendar_month_rounded,
          color: AppTheme.primaryColor,
          badge: b.attachmentUrls.isNotEmpty
              ? '📷 ${b.attachmentUrls.length} ຮູບ'
              : b.status.laoLabel,
          title: '$custName ຈອງ $techName ($catName • #${b.id})',
          subtitle:
              '${b.problemDescription} • ${AppStrings.locationName(lang, b.serviceAddress)}',
        ),
      );
    }

    events.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return events;
  }

  List<BookingModel> _applyBookingFilter(List<BookingModel> all) {
    switch (_bookingFilter) {
      case 'pending':
        return all.where((b) => b.status == BookingStatus.pending).toList();
      case 'active':
        return all.where((b) => b.status.isActiveJob).toList();
      case 'completed':
        return all.where((b) => b.status == BookingStatus.completed).toList();
      case 'photos':
        return all.where((b) => b.attachmentUrls.isNotEmpty).toList();
      case 'rated':
        return all.where((b) => b.customerRating != null).toList();
      case 'unpaid':
        return all.where((b) => b.paymentStatus == PaymentStatus.unpaid).toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = auth.language;
    final techProvider = context.watch<TechnicianProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    final allBookings = bookingProvider.bookings;
    final filteredBookings = _applyBookingFilter(allBookings);
    final paidCount =
        allBookings.where((b) => b.paymentStatus == PaymentStatus.paid).length;
    final totalCumulativeStars = techProvider.technicians
        .fold<int>(0, (sum, t) => sum + t.totalStars);
    final totalReviewsCount = techProvider.technicians
        .fold<int>(0, (sum, t) => sum + t.reviewCount);
    final pendingVouchersCount = bookingProvider.pendingPickupVouchersCount;
    final totalVouchersCount = bookingProvider.allRedeemedVouchers.length;

    final liveEvents = _buildLiveActivityFeed(
      bookingProvider: bookingProvider,
      auth: auth,
      lang: lang,
    );
    final visibleEvents =
        _showAllActivity ? liveEvents : liveEvents.take(6).toList();

    final isPhone = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: isPhone ? 48 : 130,
        leading: isPhone
            ? IconButton(
                tooltip: AppStrings.tr(lang, lo: 'ກັບໜ້າແລກ', th: 'กลับหน้าแรก', en: 'Home'),
                onPressed: () => auth.switchRole(UserRole.customer),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              )
            : Padding(
                padding: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
                child: TextButton.icon(
                  onPressed: () => auth.switchRole(UserRole.customer),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 17),
                  label: Text(
                    AppStrings.tr(lang, lo: 'ກັບໜ້າແລກ', th: 'กลับหน้าแรก', en: 'Home'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
        title: Text(
          AppStrings.tr(
            lang,
            lo: 'ຜູ້ດູແລລະບົບ (Admin)',
            th: 'ผู้ดูแลระบบ (Admin)',
            en: 'System Admin Control',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [
          TopAccountLogoutBar(showFunctionsHubButton: false),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
          tabs: [
            Tab(
              icon: const Icon(Icons.dashboard_rounded, size: 18),
              text: AppStrings.tr(
                lang,
                lo: 'ພາບລວມ & ການເຄື່ອນໄຫວ',
                th: 'ภาพรวม & ความเคลื่อนไหว',
                en: 'Overview & Activity',
              ),
            ),
            Tab(
              icon: const Icon(Icons.star_rounded, size: 18),
              text: AppStrings.tr(
                lang,
                lo: 'ດາວ & ຣີວິວ ($totalCumulativeStars★)',
                th: 'ดาว & รีวิว ($totalCumulativeStars★)',
                en: 'Stars & Reviews ($totalCumulativeStars★)',
              ),
            ),
            Tab(
              icon: Badge(
                isLabelVisible: pendingVouchersCount > 0,
                label: Text('$pendingVouchersCount'),
                child: const Icon(Icons.card_giftcard_rounded, size: 18),
              ),
              text: AppStrings.tr(
                lang,
                lo: 'ສະສົມ & ຂອງລາງວັນ',
                th: 'สะสม & ของรางวัล',
                en: 'Loyalty & Gifts',
              ),
            ),
            Tab(
              icon: const Icon(Icons.category_rounded, size: 18),
              text: AppStrings.tr(
                lang,
                lo: 'ໝວດໝູ່ (${techProvider.categories.length})',
                th: 'หมวดหมู่ (${techProvider.categories.length})',
                en: 'Categories (${techProvider.categories.length})',
              ),
            ),
            Tab(
              icon: Badge(
                isLabelVisible:
                    auth.pendingTechnicianApplications.isNotEmpty,
                label: Text('${auth.pendingTechnicianApplications.length}'),
                child: const Icon(Icons.people_alt_rounded, size: 18),
              ),
              text: AppStrings.tr(
                lang,
                lo: 'ຊ່າງ & ຜູ້ໃຊ້',
                th: 'ช่าง & ผู้ใช้',
                en: 'Techs & Users',
              ),
            ),
            Tab(
              icon: const Icon(Icons.history_edu_rounded, size: 18),
              text: AppStrings.tr(
                lang,
                lo: 'ປະຫວັດ & ກວດສອບ',
                th: 'ประวัติ & ตรวจสอบ',
                en: 'Audit & History',
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (auth.pendingTechnicianApplications.isNotEmpty)
            Material(
              color: const Color(0xFFFFFBEB),
              child: InkWell(
                onTap: () => _tabController.animateTo(4),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFFCD34D)),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        color: Color(0xFFD97706),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'ມີຄຳຂໍສະໝັກເປັນຊ່າງໃໝ່ ${auth.pendingTechnicianApplications.length} ລາຍການ ລໍຖ້າ Admin ອະນຸມັດ!',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                      const Text(
                        'ກົດເບິ່ງ & ອະນຸມັດ >',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: TabBarView(
        controller: _tabController,
        children: [
          // =================================================================
          // TAB 1: OVERVIEW KPIs + LIVE SYSTEM ACTIVITY + BOOKINGS/PHOTOS AUDIT
          // =================================================================
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Expanded 6-Card Executive KPI Grid
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280,
                  mainAxisExtent: 102,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                children: [
                  _AdminKpiCard(
                    title: 'ລາຍຮັບຊຳລະແລ້ວທັງໝົດ',
                    value: AppTheme.formatKip(
                      bookingProvider.totalPaidRevenueKip,
                    ),
                    subtitle: 'ຊຳລະແລ້ວ $paidCount ລາຍການ',
                    color: AppTheme.successColor,
                    icon: Icons.payments_rounded,
                  ),
                  _AdminKpiCard(
                    title: 'ລໍຖ້າຊຳລະເງິນ',
                    value: AppTheme.formatKip(
                      bookingProvider.totalPendingPaymentKip,
                    ),
                    subtitle: 'ຈາກລາຍການຈອງທັງໝົດ ${allBookings.length}',
                    color: AppTheme.warningColor,
                    icon: Icons.pending_actions_rounded,
                  ),
                  _AdminKpiCard(
                    title: 'ງານສຳເລັດ & ຮູບໜ້າງານ',
                    value: '${bookingProvider.totalCompletedBookingsCount} ງານ',
                    subtitle:
                        '📷 ແນບຮູບໜ້າງານ ${bookingProvider.totalBookingsWithPhotosCount} ຄິວ',
                    color: const Color(0xFF0284C7),
                    icon: Icons.photo_camera_rounded,
                  ),
                  _AdminKpiCard(
                    title: 'ດາວສະສົມຊ່າງທັງລະບົບ',
                    value: '★ $totalCumulativeStars ດາວ',
                    subtitle: 'ຈາກ $totalReviewsCount ຣີວິວ (ກົດເບິ່ງລະອຽດ)',
                    color: const Color(0xFFD97706),
                    icon: Icons.star_rounded,
                    onTap: () => _tabController.animateTo(1),
                  ),
                  _AdminKpiCard(
                    title: 'ບັດແລກຂອງລາງວັນບໍລິສັດ',
                    value: '$totalVouchersCount ບັດ',
                    subtitle: pendingVouchersCount > 0
                        ? '⏳ ລໍຖ້າມາຮັບ $pendingVouchersCount ບັດ (ກົດກວດ)'
                        : '🎁 ລະບົບສະສົມ 3–50 ຄັ້ງ (ກົດເບິ່ງ)',
                    color: const Color(0xFF7C3AED),
                    icon: Icons.card_giftcard_rounded,
                    onTap: () => _tabController.animateTo(2),
                  ),
                  _AdminKpiCard(
                    title: 'ຊ່າງ & ບັນຊີຜູ້ໃຊ້',
                    value:
                        '${techProvider.technicians.length} ຊ່າງ • ${auth.allUsers.length} ບັນຊີ',
                    subtitle: '${techProvider.categories.length} ໝວດໝູ່ບໍລິການ',
                    color: AppTheme.primaryColor,
                    icon: Icons.engineering_rounded,
                    onTap: () => _tabController.animateTo(4),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Live System Activity Feed (All Recent Movements)
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.timeline_rounded,
                              size: 19,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.tr(
                                    lang,
                                    lo: 'ການເຄື່ອນໄຫວຫຼ້າສຸດໃນລະບົບ (${liveEvents.length})',
                                    th: 'ความเคลื่อนไหวล่าสุดในระบบ (${liveEvents.length})',
                                    en: 'Live System Activity Feed (${liveEvents.length})',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  AppStrings.tr(
                                    lang,
                                    lo: 'ຕິດຕາມການຈອງ, ຮູບໜ້າງານ, ການຊຳລະ, ການໃຫ້ດາວຊ່າງ ແລະ ການແລກຂອງລາງວັນແບບ Real-time',
                                    th: 'ติดตามการจอง รูปหน้างาน ชำระเงิน ให้ดาว และแลกของรางวัลแบบ Real-time',
                                    en: 'Tracks bookings, photos, payments, star ratings & gift redemptions live',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textSecondary,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isPhone) ...[
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () => _tabController.animateTo(5),
                              icon: const Icon(
                                Icons.manage_search_rounded,
                                size: 16,
                              ),
                              label: Text(
                                AppStrings.tr(
                                  lang,
                                  lo: 'ກວດສອບຍ້ອນຫຼັງ',
                                  th: 'ตรวจสอบย้อนหลัง',
                                  en: 'History Audit',
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (liveEvents.length > 6)
                              TextButton(
                                onPressed: () => setState(
                                  () => _showAllActivity = !_showAllActivity,
                                ),
                                child: Text(
                                  _showAllActivity
                                      ? 'ຫຍໍ້ລົງ'
                                      : 'ເບິ່ງທັງໝົດ (${liveEvents.length})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                      if (isPhone) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _tabController.animateTo(5),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.primaryColor,
                                  side: BorderSide(
                                    color: AppTheme.primaryColor
                                        .withValues(alpha: 0.35),
                                  ),
                                  backgroundColor: const Color(0xFFF0F7FF),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.manage_search_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  AppStrings.tr(
                                    lang,
                                    lo: 'ກວດສອບຍ້ອນຫຼັງ',
                                    th: 'ตรวจสอบย้อนหลัง',
                                    en: 'History Audit',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            if (liveEvents.length > 6) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => setState(
                                    () => _showAllActivity = !_showAllActivity,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.textPrimary,
                                    side: const BorderSide(
                                      color: Color(0xFFCBD5E1),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    _showAllActivity
                                        ? 'ຫຍໍ້ລົງ'
                                        : 'ເບິ່ງທັງໝົດ (${liveEvents.length})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                      const Divider(height: 18),
                      ...visibleEvents.map((ev) {
                        final timeStr =
                            DateFormat('dd/MM/yyyy HH:mm').format(ev.timestamp);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: ev.color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  ev.icon,
                                  size: 17,
                                  color: ev.color,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                ev.color.withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            ev.badge,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: ev.color,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          timeStr,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      ev.title,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      ev.subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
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
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Filterable Bookings, Work-Site Photos & Payments Audit Section
              Text(
                AppStrings.tr(
                  lang,
                  lo: '📋 ກວດສອບຄິວການຈອງ, ຮູບໜ້າງານ, ດາວ & ການຊຳລະເງິນ (${filteredBookings.length})',
                  th: '📋 ตรวจสอบคิวการจอง รูปหน้างาน ดาว & การชำระเงิน (${filteredBookings.length})',
                  en: '📋 Bookings, Photos, Ratings & Payments Audit (${filteredBookings.length})',
                ),
                style:
                    const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _bookingFilterChip('all', 'ທັງໝົດ (${allBookings.length})'),
                    _bookingFilterChip(
                      'pending',
                      'ລໍຖ້າຕອບຮັບ (${allBookings.where((b) => b.status == BookingStatus.pending).length})',
                    ),
                    _bookingFilterChip(
                      'active',
                      'ກຳລັງເຮັດ (${allBookings.where((b) => b.status.isActiveJob).length})',
                    ),
                    _bookingFilterChip(
                      'completed',
                      'ສຳເລັດແລ້ວ (${bookingProvider.totalCompletedBookingsCount})',
                    ),
                    _bookingFilterChip(
                      'photos',
                      '📷 ມີຮູບໜ້າງານ (${bookingProvider.totalBookingsWithPhotosCount})',
                    ),
                    _bookingFilterChip(
                      'rated',
                      '⭐ ໃຫ້ດາວແລ້ວ (${bookingProvider.totalRatedBookingsCount})',
                    ),
                    _bookingFilterChip(
                      'unpaid',
                      '💰 ລໍຖ້າຊຳລະ (${allBookings.where((b) => b.paymentStatus == PaymentStatus.unpaid).length})',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (filteredBookings.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Center(
                    child: Text(
                      'ບໍ່ມີລາຍການໃນຕົວກອງນີ້',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              else
                ...filteredBookings.map(
                  (b) => _buildAdminBookingAuditCard(
                    context: context,
                    b: b,
                    bookingProvider: bookingProvider,
                    lang: lang,
                  ),
                ),
            ],
          ),

          // =================================================================
          // TAB 2: PERMANENT TECHNICIAN STARS & CUSTOMER REVIEWS AUDIT
          // =================================================================
          const AdminReviewsAuditTab(),

          // =================================================================
          // TAB 3: CUSTOMER LOYALTY POINTS (10-100) & COMPANY GIFT VOUCHERS
          // =================================================================
          const AdminLoyaltyRewardsTab(),

          // =================================================================
          // TAB 4: MANAGE SERVICE CATEGORIES
          // =================================================================
          Scaffold(
            body: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: techProvider.categories.length,
              itemBuilder: (context, index) {
                final cat = techProvider.categories[index];
                final techCount = techProvider.technicians
                    .where((t) => t.categoryId == cat.id)
                    .length;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cat.color.withValues(alpha: 0.14),
                      child: Icon(cat.iconData, color: cat.color),
                    ),
                    title: Text(
                      '${cat.nameLao} (${cat.nameEn})',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(cat.descriptionLao),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$techCount ຊ່າງ',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _showAddCategoryDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('ເພີ່ມໝວດໝູ່ບໍລິການ'),
            ),
          ),

          // =================================================================
          // TAB 5: UNIFIED CUSTOMERS & TECHNICIANS DIRECTORY (SEPARATED + LIVE SYNC)
          // =================================================================
          const AdminUsersDirectoryTab(),

          // =================================================================
          // TAB 6: PERMANENT CLOUD AUDIT LOGS & DATE/TIME HISTORICAL INSPECTION
          // =================================================================
          const AdminAuditHistoryTab(),
        ],
      ),
          ),
        ],
      ),
    );
  }

  Widget _bookingFilterChip(String key, String label) {
    final selected = _bookingFilter == key;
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
        onSelected: (_) => setState(() => _bookingFilter = key),
      ),
    );
  }

  Widget _buildAdminBookingAuditCard({
    required BuildContext context,
    required BookingModel b,
    required BookingProvider bookingProvider,
    required AppLanguage lang,
  }) {
    final dateText = DateFormat('dd/MM/yyyy').format(b.scheduledDate);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '#${b.id} • ${b.categoryNameLao}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                StatusBadge(status: b.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'ລູກຄ້າ: ${b.customerName} (${b.customerPhone})',
              style: const TextStyle(fontSize: 13),
            ),
            Text(
              'ຊ່າງ: ${b.technicianName} • ${AppTheme.formatKip(b.estimatedPriceKip)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '📅 $dateText (${b.scheduledTimeSlot}) • 📍 ${b.serviceAddress}',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                b.problemDescription,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),

            // Attached Work-Site Photos from Customer Phone (Tap to Zoom!)
            if (b.attachmentUrls.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.photo_library_rounded,
                    size: 15,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'ຮູບໜ້າງານທີ່ລູກຄ້າແນບຈາກໂທລະສັບ (${b.attachmentUrls.length} ຮູບ • ກົດເພື່ອຂະຫຍາຍ):',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: b.attachmentUrls.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) => WorkSitePhotoThumbnail(
                    imageUrl: b.attachmentUrls[idx],
                    width: 86,
                    height: 76,
                  ),
                ),
              ),
            ],

            // Customer Rating & Review Audit Strip
            if (b.customerRating != null) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFCD34D)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 17,
                      color: Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ລູກຄ້າໃຫ້ ${b.customerRating!.round()}/5 ດາວ${b.customerReview != null && b.customerReview!.trim().isNotEmpty ? ' • “${b.customerReview!.trim()}”' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (b.status == BookingStatus.completed) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFDBA74)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.notifications_active_rounded,
                      size: 16,
                      color: Color(0xFFEA580C),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ສຳເລັດງານແລ້ວ (+1 ສະສົມໃຫ້ລູກຄ້າ) • ກຳລັງແຈ້ງເຕືອນລໍຖ້າລູກຄ້າໃຫ້ດາວຊ່າງ',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC2410C),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const Divider(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'ການຊຳລະ: ${b.paymentStatus.laoLabel} (${b.paymentMethod.shortLaoLabel})',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: b.paymentStatus.color,
                    ),
                  ),
                ),
                if (b.paymentStatus == PaymentStatus.unpaid)
                  TextButton.icon(
                    onPressed: () => bookingProvider.payForBooking(
                      bookingId: b.id,
                      paymentMethod: b.paymentMethod,
                    ),
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                    ),
                    label: const Text(
                      'ຢືນຢັນຮັບເງິນແລ້ວ',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const _AdminKpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: color.withValues(alpha: 0.7),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
