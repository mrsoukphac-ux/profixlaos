import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/technician_model.dart';
import '../providers/auth_provider.dart';

/// Enhanced Customer Reviews & Ratings Section supporting 2 switchable views:
/// 1. Detailed Row List View (`ແບບແຖວ`) with small customer/phone/location/job icons
/// 2. Analytics Dashboard View (`ແບບແດັສບອດ`) with KPI cards, 5-star bar chart & customer grid
class CustomerReviewsSection extends StatefulWidget {
  final TechnicianModel technician;

  const CustomerReviewsSection({
    super.key,
    required this.technician,
  });

  @override
  State<CustomerReviewsSection> createState() => _CustomerReviewsSectionState();
}

class _CustomerReviewsSectionState extends State<CustomerReviewsSection> {
  bool _isDashboardView = false; // false = Row List (ແບບແຖວ), true = Dashboard (ແບບແດັສບອດ)

  void _showReviewDetailModal(
    BuildContext context,
    TechnicianReviewModel rev,
    AppLanguage lang,
  ) {
    final stars = rev.rating.round().clamp(1, 5);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFEFF6FF),
              child: Text(
                AppStrings.personName(lang, rev.customerName).trim().isNotEmpty
                    ? AppStrings.personName(lang, rev.customerName)
                        .trim()
                        .characters
                        .first
                    : 'U',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.personName(lang, rev.customerName),
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    rev.dateText,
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
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Star Rating Banner
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCD34D)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ...List.generate(
                      5,
                      (i) => Icon(
                        i < stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: const Color(0xFFF59E0B),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppStrings.formatStars(lang, stars),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Customer Detail Audit Rows
              _DetailAuditRow(
                icon: Icons.person_outline_rounded,
                label: AppStrings.tr(lang,
                    lo: 'ຊື່ລູກຄ້າ', th: 'ชื่อลูกค้า', en: 'Customer'),
                value: AppStrings.personName(lang, rev.customerName),
              ),
              if (rev.customerPhone.isNotEmpty)
                _DetailAuditRow(
                  icon: Icons.phone_outlined,
                  label: AppStrings.tr(lang,
                      lo: 'ເບີໂທລະສັບ', th: 'เบอร์โทร', en: 'Phone'),
                  value: rev.customerPhone,
                ),
              if (rev.bookingId.isNotEmpty)
                _DetailAuditRow(
                  icon: Icons.confirmation_number_outlined,
                  label: AppStrings.tr(lang,
                      lo: 'ລະຫັດຈອງ', th: 'รหัสจอง', en: 'Booking ID'),
                  value: '#${rev.bookingId}',
                ),
              if (rev.serviceTitle.isNotEmpty)
                _DetailAuditRow(
                  icon: Icons.build_outlined,
                  label: AppStrings.tr(lang,
                      lo: 'ວຽກທີ່ສ້ອມ', th: 'งานที่ซ่อม', en: 'Repair Work'),
                  value: rev.serviceTitle,
                ),
              if (rev.serviceAddress.isNotEmpty)
                _DetailAuditRow(
                  icon: Icons.location_on_outlined,
                  label: AppStrings.tr(lang,
                      lo: 'ສະຖານທີ່', th: 'สถานที่', en: 'Location'),
                  value: AppStrings.locationName(lang, rev.serviceAddress),
                ),

              const SizedBox(height: 10),
              Text(
                AppStrings.tr(
                  lang,
                  lo: 'ຄຳຄິດເຫັນຂອງລູກຄ້າ:',
                  th: 'ความคิดเห็นของลูกค้า:',
                  en: 'Customer Comment:',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  rev.comment,
                  style: const TextStyle(fontSize: 13, height: 1.45),
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(
              AppStrings.tr(lang, lo: 'ປິດ', th: 'ปิด', en: 'Close'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final tech = widget.technician;
    final reviews = tech.reviews;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Title + Compact Switchable View Mode Icons (Row List vs Dashboard)
            Row(
              children: [
                const Icon(
                  Icons.rate_review_rounded,
                  size: 20,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${AppStrings.tr(lang, lo: 'ຣີວິວລູກຄ້າ', th: 'รีวิวลูกค้า', en: 'Reviews')} (${reviews.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Compact Icon Toggle Switcher: Row View (ແບບແຖວ) vs Dashboard View (ແບບແດັສບອດ)
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ViewModeToggleBtn(
                        icon: Icons.view_list_rounded,
                        label: AppStrings.tr(
                          lang,
                          lo: 'ແບບແຖວ',
                          th: 'แบบแถว',
                          en: 'Rows',
                        ),
                        isSelected: !_isDashboardView,
                        onTap: () => setState(() => _isDashboardView = false),
                      ),
                      const SizedBox(width: 3),
                      _ViewModeToggleBtn(
                        icon: Icons.dashboard_rounded,
                        label: AppStrings.tr(
                          lang,
                          lo: 'ແດັສບອດ',
                          th: 'แดชบอร์ด',
                          en: 'Dashboard',
                        ),
                        isSelected: _isDashboardView,
                        onTap: () => setState(() => _isDashboardView = true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (reviews.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 22),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.star_border_rounded,
                      size: 38,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ຍັງບໍ່ມີລູກຄ້າໃຫ້ດາວເທື່ອ (0 ດາວ • 0 ຣີວິວ)',
                        th: 'ยังไม่มีลูกค้าให้ดาว (0 ดาว • 0 รีวิว)',
                        en: 'No customer ratings yet (0 Stars • 0 reviews)',
                      ),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            else if (_isDashboardView)
              _buildDashboardView(context, tech, reviews, lang)
            else
              _buildDetailedRowView(context, reviews, lang),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // VIEW 1: Detailed Row-by-Row List View (ແບບແຖວພ້ອມໄອຄອນຂໍ້ມູນລູກຄ້າລະອຽດ)
  // ===========================================================================
  Widget _buildDetailedRowView(
    BuildContext context,
    List<TechnicianReviewModel> reviews,
    AppLanguage lang,
  ) {
    return Column(
      children: reviews.map((rev) {
        final stars = rev.rating.round().clamp(1, 5);
        final customerName = AppStrings.personName(lang, rev.customerName);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: () => _showReviewDetailModal(context, rev, lang),
            borderRadius: BorderRadius.circular(13),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Avatar + Full Customer Name (1 clean line) + Inspect
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            AppTheme.primaryColor.withValues(alpha: 0.12),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 17,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ກວດສອບ >',
                          th: 'ตรวจสอบ >',
                          en: 'Inspect >',
                        ),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Second Row: Stars + Booking ID + Date (cleanly spaced, never wraps customer name!)
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...List.generate(
                            5,
                            (i) => Icon(
                              i < stars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 14,
                              color: const Color(0xFFF59E0B),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppStrings.formatStars(lang, stars),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                      if (rev.bookingId.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '#${rev.bookingId}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 12,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            rev.dateText,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Comment text
                  Text(
                    rev.comment,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textPrimary,
                      height: 1.4,
                    ),
                  ),

                  // Small Customer Detail Icons Row underneath (Phone, Address, Repair Work)
                  if (rev.customerPhone.isNotEmpty ||
                      rev.serviceAddress.isNotEmpty ||
                      rev.serviceTitle.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 5,
                      children: [
                        if (rev.customerPhone.isNotEmpty)
                          _MiniInfoPill(
                            icon: Icons.phone_outlined,
                            text: rev.customerPhone,
                          ),
                        if (rev.serviceTitle.isNotEmpty)
                          _MiniInfoPill(
                            icon: Icons.build_outlined,
                            text: rev.serviceTitle,
                          ),
                        if (rev.serviceAddress.isNotEmpty)
                          _MiniInfoPill(
                            icon: Icons.location_on_outlined,
                            text: AppStrings.locationName(
                                lang, rev.serviceAddress),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ===========================================================================
  // VIEW 2: Analytics Dashboard View (ແບບແດັສບອດ: KPI + ກຣາຟແຖບ 1-5 ດາວ + ບັດລູກຄ້າ)
  // ===========================================================================
  Widget _buildDashboardView(
    BuildContext context,
    TechnicianModel tech,
    List<TechnicianReviewModel> reviews,
    AppLanguage lang,
  ) {
    final totalReviews = reviews.length;
    final totalStars = tech.totalStars > 0
        ? tech.totalStars
        : reviews.fold<int>(0, (s, r) => s + r.rating.round());
    final avgRating = totalReviews == 0 ? 0.0 : totalStars / totalReviews;
    final positiveCount =
        reviews.where((r) => r.rating.round() >= 4).length;
    final positivePct =
        totalReviews == 0 ? 0 : ((positiveCount / totalReviews) * 100).round();

    // Count per star level (5 down to 1)
    final Map<int, int> countsByStar = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in reviews) {
      final s = r.rating.round().clamp(1, 5);
      countsByStar[s] = (countsByStar[s] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Top 4 Dashboard KPI Summary Cards
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 480;
            final kpis = [
              _DashboardKpiCard(
                icon: Icons.star_rounded,
                color: const Color(0xFFD97706),
                bgColor: const Color(0xFFFFFBEB),
                value: AppStrings.formatStars(lang, totalStars),
                label: AppStrings.tr(lang,
                    lo: 'ດາວສະສົມທັງໝົດ', th: 'ดาวสะสมทั้งหมด', en: 'Total Stars'),
              ),
              _DashboardKpiCard(
                icon: Icons.people_alt_rounded,
                color: AppTheme.primaryColor,
                bgColor: const Color(0xFFEFF6FF),
                value: '$totalReviews',
                label: AppStrings.tr(lang,
                    lo: 'ລູກຄ້າທີ່ໃຫ້ດາວ', th: 'ลูกค้าที่ให้ดาว', en: 'Reviewers'),
              ),
              _DashboardKpiCard(
                icon: Icons.insights_rounded,
                color: const Color(0xFF0284C7),
                bgColor: const Color(0xFFF0F9FF),
                value: '${avgRating.toStringAsFixed(1)} / 5',
                label: AppStrings.tr(lang,
                    lo: 'ຄ່າສະເລ່ຍດາວ', th: 'ค่าเฉลี่ยดาว', en: 'Avg Rating'),
              ),
              _DashboardKpiCard(
                icon: Icons.thumb_up_alt_rounded,
                color: AppTheme.successColor,
                bgColor: const Color(0xFFF0FDF4),
                value: '$positivePct%',
                label: AppStrings.tr(lang,
                    lo: 'ຄວາມພໍໃຈ (4–5★)', th: 'ความพอใจ (4–5★)', en: 'Satisfied'),
              ),
            ];

            if (isNarrow) {
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kpis
                    .map((w) => SizedBox(
                          width: (constraints.maxWidth - 8) / 2,
                          child: w,
                        ))
                    .toList(),
              );
            }
            return Row(
              children: [
                for (int i = 0; i < kpis.length; i++) ...[
                  Expanded(child: kpis[i]),
                  if (i < kpis.length - 1) const SizedBox(width: 8),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 12),

        // 2. 5-Star Breakdown Progress Chart (5★ down to 1★)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.tr(
                  lang,
                  lo: 'ສະຖິຕິການແຈກຢາຍຄະແນນດາວ (1–5 ດາວ)',
                  th: 'สถิติการกระจายคะแนนดาว (1–5 ดาว)',
                  en: 'Star Rating Distribution (1–5 Stars)',
                ),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ...[5, 4, 3, 2, 1].map((starLevel) {
                final count = countsByStar[starLevel] ?? 0;
                final ratio = totalReviews == 0 ? 0.0 : count / totalReviews;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: Row(
                          children: [
                            Text(
                              '$starLevel',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Color(0xFFF59E0B),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFE2E8F0),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              starLevel >= 4
                                  ? const Color(0xFFF59E0B)
                                  : starLevel == 3
                                      ? const Color(0xFF38BDF8)
                                      : const Color(0xFFEF4444),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 56,
                        child: Text(
                          '$count ${AppStrings.tr(lang, lo: 'ຄົນ', th: 'คน', en: 'user')}',
                          textAlign: TextAlign.right,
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
        const SizedBox(height: 12),

        // 3. Detailed Customer Reviewer Cards Grid
        Text(
          AppStrings.tr(
            lang,
            lo: 'ລາຍຊື່ລູກຄ້າທີ່ໃຫ້ຄະແນນດາວ (ກົດເພື່ອກວດສອບລາຍລະອຽດ):',
            th: 'รายชื่อลูกค้าที่ให้คะแนนดาว (กดเพื่อตรวจสอบรายละเอียด):',
            en: 'Customer Reviewers Audit Cards (Tap to inspect):',
          ),
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 560 ? 2 : 1;
            final cardW =
                cols == 2 ? (constraints.maxWidth - 10) / 2 : constraints.maxWidth;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: reviews.map((rev) {
                final stars = rev.rating.round().clamp(1, 5);
                return SizedBox(
                  width: cardW,
                  child: InkWell(
                    onTap: () => _showReviewDetailModal(context, rev, lang),
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.account_circle_rounded,
                                size: 22,
                                color: AppTheme.primaryColor,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  AppStrings.personName(lang, rev.customerName),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$stars ★',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            rev.comment,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (rev.customerPhone.isNotEmpty)
                                _MiniInfoPill(
                                  icon: Icons.phone_outlined,
                                  text: rev.customerPhone,
                                ),
                              if (rev.bookingId.isNotEmpty)
                                _MiniInfoPill(
                                  icon: Icons.tag_rounded,
                                  text: '#${rev.bookingId}',
                                ),
                              _MiniInfoPill(
                                icon: Icons.calendar_today_outlined,
                                text: rev.dateText,
                              ),
                            ],
                          ),
                        ],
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
}

class _ViewModeToggleBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ViewModeToggleBtn({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? Colors.white : AppTheme.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: isSelected ? Colors.white : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniInfoPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniInfoPill({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.primaryColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardKpiCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String value;
  final String label;

  const _DashboardKpiCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailAuditRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailAuditRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 7),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
