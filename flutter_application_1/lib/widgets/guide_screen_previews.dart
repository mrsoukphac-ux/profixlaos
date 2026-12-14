import 'package:flutter/material.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';

/// Bright Red Numbered Callout Pin (①, ②, ③, ④) matching the reference user manual style.
class GuideCalloutPin extends StatelessWidget {
  final int number;
  final bool highlighted;
  final VoidCallback? onTap;

  const GuideCalloutPin({
    super.key,
    required this.number,
    this.highlighted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: highlighted ? 27 : 23,
        height: highlighted ? 27 : 23,
        decoration: BoxDecoration(
          color: highlighted ? const Color(0xFFDC2626) : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFDC2626),
            width: 2.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFDC2626).withValues(alpha: 0.32),
              blurRadius: highlighted ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '$number',
            style: TextStyle(
              fontFamily: AppTheme.primaryFontFamily,
              fontFamilyFallback: AppTheme.fontFallback,
              color: highlighted ? Colors.white : const Color(0xFFDC2626),
              fontSize: highlighted ? 13 : 12,
              fontWeight: FontWeight.w900,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders an annotated miniature replica of the actual ProfixLaos app screen
/// for each Customer (roleTab == 0) and Technician (roleTab == 1) step,
/// complete with red numbered callout pins (1, 2, 3, 4) corresponding to the step list.
class GuideScreenPreviewFrame extends StatelessWidget {
  final int roleTab; // 0 = Customer, 1 = Technician
  final int stepIndex; // 0..5
  final AppLanguage lang;
  final int? highlightedPin;
  final ValueChanged<int>? onPinTap;

  const GuideScreenPreviewFrame({
    super.key,
    required this.roleTab,
    required this.stepIndex,
    required this.lang,
    this.highlightedPin,
    this.onPinTap,
  });

  TextStyle _ts({
    double size = 10.5,
    FontWeight weight = FontWeight.w600,
    Color color = AppTheme.textPrimary,
  }) {
    return TextStyle(
      fontFamily: AppTheme.primaryFontFamily,
      fontFamilyFallback: AppTheme.fontFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.35,
    );
  }

  Widget _pin(int n) => GuideCalloutPin(
        number: n,
        highlighted: highlightedPin == n,
        onTap: onPinTap != null ? () => onPinTap!(n) : null,
      );

  @override
  Widget build(BuildContext context) {
    final screenLabel = roleTab == 0
        ? AppStrings.tr(
            lang,
            lo: 'ພາບໜ້າຈໍແອັບຈິງ • ໂໝດລູກຄ້າ (ຂັ້ນ ${stepIndex + 1})',
            th: 'ภาพหน้าจอแอปจริง • โหมดลูกค้า (ขั้น ${stepIndex + 1})',
            en: 'App Screen Preview • Customer (Step ${stepIndex + 1})',
          )
        : AppStrings.tr(
            lang,
            lo: 'ພາບໜ້າຈໍແອັບຈິງ • ໂໝດຊ່າງ (ຂັ້ນ ${stepIndex + 1})',
            th: 'ภาพหน้าจอแอปจริง • โหมดช่าง (ขั้น ${stepIndex + 1})',
            en: 'App Screen Preview • Technician (Step ${stepIndex + 1})',
          );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D47A1).withValues(alpha: 0.1),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mini Browser / App Window Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.phone_android_rounded,
                    color: Colors.white, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    screenLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _ts(
                      size: 10.5,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'ProfixLaos',
                    style: _ts(
                      size: 9.5,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Inner Actual App Screen Replica
          Padding(
            padding: const EdgeInsets.all(11),
            child: roleTab == 0
                ? _buildCustomerPreview(stepIndex)
                : _buildTechnicianPreview(stepIndex),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CUSTOMER APP SCREEN PREVIEWS (Steps 1 to 6)
  // ===========================================================================
  Widget _buildCustomerPreview(int idx) {
    switch (idx) {
      case 0:
        return _custStep1LoginPreview();
      case 1:
        return _custStep2HomeGpsPreview();
      case 2:
        return _custStep3BookingFormPreview();
      case 3:
        return _custStep4TrackStatusPreview();
      case 4:
        return _custStep5PaymentPreview();
      default:
        return _custStep6RatingPreview();
    }
  }

  // Customer Step 1: Login & OTP Screen
  Widget _custStep1LoginPreview() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          // App Logo + Name
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.handyman_rounded,
                color: Colors.white, size: 19),
          ),
          const SizedBox(height: 4),
          Text('ProfixLaos',
              style: _ts(
                  size: 13,
                  weight: FontWeight.w900,
                  color: AppTheme.primaryColor)),
          const SizedBox(height: 8),

          // Pin 1: Role Switcher
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            AppStrings.tr(lang,
                                lo: 'ຜູ້ຄົ້ນຫາຊ່າງ (ລູກຄ້າ)',
                                th: 'ผู้ค้นหาช่าง (ลูกค้า)',
                                en: 'Customer'),
                            textAlign: TextAlign.center,
                            style: _ts(
                                size: 9.5,
                                weight: FontWeight.w800,
                                color: Colors.white),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          AppStrings.tr(lang,
                              lo: 'ຊ່າງສ້ອມແປງ',
                              th: 'ช่างซ่อมแซม',
                              en: 'Technician'),
                          textAlign: TextAlign.center,
                          style: _ts(size: 9.5, color: AppTheme.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 2: Phone Input Box
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFF93C5FD)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.phone_android_rounded,
                          size: 14, color: AppTheme.primaryColor),
                      const SizedBox(width: 6),
                      Text('020 5555 1234',
                          style: _ts(size: 10.5, weight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Pin 3: OTP Reset Link
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDBA74)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.sms_outlined,
                          size: 13, color: Color(0xFFEA580C)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          AppStrings.tr(lang,
                              lo: 'ລືມລະຫັດ? ກົດສົ່ງເລກ OTP ເຂົ້າເບີໂທ',
                              th: 'ลืมรหัส? กดส่งรหัส OTP เข้าเบอร์โทร',
                              en: 'Forgot password? Send 6-digit SMS OTP'),
                          style: _ts(
                              size: 9.5,
                              weight: FontWeight.w700,
                              color: const Color(0xFFC2410C)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 4: Login Button
          Row(
            children: [
              _pin(4),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: 'ເຂົ້າສູ່ລະບົບ / ສະໝັກສະມາຊິກ',
                        th: 'เข้าสู่ระบบ / สมัครสมาชิก',
                        en: 'Sign In / Register'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 10.5,
                        weight: FontWeight.w800,
                        color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Customer Step 2: Home Screen Search, Categories, Technician Card & Live GPS
  Widget _custStep2HomeGpsPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pin 1: Search Bar inside Blue Hero
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                _pin(1),
                const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded,
                            size: 14, color: AppTheme.textSecondary),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            AppStrings.tr(lang,
                                lo: 'ຄົ້ນຫາຊ່າງໄຟຟ້າ, ຊ່າງແອ, ຊ່າງປະປາ...',
                                th: 'ค้นหาช่างไฟฟ้า, ช่างแอร์, ช่างประปา...',
                                en: 'Search Electrician, AC, Plumber...'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _ts(size: 9.5, color: AppTheme.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Pin 2: Category Pills
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    _miniCatChip(
                        Icons.bolt_rounded,
                        AppStrings.tr(lang,
                            lo: 'ຊ່າງໄຟຟ້າ', th: 'ช่างไฟฟ้า', en: 'Electrical'),
                        const Color(0xFF0D47A1)),
                    _miniCatChip(
                        Icons.ac_unit_rounded,
                        AppStrings.tr(lang,
                            lo: 'ຊ່າງແອ', th: 'ช่างแอร์', en: 'AC'),
                        const Color(0xFF0284C7)),
                    _miniCatChip(
                        Icons.plumbing_rounded,
                        AppStrings.tr(lang,
                            lo: 'ຊ່າງປະປາ', th: 'ช่างประปา', en: 'Plumbing'),
                        const Color(0xFF0F766E)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 3: Technician Card
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFFDBEAFE),
                  child: Icon(Icons.engineering_rounded,
                      size: 18, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.personName(lang, 'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _ts(size: 10.5, weight: FontWeight.w800),
                      ),
                      Text(
                        '★ 4.9 • ${AppStrings.formatKip(lang, 120000)}',
                        style: _ts(
                            size: 9.5,
                            weight: FontWeight.w700,
                            color: const Color(0xFFEA580C)),
                      ),
                    ],
                  ),
                ),
                _pin(3),
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: 'ຈອງຊ່າງ', th: 'จองช่าง', en: 'Book'),
                    style: _ts(
                        size: 9.5, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),

          // Pin 4: Floating Live GPS Button
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _pin(4),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF047857),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on_rounded,
                        size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      AppStrings.tr(lang,
                          lo: 'ແຜນທີ່ GPS ຊ່າງ (LIVE)',
                          th: 'แผนที่ GPS ช่าง (LIVE)',
                          en: 'Live GPS Map (LIVE)'),
                      style: _ts(
                          size: 9.5,
                          weight: FontWeight.w800,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Customer Step 3: Create Booking Screen (Date/Time, Photos, 18-Province Address)
  Widget _custStep3BookingFormPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pin 1: Date & Time Row
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month_rounded,
                                size: 13, color: AppTheme.primaryColor),
                            const SizedBox(width: 4),
                            Text('01/12/2026',
                                style: _ts(size: 9.5, weight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFDBA74)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time_filled_rounded,
                                size: 13, color: Color(0xFFEA580C)),
                            const SizedBox(width: 4),
                            Text('09:00-11:00',
                                style: _ts(
                                    size: 9.5,
                                    weight: FontWeight.w800,
                                    color: const Color(0xFFEA580C))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Pin 2: Problem Description + Attach Work-Site Photo Box
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFF93C5FD)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add_a_photo_rounded,
                          size: 16, color: AppTheme.primaryColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppStrings.tr(lang,
                              lo: 'ແນບຮູບໜ້າງານ / ແບບຕົວຢ່າງ',
                              th: 'แนบรูปหน้างาน / แบบตัวอย่าง',
                              en: 'Attach Work-Site / Design Photos'),
                          style: _ts(
                              size: 9.8,
                              weight: FontWeight.w800,
                              color: AppTheme.primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Pin 3: 18 Provinces / 148 Districts Picker
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.place_rounded,
                          size: 14, color: AppTheme.primaryColor),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          AppStrings.locationName(lang,
                              'ບ້ານໂພນສະອາດ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _ts(size: 9.5, weight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 4: Confirm Booking Button
          Row(
            children: [
              _pin(4),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: 'ຢືນຢັນການຈອງບໍລິການ',
                        th: 'ยืนยันการจองบริการ',
                        en: 'Confirm Service Booking'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 10.5,
                        weight: FontWeight.w800,
                        color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Customer Step 4: Live Booking Tracking & Reschedule / WhatsApp Admin
  Widget _custStep4TrackStatusPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header ID + Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('#BK-2026-006',
                    style: _ts(
                        size: 9.5,
                        weight: FontWeight.w800,
                        color: AppTheme.primaryColor)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  AppStrings.tr(lang,
                      lo: '🚗 ກຳລັງເດີນທາງ',
                      th: '🚗 กำลังเดินทาง',
                      en: '🚗 On the Way'),
                  style: _ts(
                      size: 9.5,
                      weight: FontWeight.w800,
                      color: const Color(0xFF15803D)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 1: Live Progress Pipeline
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ລໍຖ້າ ➔ ຮັບງານ ➔ ເດີນທາງ ➔ ກຳລັງສ້ອມ ➔ ສຳເລັດ',
                      th: 'รอรับ ➔ รับงาน ➔ เดินทาง ➔ กำลังซ่อม ➔ สำเร็จ',
                      en: 'Pending ➔ Accepted ➔ On Way ➔ Working ➔ Done',
                    ),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 9.2,
                        weight: FontWeight.w800,
                        color: const Color(0xFF166534)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Pin 2: Technician Phone Info
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.phone_in_talk_rounded,
                          size: 14, color: AppTheme.primaryColor),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${AppStrings.personName(lang, 'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ')} • 020 9988 7766',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _ts(size: 9.5, weight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Pin 3 & Pin 4: Reschedule & WhatsApp Support
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 4),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDBA74)),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '🕒 ປັບເວລານັດ',
                        th: '🕒 ปรับเวลานัด',
                        en: '🕒 Reschedule'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 9.5,
                        weight: FontWeight.w800,
                        color: const Color(0xFFEA580C)),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _pin(4),
              const SizedBox(width: 4),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF4ADE80)),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '💬 WhatsApp ແອັດມິນ',
                        th: '💬 WhatsApp แอดมิน',
                        en: '💬 Admin WhatsApp'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 9.5,
                        weight: FontWeight.w800,
                        color: const Color(0xFF15803D)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Customer Step 5: Payment Simulation (LAO QR, E-Wallet, Cash)
  Widget _custStep5PaymentPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Blue Amount Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.tr(lang,
                      lo: 'ຍອດຕ້ອງຊຳລະ', th: 'ยอดต้องชำระ', en: 'Amount Due'),
                  style: _ts(size: 9.5, color: Colors.white70),
                ),
                Text(
                  AppStrings.formatKip(lang, 120000),
                  style: _ts(
                      size: 12, weight: FontWeight.w900, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),

          // Pin 1: 3 Payment Methods
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Row(
                  children: [
                    _miniPayTab(
                        AppStrings.tr(lang,
                            lo: 'ເງິນສົດ', th: 'เงินสด', en: 'Cash'),
                        false),
                    const SizedBox(width: 4),
                    _miniPayTab('LAO QR', true),
                    const SizedBox(width: 4),
                    _miniPayTab('E-Wallet', false),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Pin 2: Official QR Box
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _pin(2),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.primaryColor, width: 1.6),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('PROFIXLAOS QR',
                          style: _ts(
                              size: 8,
                              weight: FontWeight.w800,
                              color: Colors.white)),
                    ),
                    const Icon(Icons.qr_code_2_rounded,
                        size: 46, color: Color(0xFF0F172A)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Pin 3: Attach Slip Mini Pill
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _pin(3),
                      const SizedBox(width: 4),
                      Text(
                        AppStrings.tr(lang,
                            lo: 'ແນບສະລິບ', th: 'แนบสลิป', en: 'Add Slip'),
                        style: _ts(
                            size: 9.5,
                            weight: FontWeight.w800,
                            color: AppTheme.primaryColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text('BCEL One / LDB',
                      style: _ts(size: 8.8, color: AppTheme.textSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 4: Confirm Payment Button
          Row(
            children: [
              _pin(4),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '✓ ຢືນຢັນການໂອນເງິນ & ຮັບໃບບິນ',
                        th: '✓ ยืนยันการโอนเงิน & รับใบเสร็จ',
                        en: '✓ Confirm Payment & Get Receipt'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 10, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Customer Step 6: Inspect Work & 5-Star Rating
  Widget _custStep6RatingPreview() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pin 1: Completed Badge
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_rounded,
                          size: 15, color: Color(0xFF15803D)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          AppStrings.tr(lang,
                              lo: 'ສ້ອມແປງສຳເລັດແລ້ວ • ກວດຮັບງານ',
                              th: 'ซ่อมแซมสำเร็จแล้ว • ตรวจรับงาน',
                              en: 'Repair Completed • Work Approved'),
                          style: _ts(
                              size: 10,
                              weight: FontWeight.w800,
                              color: const Color(0xFF15803D)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),

          // Pin 2: 5 Stars Row
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFCD34D)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ...List.generate(
                        5,
                        (_) => const Icon(Icons.star_rounded,
                            color: Color(0xFFF59E0B), size: 22),
                      ),
                      const SizedBox(width: 5),
                      Text('5.0',
                          style: _ts(
                              size: 12,
                              weight: FontWeight.w900,
                              color: const Color(0xFFB45309))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 3: Review Comment
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '"ຊ່າງມາຕົງເວລາ ເຮັດວຽກລະອຽດ ສະອາດ ດີຫຼາຍ!"',
                        th: '"ช่างมาตรงเวลา ทำงานละเอียด สะอาด ดีมาก!"',
                        en: '"Punctual, neat, and very professional work!"'),
                    style: _ts(size: 9.5, color: AppTheme.textSecondary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 4: Submit Review Button
          Row(
            children: [
              _pin(4),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '★ ສົ່ງຄະແນນດາວ & ຣີວິວຊ່າງ',
                        th: '★ ส่งคะแนนดาว & รีวิวช่าง',
                        en: '★ Submit Star Rating & Review'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 10, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TECHNICIAN APP SCREEN PREVIEWS (Steps 1 to 6)
  // ===========================================================================
  Widget _buildTechnicianPreview(int idx) {
    switch (idx) {
      case 0:
        return _techStep1RegisterPreview();
      case 1:
        return _techStep2AvailabilityPreview();
      case 2:
        return _techStep3AcceptJobPreview();
      case 3:
        return _techStep4OnTheWayPreview();
      case 4:
        return _techStep5StartRepairPreview();
      default:
        return _techStep6CompleteJobPreview();
    }
  }

  // Technician Step 1: 4-Step Partner Registration Modal
  Widget _techStep1RegisterPreview() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Navy Header + 4-Step Stepper (Pin 1)
          Container(
            padding: const EdgeInsets.all(9),
            color: const Color(0xFF06385B),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB800),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(Icons.build_rounded,
                          size: 14, color: Color(0xFF06385B)),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        AppStrings.tr(lang,
                            lo: 'ສະໝັກເປັນຊ່າງຮ່ວມງານ ProFix Laos',
                            th: 'สมัครเป็นช่างร่วมงาน ProFix Laos',
                            en: 'Technician Partner Registration'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _ts(
                            size: 10,
                            weight: FontWeight.w800,
                            color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _pin(1),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _miniStepDot('1', true),
                          _miniStepDot('2', false),
                          _miniStepDot('3', false),
                          _miniStepDot('4', false),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(9),
            child: Column(
              children: [
                // Pin 2: Personal + Skills Inputs
                Row(
                  children: [
                    _pin(2),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Text(
                          AppStrings.tr(lang,
                              lo: 'ຊື່ຊ່າງ • ເບີໂທ • ໝວດຄວາມຊຳນານ & ລາຄາ',
                              th: 'ชื่อช่าง • เบอร์โทร • หมวดความชำนาญ & ราคา',
                              en: 'Name • Phone • Skills • Area & Price'),
                          style: _ts(size: 9.5, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Pin 3: KYC Upload Box
                Row(
                  children: [
                    _pin(3),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF93C5FD)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.badge_outlined,
                                size: 14, color: AppTheme.primaryColor),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                AppStrings.tr(lang,
                                    lo: 'ອັບໂຫຼດບັດປະຈຳຕົວ / ຢືນຢັນ KYC',
                                    th: 'อัปโหลดบัตรประชาชน / ยืนยัน KYC',
                                    en: 'Upload ID Card / KYC Verification'),
                                style: _ts(
                                    size: 9.5,
                                    weight: FontWeight.w800,
                                    color: AppTheme.primaryColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),

                // Pin 4: Save Draft & Submit
                Row(
                  children: [
                    _pin(4),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0284C7),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          AppStrings.tr(lang,
                              lo: 'ບັນທຶກແບບຮ່າງ / ສົ່ງໃບສະໝັກ >',
                              th: 'บันทึกแบบร่าง / ส่งใบสมัคร >',
                              en: 'Save Draft / Submit Application >'),
                          textAlign: TextAlign.center,
                          style: _ts(
                              size: 9.8,
                              weight: FontWeight.w800,
                              color: Colors.white),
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
    );
  }

  // Technician Step 2: Availability Toggle & Earnings Dashboard
  Widget _techStep2AvailabilityPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pin 1: Green Online Switch Banner
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                _pin(1),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.personName(lang, 'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ'),
                        style: _ts(
                            size: 10.5,
                            weight: FontWeight.w800,
                            color: Colors.white),
                      ),
                      Text(
                        AppStrings.tr(lang,
                            lo: 'ສະຖານະ: ພ້ອມຮັບງານ (ON)',
                            th: 'สถานะ: พร้อมรับงาน (ON)',
                            en: 'Status: Available (ON)'),
                        style: _ts(size: 9, color: const Color(0xFFBBF7D0)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.toggle_on_rounded,
                    color: Color(0xFF86EFAC), size: 32),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Pin 2: KPI Metrics Row
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Row(
                  children: [
                    _miniMetric(
                        '3',
                        AppStrings.tr(lang,
                            lo: 'ຄິວໃໝ່', th: 'คิวใหม่', en: 'New'),
                        const Color(0xFFEA580C)),
                    const SizedBox(width: 5),
                    _miniMetric(
                        '48',
                        AppStrings.tr(lang,
                            lo: 'ປິດງານ', th: 'ปิดงาน', en: 'Done'),
                        AppTheme.primaryColor),
                    const SizedBox(width: 5),
                    _miniMetric(
                        '480K',
                        AppStrings.tr(lang,
                            lo: 'ລາຍໄດ້', th: 'รายได้', en: 'Earned'),
                        AppTheme.successColor),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 3: Edit Profile & Price Button
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFF93C5FD)),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '✎ ແກ້ໄຂຂໍ້ມູນຊ່າງ, ທັກສະ & ລາຄາເລີ່ມຕົ້ນ',
                        th: '✎ แก้ไขข้อมูลช่าง ทักษะ & ราคาเริ่มต้น',
                        en: '✎ Edit Technician Profile, Skills & Pricing'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 9.5,
                        weight: FontWeight.w800,
                        color: AppTheme.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Technician Step 3: Incoming Job Request + Work-Site Photos + Accept
  Widget _techStep3AcceptJobPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pin 1: Incoming Alert Header
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDBA74)),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '🔔 ຄຳຂໍຈອງໃໝ່ #BK-2026-006 (ລໍຖ້າຕອບຮັບ)',
                        th: '🔔 คำขอจองใหม่ #BK-2026-006 (รอตอบรับ)',
                        en: '🔔 New Request #BK-2026-006 (Pending)'),
                    style: _ts(
                        size: 9.5,
                        weight: FontWeight.w800,
                        color: const Color(0xFFC2410C)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 2: Problem Description & Attached Work-Site Photo Thumbnail
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Icon(Icons.photo_library_rounded,
                            size: 18, color: AppTheme.primaryColor),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.tr(lang,
                                  lo: 'ຮູບໜ້າງານທີ່ລູກຄ້າແນບ (ກົດຂະຫຍາຍ)',
                                  th: 'รูปหน้างานที่ลูกค้าแนบ (กดขยาย)',
                                  en: 'Attached Site Photo (Tap to zoom)'),
                              style: _ts(
                                  size: 9.5,
                                  weight: FontWeight.w800,
                                  color: AppTheme.primaryColor),
                            ),
                            Text('01/12/2026 • 09:00 - 11:00',
                                style: _ts(
                                    size: 9, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),

          // Pin 3 (Reject) & Pin 4 (Accept Job)
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 4),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.dangerColor),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '✕ ປະຕິເສດ', th: '✕ ปฏิเสธ', en: '✕ Reject'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 9.8,
                        weight: FontWeight.w800,
                        color: AppTheme.dangerColor),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _pin(4),
              const SizedBox(width: 4),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '✓ ຮັບງານນີ້', th: '✓ รับงานนี้', en: '✓ Accept Job'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 9.8, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Technician Step 4: On the Way to Customer
  Widget _techStep4OnTheWayPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pin 1: Customer Address & Phone
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppStrings.personName(lang, 'ທ້າວ ສົມພອນ ວົງສາ')} • 020 5555 1234',
                        style: _ts(size: 10, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '📍 ${AppStrings.locationName(lang, 'ບ້ານໂພນສະອາດ, ເມືອງໄຊເສດຖາ')}',
                        style: _ts(size: 9.2, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 2: Accepted Status Bar
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '🧰 ກຽມເຄື່ອງມື & ອາໄຫຼ່ໃຫ້ຄົບກ່ອນອອກເດີນທາງ',
                        th: '🧰 เตรียมเครื่องมือ & อะไหล่ให้ครบก่อนออกเดินทาง',
                        en: '🧰 Pack all required tools & parts before leaving'),
                    style: _ts(
                        size: 9.5,
                        weight: FontWeight.w700,
                        color: AppTheme.primaryColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),

          // Pin 3: On the Way Action Button
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '🚗 ກົດປຸ່ມ "ກຳລັງເດີນທາງ (On the Way)"',
                        th: '🚗 กดปุ่ม "กำลังเดินทาง (On the Way)"',
                        en: '🚗 Tap "On the Way" to Notify Customer'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 10, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Technician Step 5: Arrive On-Site & Start Repair Work
  Widget _techStep5StartRepairPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pin 1: Arrive & Start Repair Button
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '🔧 ຮອດໜ້າງານ & ເລີ່ມສ້ອມແປງບ້ານ',
                        th: '🔧 ถึงหน้างาน & เริ่มซ่อมแซมบ้าน',
                        en: '🔧 Arrived On-Site & Start Repair'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 10, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 2: Transparent Price Check
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDBA74)),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '💬 ແຈ້ງອາການຕົວຈິງ & ຕົກລົງລາຄາກັບລູກຄ້າກ່ອນລົງມືສ້ອມ',
                        th: '💬 แจ้งอาการจริง & ตกลงราคากับลูกค้าก่อนลงมือซ่อม',
                        en: '💬 Confirm diagnosis & price transparently before starting'),
                    style: _ts(
                        size: 9.5,
                        weight: FontWeight.w700,
                        color: const Color(0xFFC2410C)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 3: In Progress Badge
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '⚙️ ສະຖານະປັດຈຸບັນ: ກຳລັງດຳເນີນການສ້ອມແປງ (In Progress)',
                        th: '⚙️ สถานะปัจจุบัน: กำลังดำเนินการซ่อม (In Progress)',
                        en: '⚙️ Current Status: In Progress (Repairing & Testing)'),
                    style: _ts(
                        size: 9.5,
                        weight: FontWeight.w800,
                        color: AppTheme.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Technician Step 6: Complete Job, Confirm Cash/Payment & Earn 5-Star Rating
  Widget _techStep6CompleteJobPreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pin 1: Mark Completed Button
          Row(
            children: [
              _pin(1),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '✓ ຢືນຢັນສຳເລັດວຽກ (Completed)',
                        th: '✓ ยืนยันสำเร็จงาน (Completed)',
                        en: '✓ Mark Job Completed'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 10, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),

          // Pin 2: Confirm Payment / Cash Received
          Row(
            children: [
              _pin(2),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEA580C),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    AppStrings.tr(lang,
                        lo: '💵 ຢືນຢັນຮັບເງິນສົດໜ້າງານ / ກວດຮັບຍອດໂອນ',
                        th: '💵 ยืนยันรับเงินสดหน้างาน / ตรวจรับยอดโอน',
                        en: '💵 Confirm Cash / Transfer Payment Received'),
                    textAlign: TextAlign.center,
                    style: _ts(
                        size: 9.6, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pin 3: Earnings + 5 Star Reward Card
          Row(
            children: [
              _pin(3),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFCD34D)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '+${AppStrings.formatKip(lang, 120000)}',
                        style: _ts(
                            size: 11.5,
                            weight: FontWeight.w900,
                            color: AppTheme.successColor),
                      ),
                      const Row(
                        children: [
                          Icon(Icons.star_rounded,
                              size: 15, color: Color(0xFFF59E0B)),
                          Icon(Icons.star_rounded,
                              size: 15, color: Color(0xFFF59E0B)),
                          Icon(Icons.star_rounded,
                              size: 15, color: Color(0xFFF59E0B)),
                          Icon(Icons.star_rounded,
                              size: 15, color: Color(0xFFF59E0B)),
                          Icon(Icons.star_rounded,
                              size: 15, color: Color(0xFFF59E0B)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniCatChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(label,
              style: _ts(size: 9, weight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  Widget _miniPayTab(String label, bool active) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppTheme.primaryColor : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: active ? AppTheme.primaryColor : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: _ts(
            size: 9,
            weight: FontWeight.w800,
            color: active ? Colors.white : AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _miniStepDot(String num, bool active) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: active
            ? const Color(0xFFFFB800)
            : Colors.white.withValues(alpha: 0.18),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          num,
          style: _ts(
            size: 9.5,
            weight: FontWeight.w900,
            color: active ? const Color(0xFF06385B) : Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _miniMetric(String val, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            Text(val,
                style: _ts(size: 11.5, weight: FontWeight.w900, color: color)),
            Text(label, style: _ts(size: 8.5, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}
