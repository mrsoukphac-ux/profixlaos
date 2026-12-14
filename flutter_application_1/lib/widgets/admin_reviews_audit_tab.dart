import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/booking_model.dart';
import '../models/technician_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/technician_provider.dart';

class _AdminReviewEntry {
  final String technicianId;
  final String technicianName;
  final String categoryNameLao;
  final String customerName;
  final String customerPhone;
  final String serviceAddress;
  final String bookingId;
  final String jobTitle;
  final double rating;
  final String comment;
  final String dateText;

  const _AdminReviewEntry({
    required this.technicianId,
    required this.technicianName,
    required this.categoryNameLao,
    required this.customerName,
    required this.customerPhone,
    required this.serviceAddress,
    required this.bookingId,
    required this.jobTitle,
    required this.rating,
    required this.comment,
    required this.dateText,
  });
}

/// Admin Tab: Platform-wide Permanent Technician Stars & Detailed Customer Reviews Audit
/// Supports switchable Row View (`ແບບແຖວ`) and Analytics Dashboard View (`ແບບແດັສບອດ`)
class AdminReviewsAuditTab extends StatefulWidget {
  const AdminReviewsAuditTab({super.key});

  @override
  State<AdminReviewsAuditTab> createState() => _AdminReviewsAuditTabState();
}

class _AdminReviewsAuditTabState extends State<AdminReviewsAuditTab> {
  bool _isDashboardView = true; // Admin defaults to Dashboard view, toggleable to Row list
  int _starFilter = 0; // 0 = All, 1..5 = exact star filter

  List<_AdminReviewEntry> _collectAllReviews(
    List<TechnicianModel> technicians,
    List<BookingModel> bookings,
  ) {
    final List<_AdminReviewEntry> entries = [];
    final seenKeys = <String>{};

    // 1. Collect from Technician permanent persisted reviews (profix_permanent_tech_stars_v1)
    for (final tech in technicians) {
      for (final rev in tech.reviews) {
        final key =
            '${tech.id}|${rev.bookingId}|${rev.customerName}|${rev.rating}|${rev.dateText}';
        if (seenKeys.add(key)) {
          entries.add(
            _AdminReviewEntry(
              technicianId: tech.id,
              technicianName: tech.name,
              categoryNameLao: tech.categoryNameLao,
              customerName: rev.customerName,
              customerPhone: rev.customerPhone,
              serviceAddress: rev.serviceAddress,
              bookingId: rev.bookingId,
              jobTitle: rev.serviceTitle,
              rating: rev.rating,
              comment: rev.comment,
              dateText: rev.dateText,
            ),
          );
        }
      }
    }

    // 2. Also ensure any rated booking not yet matched is visible to Admin
    for (final b in bookings) {
      if (b.customerRating != null) {
        final alreadyListed = entries.any(
          (e) =>
              e.bookingId.isNotEmpty &&
              e.bookingId.toLowerCase() == b.id.toLowerCase(),
        );
        if (!alreadyListed) {
          entries.add(
            _AdminReviewEntry(
              technicianId: b.technicianId,
              technicianName: b.technicianName,
              categoryNameLao: b.categoryNameLao,
              customerName: b.customerName,
              customerPhone: b.customerPhone,
              serviceAddress: b.serviceAddress,
              bookingId: b.id,
              jobTitle: b.problemDescription,
              rating: b.customerRating!,
              comment: b.customerReview ?? '',
              dateText: b.ratedAt != null
                  ? DateFormat('dd/MM/yyyy').format(b.ratedAt!)
                  : DateFormat('dd/MM/yyyy').format(b.scheduledDate),
            ),
          );
        }
      }
    }

    return entries;
  }

