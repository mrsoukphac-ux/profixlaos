import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/booking_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import 'status_badge.dart';
import 'work_site_photo_picker.dart';

/// Reusable Booking / Job Card supporting Customer, Technician, and Admin workflows
/// including thesis progress states (pending -> accepted -> on_the_way -> in_progress -> completed)
/// and payment status/actions.
class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final bool isTechnicianView;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onOnTheWay;
  final VoidCallback? onStartWork;
  final VoidCallback? onCompleteWork;
  final VoidCallback? onCancel;
  final VoidCallback? onPay;
  final VoidCallback? onRate;

  const BookingCard({
    super.key,
    required this.booking,
    this.isTechnicianView = false,
    this.onAccept,
    this.onReject,
    this.onOnTheWay,
    this.onStartWork,
    this.onCompleteWork,
    this.onCancel,
    this.onPay,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final dateStr = DateFormat('dd/MM/yyyy').format(booking.scheduledDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Booking ID + Category + Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '#${booking.id}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          AppStrings.categoryName(lang, booking.categoryNameLao),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                StatusBadge(status: booking.status),
              ],
            ),
            const Divider(height: 22),

            // Counterparty info (Technician for Customer, Customer for Technician)
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor:
                      AppTheme.primaryLight.withValues(alpha: 0.12),
                  child: Icon(
                    isTechnicianView
                        ? Icons.person_rounded
                        : Icons.engineering_rounded,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTechnicianView
                            ? '${AppStrings.tr(lang, lo: 'ລູກຄ້າ', th: 'ลูกค้า', en: 'Customer')}: ${AppStrings.personName(lang, booking.customerName)}'
                            : AppStrings.personName(
                                lang, booking.technicianName),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_in_talk_rounded,
                            size: 14,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isTechnicianView
                                ? booking.customerPhone
                                : booking.technicianPhone,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ຄ່າບໍລິການ',
                        th: 'ค่าบริการ',
                        en: 'Fee',
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      AppStrings.formatKip(lang, booking.estimatedPriceKip),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Problem / Service Description
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ລາຍລະອຽດງານ:',
                      th: 'รายละเอียดงาน:',
                      en: 'Job Details:',
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.problemDescription,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (booking.attachmentUrls.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ຮູບໜ້າງານ / ແບບທີ່ລູກຄ້າແນບມາ (ກົດເພື່ອຂະຫຍາຍ):',
                        th: 'รูปหน้างาน / แบบที่ลูกค้าแนบมา (กดเพื่อขยาย):',
                        en: 'Attached Work-site Photos (Tap to enlarge):',
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: booking.attachmentUrls
                          .map(
                            (url) => WorkSitePhotoThumbnail(
                              imageUrl: url,
                              width: 78,
                              height: 66,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Date, Time & Anytime Edit Time Icon Button (never breaks time across lines!)
            Row(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  size: 15,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '$dateStr  •  ${booking.scheduledTimeSlot}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                if (booking.status != BookingStatus.completed &&
                    booking.status != BookingStatus.cancelled &&
                    booking.status != BookingStatus.rejected)
                  InkWell(
                    onTap: () => _showRescheduleTimeDialog(context),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.accentColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.edit_calendar_rounded,
                            size: 14,
                            color: AppTheme.accentColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ປັບເວລາ',
                              th: 'ปรับเวลา',
                              en: 'Reschedule',
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.place_rounded,
                  size: 16,
                  color: AppTheme.dangerColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppStrings.locationName(lang, booking.serviceAddress),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Payment Method & Status Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: booking.paymentStatus.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: booking.paymentStatus.color.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          booking.paymentMethod.icon,
                          size: 15,
                          color: AppTheme.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            AppStrings.paymentMethodShortLabel(
                                lang, booking.paymentMethod.apiValue),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        booking.paymentStatus == PaymentStatus.paid
                            ? Icons.verified_rounded
                            : Icons.pending_actions_rounded,
                        size: 15,
                        color: booking.paymentStatus.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        AppStrings.paymentStatusLabel(
                            lang, booking.paymentStatus.apiValue),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: booking.paymentStatus.color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (booking.technicianNote != null &&
                booking.technicianNote!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${AppStrings.tr(lang, lo: 'ໝາຍເຫດຈາກຊ່າງ', th: 'หมายเหตุจากช่าง', en: 'Technician Note')}: ${booking.technicianNote}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Submitted Customer Star Rating & Review Box
            if (booking.customerRating != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFCD34D)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ...List.generate(
                          5,
                          (idx) => Icon(
                            idx < booking.customerRating!.round()
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 17,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${booking.customerRating!.toStringAsFixed(1)} ${AppStrings.tr(lang, lo: 'ດາວ • ໃຫ້ຄະແນນແລ້ວ', th: 'ดาว • ให้คะแนนแล้ว', en: 'Stars • Rated')}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                    if (booking.customerReview != null &&
                        booking.customerReview!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        booking.customerReview!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF78350F),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // Action Buttons depending on role and status
            if (_hasActions) ...[
              const Divider(height: 22),
              _buildActionRow(lang),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showRescheduleTimeDialog(BuildContext context) async {
    final lang = context.read<AuthProvider>().language;
    DateTime tempDate = booking.scheduledDate;
    TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 11, minute: 0);
    String tempSlot = booking.scheduledTimeSlot;

    String fmtTime(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.access_time_filled_rounded,
                  color: AppTheme.accentColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ປັບວັນທີ & ເວລານັດໝາຍ',
                    th: 'ปรับวันที่ & เวลานัดหมาย',
                    en: 'Reschedule Date & Time',
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month_rounded,
                      color: AppTheme.primaryColor),
                  title: Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ວັນທີນັດໝາຍ',
                      th: 'วันที่นัดหมาย',
                      en: 'Appointment Date',
                    ),
                  ),
                  subtitle: Text(
                    DateFormat('dd/MM/yyyy').format(tempDate),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  trailing: OutlinedButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate:
                            tempDate.isBefore(now) ? now : tempDate,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 90)),
                      );
                      if (picked != null) {
                        setModalState(() => tempDate = picked);
                      }
                    },
                    icon: const Icon(Icons.edit_calendar_rounded, size: 15),
                    label: Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ປ່ຽນວັນທີ',
                        th: 'เปลี่ยนวันที่',
                        en: 'Change Date',
                      ),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_rounded,
                      color: AppTheme.accentColor),
                  title: Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ຊ່ວງເວລານັດໝາຍປັດຈຸບັນ',
                      th: 'ช่วงเวลานัดหมายปัจจุบัน',
                      en: 'Current Time Slot',
                    ),
                  ),
                  subtitle: Text(
                    tempSlot,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppTheme.accentColor,
                    ),
                  ),
                  trailing: ElevatedButton.icon(
                    onPressed: () async {
                      final pickedStart = await showTimePicker(
                        context: ctx,
                        initialTime: startTime,
                        helpText: AppStrings.tr(
                          lang,
                          lo: 'ເລືອກເວລາເລີ່ມຕົ້ນໃໝ່',
                          th: 'เลือกเวลาเริ่มต้นใหม่',
                          en: 'Select New Start Time',
                        ),
                      );
                      if (pickedStart != null && ctx.mounted) {
                        startTime = pickedStart;
                        endTime = TimeOfDay(
                          hour: (pickedStart.hour + 2) % 24,
                          minute: pickedStart.minute,
                        );
                        setModalState(() {
                          tempSlot =
                              '${fmtTime(startTime)} - ${fmtTime(endTime)}';
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                    ),
                    icon: const Icon(Icons.more_time_rounded, size: 16),
                    label: Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ຕັ້ງໂມງໃໝ່',
                        th: 'ตั้งเวลาใหม่',
                        en: 'Set Time',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    '08:30 - 10:30',
                    '09:00 - 11:00',
                    '13:00 - 15:00',
                    '15:30 - 17:30',
                    '18:30 - 20:30',
                  ].map((s) {
                    return ChoiceChip(
                      avatar: const Icon(Icons.access_time_rounded, size: 15),
                      label: Text(s, style: const TextStyle(fontSize: 12)),
                      selected: tempSlot == s,
                      onSelected: (_) => setModalState(() => tempSlot = s),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                AppStrings.tr(lang, lo: 'ຍົກເລີກ', th: 'ยกเลิก', en: 'Cancel'),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                context.read<BookingProvider>().rescheduleBooking(
                      bookingId: booking.id,
                      newDate: tempDate,
                      newTimeSlot: tempSlot,
                    );
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ປັບເວລານັດໝາຍ #${booking.id} ເປັນ ${DateFormat('dd/MM/yyyy').format(tempDate)} ($tempSlot) ສຳເລັດ!',
                        th: 'ปรับเวลานัดหมาย #${booking.id} เป็น ${DateFormat('dd/MM/yyyy').format(tempDate)} ($tempSlot) สำเร็จ!',
                        en: 'Rescheduled #${booking.id} to ${DateFormat('dd/MM/yyyy').format(tempDate)} ($tempSlot)!',
                      ),
                    ),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              },
              icon: const Icon(Icons.check_rounded, size: 18),
              label: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ບັນທຶກເວລາໃໝ່',
                  th: 'บันทึกเวลาใหม่',
                  en: 'Save New Time',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _hasActions {
    if (isTechnicianView) {
      return booking.status == BookingStatus.pending ||
          booking.status == BookingStatus.accepted ||
          booking.status == BookingStatus.onTheWay ||
          booking.status == BookingStatus.inProgress ||
          (booking.status == BookingStatus.completed &&
              booking.paymentStatus == PaymentStatus.unpaid &&
              onPay != null);
    } else {
      final canCancel = booking.canCustomerCancel && onCancel != null;
      final canPay = booking.canCustomerPay && onPay != null;
      final canRate = booking.needsCustomerRating && onRate != null;
      return canCancel || canPay || canRate;
    }
  }

  Widget _buildActionRow(AppLanguage lang) {
    if (isTechnicianView) {
      if (booking.status == BookingStatus.pending) {
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onReject,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.dangerColor,
                  side: const BorderSide(color: AppTheme.dangerColor),
                ),
                icon: const Icon(Icons.close_rounded, size: 18),
                label: Text(
                  AppStrings.tr(
                      lang, lo: 'ປະຕິເສດ', th: 'ปฏิเสธ', en: 'Reject'),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                ),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(
                  AppStrings.tr(
                      lang, lo: 'ຮັບງານນີ້', th: 'รับงานนี้', en: 'Accept Job'),
                ),
              ),
            ),
          ],
        );
      }

      if (booking.status == BookingStatus.accepted) {
        return Row(
          children: [
            if (onOnTheWay != null) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOnTheWay,
                  icon: const Icon(Icons.directions_car_rounded, size: 18),
                  label: Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ກຳລັງເດີນທາງ',
                      th: 'กำลังเดินทาง',
                      en: 'On the Way',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onStartWork,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ເລີ່ມດຳເນີນງານ',
                    th: 'เริ่มดำเนินงาน',
                    en: 'Start Repair',
                  ),
                ),
              ),
            ),
          ],
        );
      }

      if (booking.status == BookingStatus.onTheWay) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onStartWork,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
            icon: const Icon(Icons.handyman_rounded),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ຮອດໜ້າງານ & ເລີ່ມສ້ອມແປງບ້ານ',
                th: 'ถึงหน้างาน & เริ่มซ่อมแซมบ้าน',
                en: 'Arrived On-Site & Start Repair',
              ),
            ),
          ),
        );
      }

      if (booking.status == BookingStatus.inProgress) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onCompleteWork,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
            icon: const Icon(Icons.task_alt_rounded),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ຢືນຢັນສຳເລັດວຽກ (Completed)',
                th: 'ยืนยันสำเร็จงาน (Completed)',
                en: 'Mark Job Completed',
              ),
            ),
          ),
        );
      }

      if (booking.status == BookingStatus.completed &&
          booking.paymentStatus == PaymentStatus.unpaid &&
          onPay != null) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onPay,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentColor,
            ),
            icon: const Icon(Icons.payments_rounded),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ຢືນຢັນຮັບເງິນສົດໜ້າງານແລ້ວ',
                th: 'ยืนยันรับเงินสดหน้างานแล้ว',
                en: 'Confirm Cash Received On-Site',
              ),
            ),
          ),
        );
      }
    }

    // Customer actions: Balanced side-by-side Cancel, Rate, and/or Pay buttons
    final showCancel = booking.canCustomerCancel && onCancel != null;
    final showRate = booking.needsCustomerRating && onRate != null;
    final showPay = booking.canCustomerPay && onPay != null;

    if (!showCancel && !showRate && !showPay) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        if (showCancel) ...[
          OutlinedButton.icon(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.dangerColor,
              side: BorderSide(
                color: AppTheme.dangerColor.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.close_rounded, size: 17),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ຍົກເລີກ',
                th: 'ยกเลิก',
                en: 'Cancel',
              ),
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
            ),
          ),
          if (showRate || showPay) const SizedBox(width: 8),
        ],
        if (showRate) ...[
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onRate,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.star_rounded, size: 17),
              label: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ໃຫ້ດາວຊ່າງ',
                  th: 'ให้ดาวช่าง',
                  en: 'Rate Tech',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          if (showPay) const SizedBox(width: 8),
        ],
        if (showPay)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onPay,
              style: ElevatedButton.styleFrom(
                backgroundColor: booking.paymentMethod == PaymentMethod.cash &&
                        booking.status != BookingStatus.completed
                    ? AppTheme.primaryColor
                    : AppTheme.successColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(booking.paymentMethod.icon, size: 17),
              label: Text(
                booking.paymentMethod == PaymentMethod.bankQr
                    ? AppStrings.tr(
                        lang,
                        lo: 'ສະແກນ QR ຊຳລະ',
                        th: 'สแกน QR ชำระ',
                        en: 'Scan QR Pay',
                      )
                    : booking.paymentMethod == PaymentMethod.wallet
                        ? AppStrings.tr(
                            lang,
                            lo: 'ຊຳລະ E-Wallet',
                            th: 'ชำระ E-Wallet',
                            en: 'Pay E-Wallet',
                          )
                        : booking.status == BookingStatus.completed
                            ? AppStrings.tr(
                                lang,
                                lo: 'ຢືນຢັນຈ່າຍເງິນສົດ',
                                th: 'ยืนยันจ่ายเงินสด',
                                en: 'Confirm Cash',
                              )
                            : AppStrings.tr(
                                lang,
                                lo: 'ຊຳລະເງິນ / ປ່ຽນວິທີ',
                                th: 'ชำระเงิน / เปลี่ยนวิธี',
                                en: 'Pay / Switch',
                              ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
