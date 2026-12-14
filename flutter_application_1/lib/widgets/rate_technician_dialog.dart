import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/booking_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/technician_provider.dart';
import 'user_avatar.dart';

/// Interactive Pop-up Dialog for Customers to rate & review a Technician (1 to 5 stars)
/// right after the technician marks the repair job as Completed.
Future<bool?> showRateTechnicianDialog({
  required BuildContext context,
  required BookingModel booking,
}) async {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (_) => _RateTechnicianDialog(booking: booking),
  );
}

class _RateTechnicianDialog extends StatefulWidget {
  final BookingModel booking;

  const _RateTechnicianDialog({required this.booking});

  @override
  State<_RateTechnicianDialog> createState() => _RateTechnicianDialogState();
}

class _RateTechnicianDialogState extends State<_RateTechnicianDialog> {
  int _selectedStars = 5;
  final Set<int> _selectedTagIndices = {0, 1};
  final TextEditingController _commentCtrl = TextEditingController();
  bool _isSubmitting = false;

  static const List<Map<String, String>> _quickTags = [
    {
      'lo': 'ມາຕົງເວລາ',
      'th': 'มาตรงเวลา',
      'en': 'Punctual',
    },
    {
      'lo': 'ເຮັດວຽກລະອຽດ',
      'th': 'ทำงานละเอียด',
      'en': 'Detailed Work',
    },
    {
      'lo': 'ລາຄາໂປ່ງໃສ',
      'th': 'ราคาโปร่งใส',
      'en': 'Fair Price',
    },
    {
      'lo': 'ສຸພາບ & ສະອາດ',
      'th': 'สุภาพ & สะอาด',
      'en': 'Polite & Clean',
    },
    {
      'lo': 'ແກ້ບັນຫາໄວ',
      'th': 'แก้ปัญหาไว',
      'en': 'Fast Fix',
    },
  ];

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  String _satisfactionLabel(AppLanguage lang) {
    switch (_selectedStars) {
      case 5:
        return AppStrings.tr(
          lang,
          lo: 'ດີເລີດ! ປະທັບໃຈຫຼາຍ (5/5 ດາວ)',
          th: 'ดีเยี่ยม! ประทับใจมาก (5/5 ดาว)',
          en: 'Excellent! Very Satisfied (5/5)',
        );
      case 4:
        return AppStrings.tr(
          lang,
          lo: 'ດີຫຼາຍ ພໍໃຈກັບການບໍລິການ (4/5 ດາວ)',
          th: 'ดีมาก พอใจกับการบริการ (4/5 ดาว)',
          en: 'Great Service (4/5)',
        );
      case 3:
        return AppStrings.tr(
          lang,
          lo: 'ປານກາງ ພໍໃຊ້ໄດ້ (3/5 ດາວ)',
          th: 'ปานกลาง พอใช้ได้ (3/5 ดาว)',
          en: 'Good / Average (3/5)',
        );
      case 2:
        return AppStrings.tr(
          lang,
          lo: 'ຄວນປັບປຸງເພີ່ມເຕີມ (2/5 ດາວ)',
          th: 'ควรปรับปรุงเพิ่มเติม (2/5 ดาว)',
          en: 'Needs Improvement (2/5)',
        );
      default:
        return AppStrings.tr(
          lang,
          lo: 'ບໍ່ພໍໃຈກັບການບໍລິການ (1/5 ດາວ)',
          th: 'ไม่พอใจกับการบริการ (1/5 ดาว)',
          en: 'Not Satisfied (1/5)',
        );
    }
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    final auth = context.read<AuthProvider>();
    final bookingProvider = context.read<BookingProvider>();
    final techProvider = context.read<TechnicianProvider>();
    final lang = auth.language;

    final chosenTags = _selectedTagIndices
        .map((idx) => AppStrings.tr(
              lang,
              lo: _quickTags[idx]['lo']!,
              th: _quickTags[idx]['th']!,
              en: _quickTags[idx]['en']!,
            ))
        .toList();

    final typedComment = _commentCtrl.text.trim();
    final combinedComment = [
      if (chosenTags.isNotEmpty) chosenTags.join(' • '),
      if (typedComment.isNotEmpty) typedComment,
    ].join(' — ');

    await bookingProvider.submitRating(
      bookingId: widget.booking.id,
      rating: _selectedStars.toDouble(),
      comment: combinedComment,
    );

    await techProvider.addCustomerReview(
      technicianId: widget.booking.technicianId,
      customerName: auth.currentUser?.name ?? widget.booking.customerName,
      customerPhone: auth.currentUser?.phone ?? widget.booking.customerPhone,
      serviceAddress: widget.booking.serviceAddress,
      bookingId: widget.booking.id,
      serviceTitle: widget.booking.problemDescription,
      rating: _selectedStars.toDouble(),
      comment: combinedComment,
    );

    if (!mounted) return;
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.tr(
            lang,
            lo: 'ຂອບໃຈທີ່ໃຫ້ຄະແນນ $_selectedStars ດາວ! ຄະແນນຖືກອັບເດດໃສ່ໂປຣໄຟລ໌ຊ່າງແລ້ວ ⭐',
            th: 'ขอบคุณที่ให้คะแนน $_selectedStars ดาว! คะแนนอัปเดตลงโปรไฟล์ช่างแล้ว ⭐',
            en: 'Thank you for rating $_selectedStars stars! Technician rating updated ⭐',
          ),
        ),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final techProvider = context.watch<TechnicianProvider>();
    final tech = techProvider.getTechnicianById(widget.booking.technicianId);
    final localizedTechName =
        AppStrings.personName(lang, widget.booking.technicianName);
    final localizedCat =
        AppStrings.categoryName(lang, widget.booking.categoryNameLao);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Celebration Banner
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB800),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          color: Color(0xFF06385B),
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.tr(
                                lang,
                                lo: 'ງານສ້ອມແປງສຳເລັດແລ້ວ! ໃຫ້ຄະແນນຊ່າງ',
                                th: 'งานซ่อมสำเร็จแล้ว! ให้คะแนนช่าง',
                                en: 'Repair Completed! Rate Your Technician',
                              ),
                              style: const TextStyle(
                                fontFamily: AppTheme.primaryFontFamily,
                                fontFamilyFallback: AppTheme.fontFallback,
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${AppStrings.tr(lang, lo: 'ລະຫັດຈອງ', th: 'รหัสจอง', en: 'Booking')} #${widget.booking.id} • $localizedCat',
                              style: const TextStyle(
                                fontFamily: AppTheme.primaryFontFamily,
                                fontFamilyFallback: AppTheme.fontFallback,
                                color: Color(0xFFDBEAFE),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Technician Info Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            UserAvatar(
                              avatarUrl: tech?.avatarUrl,
                              fallbackText: localizedTechName,
                              radius: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    localizedTechName,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.booking.problemDescription,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Interactive 1-2-3-4-5 Star Selector (each star clearly numbered 1..5)
                      Center(
                        child: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ກົດເລືອກຄະແນນ 1, 2, 3, 4 ຫຼື 5 ດາວ ຕາມຄວາມພໍໃຈ:',
                            th: 'กดเลือกคะแนน 1, 2, 3, 4 หรือ 5 ดาว ตามความพึงพอใจ:',
                            en: 'Select 1, 2, 3, 4, or 5 stars based on your satisfaction:',
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(5, (index) {
                          final starNum = index + 1;
                          final isFilled = starNum <= _selectedStars;
                          final isExact = starNum == _selectedStars;
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              child: InkWell(
                                onTap: () =>
                                    setState(() => _selectedStars = starNum),
                                borderRadius: BorderRadius.circular(14),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isExact
                                        ? const Color(0xFFFEF3C7)
                                        : isFilled
                                            ? const Color(0xFFFFFBEB)
                                            : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isExact
                                          ? const Color(0xFFF59E0B)
                                          : isFilled
                                              ? const Color(0xFFFDE68A)
                                              : const Color(0xFFE2E8F0),
                                      width: isExact ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedScale(
                                        scale: isFilled ? 1.12 : 0.95,
                                        duration:
                                            const Duration(milliseconds: 160),
                                        child: Icon(
                                          isFilled
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 34,
                                          color: isFilled
                                              ? const Color(0xFFF59E0B)
                                              : Colors.grey.shade400,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$starNum ${AppStrings.tr(lang, lo: 'ດາວ', th: 'ดาว', en: '★')}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: isExact
                                              ? FontWeight.w900
                                              : FontWeight.w700,
                                          color: isFilled
                                              ? const Color(0xFFB45309)
                                              : AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFFCD34D),
                            ),
                          ),
                          child: Text(
                            _satisfactionLabel(lang),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ),
                      if (tech != null) ...[
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ດາວສະສົມປັດຈຸບັນ: ${tech.totalStars} ດາວ ➔ ຈະເພີ່ມເປັນ ${tech.totalStars + _selectedStars} ດາວທັນທີ (+$_selectedStars ດາວ)',
                              th: 'ดาวสะสมปัจจุบัน: ${tech.totalStars} ดาว ➔ จะเพิ่มเป็น ${tech.totalStars + _selectedStars} ดาวทันที (+$_selectedStars ดาว)',
                              en: 'Current Stars: ${tech.totalStars} ★ ➔ Updates to ${tech.totalStars + _selectedStars} ★ instantly (+$_selectedStars)',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Quick Compliment Chips
                      Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ຈຸດເດັ່ນທີ່ທ່ານປະທັບໃຈ (ເລືອກໄດ້ຫຼາຍຂໍ້):',
                          th: 'จุดเด่นที่ท่านประทับใจ (เลือกได้หลายข้อ):',
                          en: 'What did you like? (Select all that apply):',
                        ),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: List.generate(_quickTags.length, (idx) {
                          final isSelected = _selectedTagIndices.contains(idx);
                          final label = AppStrings.tr(
                            lang,
                            lo: _quickTags[idx]['lo']!,
                            th: _quickTags[idx]['th']!,
                            en: _quickTags[idx]['en']!,
                          );
                          return FilterChip(
                            label: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : AppTheme.textPrimary,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: const Color(0xFFDBEAFE),
                            checkmarkColor: AppTheme.primaryColor,
                            onSelected: (val) {
                              setState(() {
                                if (val) {
                                  _selectedTagIndices.add(idx);
                                } else {
                                  _selectedTagIndices.remove(idx);
                                }
                              });
                            },
                          );
                        }),
                      ),
                      const SizedBox(height: 14),

                      // Comment Input
                      TextField(
                        controller: _commentCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: AppStrings.tr(
                            lang,
                            lo: 'ຂຽນຄຳຕິຊົມເພີ່ມເຕີມ (Optional)',
                            th: 'เขียนคำติชมเพิ่มเติม (Optional)',
                            en: 'Write an additional review (Optional)',
                          ),
                          hintText: AppStrings.tr(
                            lang,
                            lo: 'ເຊັ່ນ: ຊ່າງເຮັດວຽກລະອຽດ ມາຕົງເວລາ ອະທິບາຍຊັດເຈນ...',
                            th: 'เช่น ช่างทำงานละเอียด มาตรงเวลา อธิบายชัดเจน...',
                            en: 'e.g., Neat work, arrived on time, clear pricing...',
                          ),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Actions
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : () => Navigator.of(context).pop(false),
                              child: Text(
                                AppStrings.tr(
                                  lang,
                                  lo: 'ໃຫ້ຄະແນນພາຍຫຼັງ',
                                  th: 'ให้คะแนนภายหลัง',
                                  en: 'Later',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: _isSubmitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD97706),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.star_rounded, size: 19),
                              label: Text(
                                AppStrings.tr(
                                  lang,
                                  lo: 'ສົ່ງຄະແນນ $_selectedStars ດາວ',
                                  th: 'ส่งคะแนน $_selectedStars ดาว',
                                  en: 'Submit $_selectedStars-Star Rating',
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Top-Bar Notification Bell Icon (`🔔`) for Customers with a bright red badge count
/// alerting them whenever a technician completes a job and awaits their star rating!
class CustomerNotificationBellButton extends StatelessWidget {
  const CustomerNotificationBellButton({super.key});

  void _openNotificationsDialog(
    BuildContext context,
    String customerId,
    AppLanguage lang,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        final bookingProvider = ctx.watch<BookingProvider>();
        final unratedCompleted =
            bookingProvider.unratedCompletedBookingsForCustomer(customerId);
        final allCustomerBookings =
            bookingProvider.bookingsForCustomer(customerId);
        final activeUpdates = allCustomerBookings
            .where((b) =>
                b.status == BookingStatus.accepted ||
                b.status == BookingStatus.onTheWay ||
                b.status == BookingStatus.inProgress)
            .toList();

        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          titlePadding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCD34D)),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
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
                        lo: 'ການແຈ້ງເຕືອນຂອງລູກຄ້າ',
                        th: 'การแจ้งเตือนของลูกค้า',
                        en: 'Customer Notifications',
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      unratedCompleted.isNotEmpty
                          ? AppStrings.tr(
                              lang,
                              lo: 'ມີ ${unratedCompleted.length} ລາຍການສຳເລັດແລ້ວ ລໍຖ້າໃຫ້ຄະແນນດາວ',
                              th: 'มี ${unratedCompleted.length} รายการเสร็จแล้ว รอให้คะแนนดาว',
                              en: '${unratedCompleted.length} completed job(s) awaiting your rating',
                            )
                          : AppStrings.tr(
                              lang,
                              lo: 'ຕິດຕາມສະຖານະການສ້ອມແປງ ແລະ ການໃຫ້ຄະແນນຊ່າງ',
                              th: 'ติดตามสถานะการซ่อมและการให้คะแนนช่าง',
                              en: 'Service updates and technician rating reminders',
                            ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          content: SizedBox(
            width: 460,
            child: (unratedCompleted.isEmpty && activeUpdates.isEmpty)
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ຍັງບໍ່ມີການແຈ້ງເຕືອນໃໝ່',
                            th: 'ยังไม่มีการแจ้งเตือนใหม่',
                            en: 'No new notifications right now',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (unratedCompleted.isNotEmpty) ...[
                          Text(
                            AppStrings.tr(
                              lang,
                              lo: '⭐ ງານສຳເລັດແລ້ວ — ກົດເພື່ອໃຫ້ດາວຊ່າງ:',
                              th: '⭐ งานเสร็จแล้ว — กดเพื่อให้ดาวช่าง:',
                              en: '⭐ Completed Jobs — Tap to Rate Technician:',
                            ),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB45309),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...unratedCompleted.map((b) {
                            final dateStr =
                                DateFormat('dd/MM/yyyy').format(b.scheduledDate);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFFCD34D),
                                  width: 1.4,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppTheme.successColor,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          '${AppStrings.personName(lang, b.technicianName)} (#${b.id})',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        dateStr,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppStrings.tr(
                                      lang,
                                      lo: 'ຊ່າງກົດປິດງານ "${b.problemDescription}" ສຳເລັດແລ້ວ! ກະລຸນາໃຫ້ຄະແນນດາວຕາມຄວາມພໍໃຈ.',
                                      th: 'ช่างปิดงาน "${b.problemDescription}" เสร็จแล้ว! กรุณาให้คะแนนดาวตามความพึงพอใจ',
                                      en: 'Technician completed "${b.problemDescription}"! Please rate your satisfaction.',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textPrimary,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        showRateTechnicianDialog(
                                          context: context,
                                          booking: b,
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFD97706),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 9,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.star_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        AppStrings.tr(
                                          lang,
                                          lo: 'ໃຫ້ຄະແນນດາວຊ່າງດຽວນີ້',
                                          th: 'ให้คะแนนดาวช่างตอนนี้',
                                          en: 'Rate Technician Now',
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                        if (activeUpdates.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.tr(
                              lang,
                              lo: '🔧 ອັບເດດງານທີ່ກຳລັງດຳເນີນການ:',
                              th: '🔧 อัปเดตงานที่กำลังดำเนินการ:',
                              en: '🔧 Active Service Updates:',
                            ),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...activeUpdates.map((b) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F7FF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFBFDBFE),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      b.status.icon,
                                      size: 20,
                                      color: b.status.badgeColor,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${AppStrings.personName(lang, b.technicianName)} • ${AppStrings.bookingStatusLabel(lang, b.status.apiValue)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                          Text(
                                            '#${b.id} • ${b.problemDescription}',
                                            maxLines: 1,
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
                              )),
                        ],
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bookingProvider = context.watch<BookingProvider>();
    final user = auth.currentUser;
    if (user == null) return const SizedBox.shrink();

    final lang = auth.language;
    final pendingRatingCount =
        bookingProvider.unratedCompletedBookingsForCustomer(user.id).length;

    return Tooltip(
      message: pendingRatingCount > 0
          ? AppStrings.tr(
              lang,
              lo: 'ແຈ້ງເຕືອນ: ມີ $pendingRatingCount ງານສຳເລັດແລ້ວ ລໍຖ້າໃຫ້ຄະແນນດາວ',
              th: 'แจ้งเตือน: มี $pendingRatingCount งานเสร็จแล้ว รอให้คะแนนดาว',
              en: 'Notification: $pendingRatingCount completed job(s) awaiting rating',
            )
          : AppStrings.tr(
              lang,
              lo: 'ກະດິ່ງແຈ້ງເຕືອນ',
              th: 'กระดิ่งแจ้งเตือน',
              en: 'Notifications',
            ),
      child: InkWell(
        onTap: () => _openNotificationsDialog(context, user.id, lang),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: pendingRatingCount > 0
                ? const Color(0xFFFFB800).withValues(alpha: 0.24)
                : Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: pendingRatingCount > 0
                  ? const Color(0xFFFFD54F)
                  : Colors.white.withValues(alpha: 0.25),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                pendingRatingCount > 0
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_outlined,
                color: pendingRatingCount > 0
                    ? const Color(0xFFFFE082)
                    : Colors.white,
                size: 20,
              ),
              if (pendingRatingCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.3),
                    ),
                    child: Text(
                      '$pendingRatingCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