  void _showAuditDetailModal(
    BuildContext context,
    _AdminReviewEntry entry,
    AppLanguage lang,
  ) {
    final stars = entry.rating.round().clamp(1, 5);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const CircleAvatar(
              radius: 19,
              backgroundColor: Color(0xFFFFFBEB),
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFFF59E0B),
                size: 22,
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
                      lo: 'ລາຍລະອຽດການໃຫ້ດາວ (ກວດສອບໂດຍ Admin)',
                      th: 'รายละเอียดการให้ดาว (ตรวจสอบโดย Admin)',
                      en: 'Customer Rating Audit Detail',
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    entry.dateText,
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
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stars banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFCD34D)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < stars
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: const Color(0xFFF59E0B),
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$stars / 5 ${AppStrings.tr(lang, lo: 'ດາວ', th: 'ดาว', en: 'Stars')}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _modalInfoRow(
                  Icons.person_rounded,
                  AppStrings.tr(lang, lo: 'ຊື່ລູກຄ້າ', th: 'ชื่อลูกค้า', en: 'Customer'),
                  AppStrings.personName(lang, entry.customerName),
                ),
                if (entry.customerPhone.trim().isNotEmpty)
                  _modalInfoRow(
                    Icons.phone_rounded,
                    AppStrings.tr(lang, lo: 'ເບີໂທລູກຄ້າ', th: 'เบอร์โทรลูกค้า', en: 'Phone'),
                    entry.customerPhone,
                  ),
                _modalInfoRow(
                  Icons.engineering_rounded,
                  AppStrings.tr(lang, lo: 'ຊ່າງທີ່ໄດ້ຮັບດາວ', th: 'ช่างที่ได้รับดาว', en: 'Technician'),
                  '${AppStrings.personName(lang, entry.technicianName)} (${AppStrings.categoryName(lang, entry.categoryNameLao)})',
                ),
                if (entry.bookingId.trim().isNotEmpty)
                  _modalInfoRow(
                    Icons.confirmation_number_outlined,
                    AppStrings.tr(lang, lo: 'ລະຫັດການຈອງ', th: 'รหัสการจอง', en: 'Booking ID'),
                    '#${entry.bookingId}',
                  ),
                if (entry.serviceAddress.trim().isNotEmpty)
                  _modalInfoRow(
                    Icons.location_on_outlined,
                    AppStrings.tr(lang, lo: 'ສະຖານທີ່', th: 'สถานที่', en: 'Location'),
                    AppStrings.locationName(lang, entry.serviceAddress),
                  ),
                if (entry.jobTitle.trim().isNotEmpty)
                  _modalInfoRow(
                    Icons.build_circle_outlined,
                    AppStrings.tr(lang, lo: 'ໜ້າງານ', th: 'งานที่ซ่อม', en: 'Job'),
                    entry.jobTitle,
                  ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ຄຳຄິດເຫັນ / ຈຸດເດັ່ນຈາກລູກຄ້າ:',
                          th: 'ความคิดเห็นจากลูกค้า:',
                          en: 'Customer Comment:',
                        ),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.comment.trim().isEmpty
                            ? AppStrings.tr(
                                lang,
                                lo: '(ລູກຄ້າໃຫ້ຄະແນນດາວໂດຍບໍ່ໄດ້ຂຽນຂໍ້ຄວາມເພີ່ມເຕີມ)',
                                th: '(ลูกค้าให้คะแนนดาวโดยไม่ได้เขียนข้อความเพิ่มเติม)',
                                en: '(Star rating submitted without written comment)',
                              )
                            : entry.comment,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppStrings.tr(lang, lo: 'ປິດ', th: 'ปิด', en: 'Close')),
          ),
        ],
      ),
    );
  }

  Widget _modalInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 8),
          SizedBox(
            width: 104,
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
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final techProvider = context.watch<TechnicianProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    final techs = List<TechnicianModel>.from(techProvider.technicians)
      ..sort((a, b) {
        final cmp = b.totalStars.compareTo(a.totalStars);
        if (cmp != 0) return cmp;
        return b.reviewCount.compareTo(a.reviewCount);
      });

    final totalPlatformStars =
        techs.fold<int>(0, (sum, t) => sum + t.totalStars);
    final totalPlatformReviews =
        techs.fold<int>(0, (sum, t) => sum + t.reviewCount);
    final avgPlatformRating = totalPlatformReviews > 0
        ? totalPlatformStars / totalPlatformReviews
        : 0.0;
    final unratedCompletedCount = bookingProvider.bookings
        .where((b) => b.needsCustomerRating)
        .length;

    final allReviews = _collectAllReviews(techs, bookingProvider.bookings);
    final filteredReviews = _starFilter == 0
        ? allReviews
        : allReviews.where((r) => r.rating.round() == _starFilter).toList();

    // Star distribution 5 -> 1
    final Map<int, int> starDist = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in allReviews) {
      final s = r.rating.round().clamp(1, 5);
      starDist[s] = (starDist[s] ?? 0) + 1;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Top Header + Mode Switcher (Row View vs Dashboard View)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF1E40AF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 19,
                    backgroundColor: Color(0xFFFEF3C7),
                    child: Icon(
                      Icons.star_rounded,
                      color: Color(0xFFD97706),
                      size: 22,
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
                            lo: 'ສູນກວດສອບດາວສະສົມຊ່າງ & ຣີວິວລູກຄ້າ',
                            th: 'ศูนย์ตรวจสอบดาวสะสมช่าง & รีวิวลูกค้า',
                            en: 'Technician Stars & Customer Reviews Audit',
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ບັນທຶກຖາວອນຈາກ 0 ດາວ • ກວດສອບໄດ້ທັງແບບແຖວ ແລະ ແບບແດັສບອດ',
                            th: 'บันทึกถาวรจาก 0 ดาว • ตรวจสอบได้ทั้งแบบแถวและแดชบอร์ด',
                            en: 'Permanent 0-start star ledger • Switchable Row & Dashboard view',
                          ),
                          style: const TextStyle(
                            color: Color(0xFFDBEAFE),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _bannerStatPill(
                      '★ $totalPlatformStars ${AppStrings.tr(lang, lo: 'ດາວ', th: 'ดาว', en: 'Stars')}',
                      AppStrings.tr(lang, lo: 'ດາວສະສົມທັງລະບົບ', th: 'ดาวสะสมทั้งระบบ', en: 'Total Stars'),
                      const Color(0xFFFEF3C7),
                      const Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _bannerStatPill(
                      '${allReviews.length} ${AppStrings.tr(lang, lo: 'ຄັ້ງ', th: 'ครั้ง', en: 'Reviews')}',
                      AppStrings.tr(
                        lang,
                        lo: 'ສະເລ່ຍ ${avgPlatformRating.toStringAsFixed(1)}/5 ★',
                        th: 'เฉลี่ย ${avgPlatformRating.toStringAsFixed(1)}/5 ★',
                        en: 'Avg ${avgPlatformRating.toStringAsFixed(1)}/5 ★',
                      ),
                      const Color(0xFFDBEAFE),
                      const Color(0xFF1D4ED8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _bannerStatPill(
                      '$unratedCompletedCount ${AppStrings.tr(lang, lo: 'ງານ', th: 'งาน', en: 'Jobs')}',
                      AppStrings.tr(lang, lo: 'ລໍຖ້າລູກຄ້າໃຫ້ດາວ', th: 'รอลูกค้าให้ดาว', en: 'Pending Rating'),
                      const Color(0xFFFFEDD5),
                      const Color(0xFFC2410C),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Section 1: Technician Permanent Cumulative Star Leaderboard
        Row(
          children: [
            const Icon(
              Icons.leaderboard_rounded,
              size: 19,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ຕາຕະລາງຄະແນນດາວສະສົມຂອງຊ່າງແຕ່ລະຄົນ (ເລີ່ມຈາກ 0 ດາວ)',
                  th: 'ตารางคะแนนดาวสะสมของช่างแต่ละคน (เริ่มจาก 0 ดาว)',
                  en: 'Technician Permanent Star Ledger (0-Start Cumulative)',
                ),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: techs.asMap().entries.map((item) {
              final rank = item.key + 1;
              final tech = item.value;
              final hasStars = tech.totalStars > 0;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: item.key == techs.length - 1
                          ? Colors.transparent
                          : const Color(0xFFF1F5F9),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: hasStars
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#$rank',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: hasStars
                              ? const Color(0xFFB45309)
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.personName(lang, tech.name),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            '${AppStrings.categoryName(lang, tech.categoryNameLao)} • ${tech.phone} • ${tech.reviewCount} ${AppStrings.tr(lang, lo: 'ຣີວິວ', th: 'รีวิว', en: 'reviews')}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: hasStars
                            ? const Color(0xFFFFFBEB)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: hasStars
                              ? const Color(0xFFFCD34D)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: hasStars
                                ? const Color(0xFFF59E0B)
                                : Colors.grey.shade400,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${tech.totalStars} ${AppStrings.tr(lang, lo: 'ດາວ', th: 'ดาว', en: 'Stars')}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: hasStars
                                  ? const Color(0xFFB45309)
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),

        // Section 2: Detailed Customer Ratings (Switchable Row / Dashboard View + Star Filter)
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              AppStrings.tr(
                lang,
                lo: 'ລາຍການໃຫ້ດາວລະອຽດຈາກລູກຄ້າ (${filteredReviews.length})',
                th: 'รายการให้ดาวละเอียดจากลูกค้า (${filteredReviews.length})',
                en: 'Detailed Customer Ratings (${filteredReviews.length})',
              ),
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            // Toggle between Row View & Dashboard View
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _viewSwitchButton(
                    icon: Icons.view_list_rounded,
                    label: AppStrings.tr(lang, lo: 'ແບບແຖວ', th: 'แบบแถว', en: 'Rows'),
                    selected: !_isDashboardView,
                    onTap: () => setState(() => _isDashboardView = false),
                  ),
                  _viewSwitchButton(
                    icon: Icons.dashboard_rounded,
                    label: AppStrings.tr(lang, lo: 'ແບບແດັສບອດ', th: 'แดชบอร์ด', en: 'Dashboard'),
                    selected: _isDashboardView,
                    onTap: () => setState(() => _isDashboardView = true),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Star Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [0, 5, 4, 3, 2, 1].map((star) {
              final selected = _starFilter == star;
              final count = star == 0 ? allReviews.length : (starDist[star] ?? 0);
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  selected: selected,
                  label: Text(
                    star == 0
                        ? '${AppStrings.tr(lang, lo: 'ທັງໝົດ', th: 'ทั้งหมด', en: 'All')} ($count)'
                        : '$star ★ ($count)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                  selectedColor: AppTheme.primaryColor,
                  onSelected: (_) => setState(() => _starFilter = star),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        // Dashboard 5-Star Distribution Bar Chart (when Dashboard View is active)
        if (_isDashboardView) ...[
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: '📊 ສະຖິຕິການກະຈາຍຄະແນນດາວທັງໝົດ (1–5 ດາວ)',
                      th: '📊 สถิติการกระจายคะแนนดาวทั้งหมด (1–5 ดาว)',
                      en: '📊 Platform 1–5 Star Distribution',
                    ),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...[5, 4, 3, 2, 1].map((s) {
                    final cnt = starDist[s] ?? 0;
                    final ratio =
                        allReviews.isEmpty ? 0.0 : cnt / allReviews.length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 44,
                            child: Text(
                              '$s ★',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 10,
                                backgroundColor: const Color(0xFFF1F5F9),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFFF59E0B),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 64,
                            child: Text(
                              '$cnt (${(ratio * 100).round()}%)',
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textSecondary,
                              ),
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
        ],

        // Empty State or Review Cards (Row vs Dashboard Grid)
        if (filteredReviews.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  size: 40,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ຍັງບໍ່ມີລາຍການໃຫ້ດາວໃນໝວດນີ້ — ເມື່ອລູກຄ້າໃຫ້ດາວຊ່າງຈະປະກົດໃຫ້ Admin ກວດສອບທັນທີ',
                    th: 'ยังไม่มีรายการให้ดาวในหมวดนี้ — เมื่อลูกค้าให้ดาวช่างจะแสดงให้ Admin ตรวจสอบทันที',
                    en: 'No ratings in this filter yet — customer star ratings appear here live.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else if (!_isDashboardView)
          // Row List View (ແບບແຖວ) with compact customer & technician icons
          ...filteredReviews.map(
            (entry) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _showAuditDetailModal(context, entry, lang),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.person_rounded,
                            size: 16,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              AppStrings.personName(lang, entry.customerName),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFFFCD34D)),
                            ),
                            child: Text(
                              '★ ${entry.rating.round()}/5 • ${entry.dateText}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _tinyIconTag(
                            Icons.engineering_rounded,
                            AppStrings.personName(lang, entry.technicianName),
                          ),
                          if (entry.bookingId.isNotEmpty)
                            _tinyIconTag(
                              Icons.confirmation_number_outlined,
                              '#${entry.bookingId}',
                            ),
                          if (entry.customerPhone.isNotEmpty)
                            _tinyIconTag(
                              Icons.phone_outlined,
                              entry.customerPhone,
                            ),
                          if (entry.serviceAddress.isNotEmpty)
                            _tinyIconTag(
                              Icons.location_on_outlined,
                              AppStrings.locationName(lang, entry.serviceAddress),
                            ),
                        ],
                      ),
                      if (entry.comment.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '“${entry.comment}”',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          // Dashboard Card Grid View (ແບບແດັສບອດ)
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 700 ? 2 : 1;
              const gap = 10.0;
              final itemW = (constraints.maxWidth - (gap * (cols - 1))) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: filteredReviews.map((entry) {
                  final stars = entry.rating.round().clamp(1, 5);
                  return SizedBox(
                    width: itemW,
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _showAuditDetailModal(context, entry, lang),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 17,
                                    backgroundColor: const Color(0xFFEFF6FF),
                                    child: Text(
                                      entry.customerName.trim().isNotEmpty
                                          ? entry.customerName
                                              .trim()
                                              .characters
                                              .first
                                          : 'U',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppStrings.personName(
                                            lang,
                                            entry.customerName,
                                          ),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        Text(
                                          '➔ ${AppStrings.personName(lang, entry.technicianName)}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppTheme.primaryColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    entry.dateText,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  ...List.generate(
                                    5,
                                    (i) => Icon(
                                      i < stars
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      size: 16,
                                      color: const Color(0xFFF59E0B),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$stars/5',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (entry.bookingId.isNotEmpty)
                                    Text(
                                      '#${entry.bookingId}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                              if (entry.comment.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  entry.comment,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 10,
                                runSpacing: 4,
                                children: [
                                  if (entry.customerPhone.isNotEmpty)
                                    _tinyIconTag(
                                      Icons.phone_outlined,
                                      entry.customerPhone,
                                    ),
                                  if (entry.serviceAddress.isNotEmpty)
                                    _tinyIconTag(
                                      Icons.location_on_outlined,
                                      AppStrings.locationName(
                                        lang,
                                        entry.serviceAddress,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }

  Widget _bannerStatPill(
    String value,
    String label,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: textColor.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewSwitchButton({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.white : AppTheme.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tinyIconTag(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
