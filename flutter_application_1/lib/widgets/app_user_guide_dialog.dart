import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import 'guide_screen_previews.dart';

/// Compact Corner Icon Button ("ຄູ່ມືນຳໃຊ້") placed neatly at the far bottom-left corner
/// of the bottom navigation bar so both Customers and Technicians can open the visual step guide anytime.
class AppUserGuideCornerButton extends StatelessWidget {
  final int initialRoleTab; // 0 = Customer, 1 = Technician

  const AppUserGuideCornerButton({
    super.key,
    this.initialRoleTab = 0,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final isPhone = MediaQuery.sizeOf(context).width < 600;

    // Compact phone version: small round icon + short label so the bottom navigation is not covered
    if (isPhone) {
      return InkWell(
        onTap: () => showAppUserGuideDialog(
          context,
          initialRoleTab: initialRoleTab,
        ),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF1E88E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D47A1).withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                AppStrings.tr(
                  lang,
                  lo: 'ຄູ່ມື',
                  th: 'คู่มือ',
                  en: 'Guide',
                ),
                style: const TextStyle(
                  fontFamily: AppTheme.primaryFontFamily,
                  fontFamilyFallback: AppTheme.fontFallback,
                  color: AppTheme.primaryColor,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Tooltip(
      message: AppStrings.tr(
        lang,
        lo: 'ຄູ່ມືແນະນຳການນຳໃຊ້ແອັບ (ລູກຄ້າ & ຊ່າງ)',
        th: 'คู่มือแนะนำการใช้งานแอป (ลูกค้า & ช่าง)',
        en: 'App User Guide (Customer & Technician)',
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => showAppUserGuideDialog(
            context,
            initialRoleTab: initialRoleTab,
          ),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1E88E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFBFDBFE),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D47A1).withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ຄູ່ມືນຳໃຊ້',
                        th: 'คู่มือใช้งาน',
                        en: 'User Guide',
                      ),
                      style: const TextStyle(
                        fontFamily: AppTheme.primaryFontFamily,
                        fontFamilyFallback: AppTheme.fontFallback,
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ລູກຄ້າ & ຊ່າງ',
                        th: 'ลูกค้า & ช่าง',
                        en: 'Customer & Tech',
                      ),
                      style: const TextStyle(
                        fontFamily: AppTheme.primaryFontFamily,
                        fontFamilyFallback: AppTheme.fontFallback,
                        color: Color(0xFFDBEAFE),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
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
  }
}

/// Opens the Visual Slide-Based User Manual Dialog for ProfixLaos
/// featuring side-by-side numbered instructions (① ② ③ ④) + annotated screen previews
/// for both Customers (Registration -> Payment -> Star Rating)
/// and Technicians (Registration -> Job Completion & Earnings).
Future<void> showAppUserGuideDialog(
  BuildContext context, {
  int initialRoleTab = 0,
}) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => _AppUserGuideDialog(initialRoleTab: initialRoleTab),
  );
}

class _GuideSlideData {
  final int stepNumber;
  final IconData icon;
  final Color accentColor;
  final String titleLo;
  final String titleTh;
  final String titleEn;
  final String summaryLo;
  final String summaryTh;
  final String summaryEn;
  final List<Map<String, String>> steps;
  final String noteLo;
  final String noteTh;
  final String noteEn;

  const _GuideSlideData({
    required this.stepNumber,
    required this.icon,
    required this.accentColor,
    required this.titleLo,
    required this.titleTh,
    required this.titleEn,
    required this.summaryLo,
    required this.summaryTh,
    required this.summaryEn,
    required this.steps,
    required this.noteLo,
    required this.noteTh,
    required this.noteEn,
  });
}

class _AppUserGuideDialog extends StatefulWidget {
  final int initialRoleTab;

  const _AppUserGuideDialog({this.initialRoleTab = 0});

  @override
  State<_AppUserGuideDialog> createState() => _AppUserGuideDialogState();
}

class _AppUserGuideDialogState extends State<_AppUserGuideDialog> {
  late int _selectedRoleTab; // 0 = Customer, 1 = Technician
  int _currentSlideIndex = 0;
  int? _highlightedPin;
  late PageController _pageController;

  // ===========================================================================
  // Customer Visual Manual Slides (6 Steps: Login -> Search -> Book -> Track -> Pay -> Rate)
  // ===========================================================================
  static const List<_GuideSlideData> _customerSlides = [
    _GuideSlideData(
      stepNumber: 1,
      icon: Icons.phonelink_lock_rounded,
      accentColor: Color(0xFF0D47A1),
      titleLo: '1. ລົງທະບຽນ & ເຂົ້າສູ່ລະບົບດ້ວຍເບີໂທ (ລູກຄ້າ)',
      titleTh: '1. ลงทะเบียน & เข้าสู่ระบบด้วยเบอร์โทร (ลูกค้า)',
      titleEn: '1. Register & Sign In with Phone (Customer)',
      summaryLo:
          'ລູກຄ້າສາມາດລົງທະບຽນ ແລະ ເຂົ້າສູ່ລະບົບດ້ວຍເບີໂທລະສັບ (ບໍ່ຕ້ອງໃຊ້ອີເມວ) ພ້ອມລະບົບ OTP:',
      summaryTh:
          'ลูกค้าสามารถลงทะเบียนและเข้าสู่ระบบด้วยเบอร์โทรศัพท์ (ไม่ต้องใช้อีเมล) พร้อมระบบ OTP:',
      summaryEn:
          'Customers sign up and log in using only their phone number with SMS OTP recovery:',
      steps: [
        {
          'lo': 'ເລືອກແຖບ "ຜູ້ຄົ້ນຫາຊ່າງ (ລູກຄ້າ)" ດ້ານເທິງສຸດຂອງໜ້າເຂົ້າສູ່ລະບົບ.',
          'th': 'เลือกแถบ "ผู้ค้นหาช่าง (ลูกค้า)" ด้านบนสุดของหน้าเข้าสู่ระบบ',
          'en': 'Select the "Customer" tab at the top of the Login screen.',
        },
        {
          'lo': 'ປ້ອນເບີໂທລະສັບຂອງທ່ານ (ເຊັ່ນ: 020 5555 1234) ແລະ ລະຫັດຜ່ານ.',
          'th': 'กรอกเบอร์โทรศัพท์ของท่าน (เช่น 020 5555 1234) และรหัสผ่าน',
          'en': 'Enter your mobile phone number (e.g. 020 5555 1234) and password.',
        },
        {
          'lo': 'ກໍລະນີລືມລະຫັດຜ່ານ ກົດປຸ່ມ "ສົ່ງເລກ OTP ເຂົ້າເບີໂທ" ເພື່ອຮັບລະຫັດ 6 ຫຼັກເຂົ້າລະບົບໃໝ່.',
          'th': 'กรณีลืมรหัสผ่าน กดปุ่ม "ส่งรหัส OTP เข้าเบอร์โทร" เพื่อรับรหัส 6 หลักเข้าสู่ระบบใหม่',
          'en': 'Forgot your password? Tap "Send SMS OTP" to verify a 6-digit code and sign in.',
        },
        {
          'lo': 'ກົດປຸ່ມ "ເຂົ້າສູ່ລະບົບ" (ຫຼື ກົດ "ສະໝັກສະມາຊິກໃໝ່" ຖ້າຍັງບໍ່ມີບັນຊີ).',
          'th': 'กดปุ่ม "เข้าสู่ระบบ" (หรือ กด "สมัครสมาชิกใหม่" หากยังไม่มีบัญชี)',
          'en': 'Tap "Sign In" (or tap "Register" if creating a new account).',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ທ່ານສາມາດກົດປ່ຽນພາສາໄດ້ 3 ພາສາ (ລາວ / ໄທ / ອັງກິດ) ຢູ່ແຖບດ້ານເທິງໄດ້ຕະຫຼອດ.',
      noteTh:
          'หมายเหตุ: ท่านสามารถเปลี่ยนภาษาได้ 3 ภาษา (ลาว / ไทย / อังกฤษ) ที่แถบด้านบนได้ตลอด',
      noteEn:
          'Note: You can switch between Lao, Thai, and English anytime from the top language menu.',
    ),
    _GuideSlideData(
      stepNumber: 2,
      icon: Icons.person_search_rounded,
      accentColor: Color(0xFF0284C7),
      titleLo: '2. ຄົ້ນຫາຊ່າງສ້ອມແປງ & ເບິ່ງແຜນທີ່ GPS',
      titleTh: '2. ค้นหาช่างซ่อมแซม & ดูแผนที่ GPS',
      titleEn: '2. Search Technicians & Live GPS Map',
      summaryLo:
          'ຄົ້ນຫາຊ່າງສ້ອມແປງບ້ານມືອາຊີບໄດ້ຕາມຊື່, ໝວດໝູ່ບໍລິການ ແລະ ຕຳແໜ່ງໃກ້ບ້ານ:',
      summaryTh:
          'ค้นหาช่างซ่อมแซมบ้านมืออาชีพได้ตามชื่อ หมวดหมู่บริการ และตำแหน่งใกล้บ้าน:',
      summaryEn:
          'Browse verified home repair technicians by keyword, category, or live GPS distance:',
      steps: [
        {
          'lo': 'ກົດຊ່ອງຄົ້ນຫາດ້ານເທິງ ເພື່ອພິມຊື່ຊ່າງ ຫຼື ອາການເປ່ເພ (ເຊັ່ນ: ໄຟດັບ, ລ້າງແອ, ທໍ່ຮົ່ວ).',
          'th': 'กดช่องค้นหาด้านบน เพื่อพิมพ์ชื่อช่าง หรืออาการเสีย (เช่น ไฟดับ, ล้างแอร์, ท่อรั่ว)',
          'en': 'Tap the search bar to search by technician name, skill, or issue.',
        },
        {
          'lo': 'ເລືອກໝວດໝູ່ຊ່າງ 15 ໝວດໝູ່ (ຊ່າງໄຟຟ້າ, ຊ່າງແອ, ຊ່າງປະປາ, ຊ່າງຈອດເຫຼັກ, ຊ່າງຫຼັງຄາ...).',
          'th': 'เลือกหมวดหมู่ช่าง 15 หมวดหมู่ (ช่างไฟฟ้า, ช่างแอร์, ช่างประปา, ช่างเชื่อมเหล็ก...)',
          'en': 'Select any of the 15 repair categories (Electrical, AC, Plumbing, Welding, etc.).',
        },
        {
          'lo': 'ກວດເບິ່ງຄະແນນດາວ (★), ລາຄາເລີ່ມຕົ້ນ ແລະ ກົດປຸ່ມ "ເບິ່ງຂໍ້ມູນ / ຈອງຊ່າງ".',
          'th': 'ตรวจสอบคะแนนดาว (★) ราคาเริ่มต้น และกดปุ่ม "ดูข้อมูล / จองช่าง"',
          'en': 'Check star ratings (★) and starting price, then tap "View / Book Now".',
        },
        {
          'lo': 'ກົດປຸ່ມສີຂຽວ "ແຜນທີ່ GPS ຊ່າງ (LIVE)" ມຸມຂວາລຸ່ມ ເພື່ອເບິ່ງຊ່າງທີ່ຢູ່ໃກ້ບ້ານແບບສົດໆ.',
          'th': 'กดปุ่มสีเขียว "แผนที่ GPS ช่าง (LIVE)" มุมขวาล่าง เพื่อดูช่างที่อยู่ใกล้บ้านแบบสดๆ',
          'en': 'Tap the green "Live GPS Map" button at bottom-right to locate nearby technicians.',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ຊ່າງທຸກຄົນທີ່ມີເຄື່ອງໝາຍຕິກສີຟ້າ ແມ່ນຜ່ານການຢືນຢັນຕົວຕົນ (KYC) ຈາກລະບົບແລ້ວ.',
      noteTh:
          'หมายเหตุ: ช่างทุกคนที่มีเครื่องหมายถูกสีฟ้า ผ่านการยืนยันตัวตน (KYC) จากระบบแล้ว',
      noteEn:
          'Note: Technicians with a blue checkmark badge are identity-verified (KYC).',
    ),
    _GuideSlideData(
      stepNumber: 3,
      icon: Icons.edit_calendar_rounded,
      accentColor: Color(0xFF1D4ED8),
      titleLo: '3. ຈອງຄິວຊ່າງ, ແນບຮູບໜ້າງານ & ເລືອກທີ່ຢູ່',
      titleTh: '3. จองคิวช่าง, แนบรูปหน้างาน & เลือกที่อยู่',
      titleEn: '3. Schedule Booking, Attach Photos & Address',
      summaryLo:
          'ລະບຸລາຍລະອຽດການນັດໝາຍໃຫ້ຊັດເຈນ ເພື່ອໃຫ້ຊ່າງກຽມເຄື່ອງມື ແລະ ເຂົ້າບໍລິການໄດ້ຕົງເວລາ:',
      summaryTh:
          'ระบุรายละเอียดการนัดหมายให้ชัดเจน เพื่อให้ช่างเตรียมเครื่องมือและเข้าบริการได้ตรงเวลา:',
      summaryEn:
          'Provide your preferred time, work-site photos, and exact address in 4 quick steps:',
      steps: [
        {
          'lo': 'ເລືອກ "ວັນທີນັດຮັບບໍລິການ" ແລະ "ຊ່ວງເວລາ" (ສາມາດກຳນົດໂມງເອງໄດ້ 24 ຊົ່ວໂມງ).',
          'th': 'เลือก "วันที่นัดรับบริการ" และ "ช่วงเวลา" (สามารถกำหนดเวลาเองได้ 24 ชั่วโมง)',
          'en': 'Pick your Service Date and Time Slot (24-hour custom clock supported).',
        },
        {
          'lo': 'ອະທິບາຍອາການເປ່ເພ ແລະ ກົດປຸ່ມ "ແນບຮູບໜ້າງານ / ແບບ" ເພື່ອສົ່ງຮູບຈຸດເປ່ເພ ຫຼື ແບບທີ່ຢາກເຮັດໃຫ້ຊ່າງເບິ່ງ.',
          'th': 'อธิบายอาการเสีย และกดปุ่ม "แนบรูปหน้างาน / แบบ" เพื่อส่งรูปให้ช่างดูล่วงหน้า',
          'en': 'Describe the repair need and tap "Attach Photo / Design" to upload reference images.',
        },
        {
          'lo': 'ກົດເລືອກສະຖານທີ່ບໍລິການ ຄົບ 18 ແຂວງ • 148 ເມືອງ • ບ້ານ ພ້ອມລະບຸຮ່ອມ/ເຮືອນເລກທີ.',
          'th': 'กดเลือกสถานที่บริการ ครบ 18 แขวง • 148 เมือง • บ้าน พร้อมระบุซอย/บ้านเลขที่',
          'en': 'Select your Province, District & Village (18 Provinces / 148 Districts).',
        },
        {
          'lo': 'ເລືອກຊ່ອງທາງຊຳລະເງິນທີ່ຕ້ອງການ ແລ້ວກົດປຸ່ມ "ຢືນຢັນການຈອງບໍລິການ".',
          'th': 'เลือกช่องทางชำระเงินที่ต้องการ แล้วกดปุ่ม "ยืนยันการจองบริการ"',
          'en': 'Select your payment method and tap "Confirm Service Booking".',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ການແນບຮູບໜ້າງານ ຊ່ວຍໃຫ້ຊ່າງກຽມອາໄຫຼ່ ແລະ ເຄື່ອງມືໄດ້ຖືກຕ້ອງຕັ້ງແຕ່ຄັ້ງທຳອິດ.',
      noteTh:
          'หมายเหตุ: การแนบรูปหน้างาน ช่วยให้ช่างเตรียมอะไหล่และเครื่องมือได้ถูกต้องตั้งแต่ครั้งแรก',
      noteEn:
          'Note: Work-site photos help technicians bring the right tools and parts on the first visit.',
    ),
    _GuideSlideData(
      stepNumber: 4,
      icon: Icons.track_changes_rounded,
      accentColor: Color(0xFF0F766E),
      titleLo: '4. ຕິດຕາມສະຖານະການເຮັດວຽກຂອງຊ່າງ',
      titleTh: '4. ติดตามสถานะการทำงานของช่าง',
      titleEn: '4. Track Live Service Progress',
      summaryLo:
          'ເຂົ້າໄປທີ່ແຖບ "ການຈອງ & ຊຳລະເງິນ" ດ້ານລຸ່ມ ເພື່ອຕິດຕາມຄວາມຄືບໜ້າແບບ Real-time:',
      summaryTh:
          'เข้าไปที่แถบ "การจอง & ชำระเงิน" ด้านล่าง เพื่อติดตามความคืบหน้าแบบ Real-time:',
      summaryEn:
          'Open the "Bookings & Pay" tab to track every step of your repair in real time:',
      steps: [
        {
          'lo': 'ຕິດຕາມລຳດັບສະຖານະ: ລໍຖ້າຕອບຮັບ ➔ ຮັບງານແລ້ວ ➔ ກຳລັງເດີນທາງ ➔ ກຳລັງສ້ອມແປງ ➔ ສຳເລັດແລ້ວ.',
          'th': 'ติดตามลำดับสถานะ: รอตอบรับ ➔ รับงานแล้ว ➔ กำลังเดินทาง ➔ กำลังซ่อม ➔ สำเร็จแล้ว',
          'en': 'Watch live progress: Pending ➔ Accepted ➔ On the Way ➔ In Progress ➔ Completed.',
        },
        {
          'lo': 'ກວດເບິ່ງຊື່ ແລະ ເບີໂທລະສັບຂອງຊ່າງຢູ່ໃນບັດການຈອງ ເພື່ອໂທຕິດຕໍ່ສອບຖາມໂດຍກົງ.',
          'th': 'ดูชื่อและเบอร์โทรศัพท์ของช่างอยู่ในบัตรการจอง เพื่อโทรติดต่อสอบถามโดยตรง',
          'en': 'View the technician’s name and phone number directly on the booking card.',
        },
        {
          'lo': 'ຖ້າບໍ່ສະດວກເວລາເດີມ ສາມາດກົດປຸ່ມ "ປັບເວລາ" ເພື່ອເລື່ອນວັນ-ເວລານັດໝາຍໄດ້.',
          'th': 'หากไม่สะดวกเวลาเดิม สามารถกดปุ่ม "ปรับเวลา" เพื่อเลื่อนวัน-เวลานัดหมายได้',
          'en': 'Need to adjust your schedule? Tap "Reschedule" to pick a new date or time.',
        },
        {
          'lo': 'ຫາກຕ້ອງການຄວາມຊ່ວຍເຫຼືອດ່ວນ ກົດໄອຄອນ WhatsApp ມຸມຂວາລຸ່ມ ເພື່ອແຊັດຫາແອັດມິນ (020 5843 1562).',
          'th': 'หากต้องการความช่วยเหลือด่วน กดไอคอน WhatsApp มุมขวาล่าง เพื่อแชทหาแอดมิน (020 5843 1562)',
          'en': 'Need quick help? Tap the bottom-right WhatsApp icon to chat with Admin (020 5843 1562).',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ທ່ານສາມາດຍົກເລີກການຈອງໄດ້ກ່ອນທີ່ຊ່າງຈະເລີ່ມດຳເນີນການສ້ອມແປງ.',
      noteTh:
          'หมายเหตุ: ท่านสามารถยกเลิกการจองได้ก่อนที่ช่างจะเริ่มดำเนินการซ่อมแซม',
      noteEn:
          'Note: You can cancel a booking anytime before the technician begins work.',
    ),
    _GuideSlideData(
      stepNumber: 5,
      icon: Icons.qr_code_scanner_rounded,
      accentColor: Color(0xFF15803D),
      titleLo: '5. ຊຳລະຄ່າບໍລິການ (LAO QR / E-Wallet / ເງິນສົດ)',
      titleTh: '5. ชำระค่าบริการ (LAO QR / E-Wallet / เงินสด)',
      titleEn: '5. Pay Securely (LAO QR / E-Wallet / Cash)',
      summaryLo:
          'ລະບົບຮອງຮັບການຊຳລະເງິນທີ່ສະດວກປອດໄພ 3 ຊ່ອງທາງ ພ້ອມໃບບິນດິຈິຕອລ:',
      summaryTh:
          'ระบบรองรับการชำระเงินที่สะดวกปลอดภัย 3 ช่องทาง พร้อมใบเสร็จดิจิทัล:',
      summaryEn:
          'Pay effortlessly using any of the 3 supported payment options with instant digital receipts:',
      steps: [
        {
          'lo': 'ເລືອກຊ່ອງທາງຊຳລະ: "ເງິນສົດໜ້າງານ", "ໂອນທະນາຄານ / LAO QR" ຫຼື "E-Wallet" (M-Money / U-Money / OnePay).',
          'th': 'เลือกช่องทางชำระ: "เงินสดหน้างาน", "โอนธนาคาร / LAO QR" หรือ "E-Wallet"',
          'en': 'Select Cash on Site, Bank Transfer / LAO QR, or E-Wallet (M-Money / U-Money / OnePay).',
        },
        {
          'lo': 'ສຳລັບ LAO QR ໃຫ້ສະແກນ QR Code ດ້ວຍແອັບທະນາຄານ (BCEL One / LDB Trust) ຕາມຍອດເງິນທີ່ສະແດງ.',
          'th': 'สำหรับ LAO QR ให้สแกน QR Code ด้วยแอปธนาคาร (BCEL One / LDB Trust) ตามยอดเงินที่แสดง',
          'en': 'For LAO QR, scan the official QR Code using BCEL One or LDB Trust.',
        },
        {
          'lo': 'ກົດແນບຮູບສະລິບໂອນເງິນ (Optional) ເພື່ອເກັບໄວ້ເປັນຫຼັກຖານອ້າງອີງ.',
          'th': 'กดแนบรูปสลิปโอนเงิน (Optional) เพื่อเก็บไว้เป็นหลักฐานอ้างอิง',
          'en': 'Optionally attach your transfer slip image for your transaction record.',
        },
        {
          'lo': 'ກົດປຸ່ມສີຂຽວ "ຢືນຢັນການໂອນເງິນ" ແລ້ວລະບົບຈະອອກໃບບິນເກັບໄວ້ໃນແຖບ "ປະຫວັດຊຳລະເງິນ".',
          'th': 'กดปุ่มสีเขียว "ยืนยันการโอนเงิน" แล้วระบบจะออกใบเสร็จเก็บไว้ในแถบ "ประวัติชำระเงิน"',
          'en': 'Tap the green Confirm button to generate and store your digital Payment Receipt.',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ຖ້າເລືອກຈ່າຍ "ເງິນສົດໜ້າງານ" ທ່ານຈະຈ່າຍເງິນໃຫ້ຊ່າງຫຼັງຈາກວຽກສ້ອມແປງສຳເລັດແລ້ວ.',
      noteTh:
          'หมายเหตุ: หากเลือกจ่าย "เงินสดหน้างาน" ท่านจะจ่ายเงินให้ช่างหลังจากงานซ่อมเสร็จแล้ว',
      noteEn:
          'Note: For On-Site Cash, payment is collected only after the repair is completed.',
    ),
    _GuideSlideData(
      stepNumber: 6,
      icon: Icons.star_rounded,
      accentColor: Color(0xFFD97706),
      titleLo: '6. ກວດຮັບງານ & ໃຫ້ຄະແນນດາວຊ່າງ (⭐⭐⭐⭐⭐)',
      titleTh: '6. ตรวจรับงาน & ให้คะแนนดาวช่าง (⭐⭐⭐⭐⭐)',
      titleEn: '6. Inspect Work & Rate Your Technician (⭐⭐⭐⭐⭐)',
      summaryLo:
          'ຫຼັງຊ່າງສ້ອມແປງສຳເລັດແລ້ວ ກວດສອບຄວາມຮຽບຮ້ອຍ ແລະ ໃຫ້ຄະແນນດາວຄວາມພໍໃຈ:',
      summaryTh:
          'หลังช่างซ่อมแซมสำเร็จแล้ว ตรวจสอบความเรียบร้อย และให้คะแนนดาวความพึงพอใจ:',
      summaryEn:
          'Once your repair is done, verify quality and leave a star rating for the technician:',
      steps: [
        {
          'lo': 'ກວດສອບອຸປະກອນທີ່ສ້ອມແປງວ່າໃຊ້ງານໄດ້ປົກກະຕິ ແລະ ໜ້າງານສະອາດຮຽບຮ້ອຍ (ສະຖານະ Completed).',
          'th': 'ตรวจสอบอุปกรณ์ที่ซ่อมว่าใช้งานได้ปกติ และหน้างานสะอาดเรียบร้อย (สถานะ Completed)',
          'en': 'Verify the repair works smoothly and the area is clean (status: Completed).',
        },
        {
          'lo': 'ເລືອກໃຫ້ຄະແນນດາວຕັ້ງແຕ່ 1 ຫາ 5 ດາວ (⭐⭐⭐⭐⭐) ຕາມຄວາມພໍໃຈໃນການບໍລິການ.',
          'th': 'เลือกให้คะแนนดาวตั้งแต่ 1 ถึง 5 ดาว (⭐⭐⭐⭐⭐) ตามความพึงพอใจในการบริการ',
          'en': 'Tap to rate from 1 to 5 stars (⭐⭐⭐⭐⭐) based on service quality.',
        },
        {
          'lo': 'ຂຽນຄຳຕິຊົມ ຫຼື ຄຳແນະນຳສັ້ນໆ ເພື່ອຊ່ວຍໃຫ້ລູກຄ້າຄົນອື່ນຕັດສິນໃຈງ່າຍຂຶ້ນ.',
          'th': 'เขียนคำติชม หรือคำแนะนำสั้นๆ เพื่อช่วยให้ลูกค้าคนอื่นตัดสินใจง่ายขึ้น',
          'en': 'Write a brief review to help other homeowners choose trusted technicians.',
        },
        {
          'lo': 'ກົດ "ສົ່ງຄະແນນດາວ & ຣີວິວຊ່າງ" — ສຳເລັດຄົບວົງຈອນການໃຊ້ງານສຳລັບລູກຄ້າ!',
          'th': 'กด "ส่งคะแนนดาว & รีวิวช่าง" — สำเร็จครบวงจรการใช้งานสำหรับลูกค้า!',
          'en': 'Tap "Submit Star Rating & Review" — that completes the full Customer workflow!',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ຄະແນນດາວຂອງທ່ານມີຄຸນຄ່າຫຼາຍ ໃນການຊ່ວຍຮັກສາມາດຕະຖານຊ່າງມືອາຊີບຂອງ ProfixLaos.',
      noteTh:
          'หมายเหตุ: คะแนนดาวของท่านมีคุณค่ามาก ในการช่วยรักษามาตรฐานช่างมืออาชีพของ ProfixLaos',
      noteEn:
          'Note: Your honest ratings help keep ProfixLaos service standards high for everyone.',
    ),
  ];

  // ===========================================================================
  // Technician Visual Manual Slides (6 Steps: 4-Step Register -> Online -> Accept -> Travel -> Repair -> Complete)
  // ===========================================================================
  static const List<_GuideSlideData> _technicianSlides = [
    _GuideSlideData(
      stepNumber: 1,
      icon: Icons.badge_rounded,
      accentColor: Color(0xFF06385B),
      titleLo: '1. ລົງທະບຽນສະໝັກເປັນຊ່າງຮ່ວມງານ (4 ຂັ້ນຕອນ)',
      titleTh: '1. ลงทะเบียนสมัครเป็นช่างร่วมงาน (4 ขั้นตอน)',
      titleEn: '1. Register as a Technician Partner (4 Steps)',
      summaryLo:
          'ຊ່າງສ້ອມແປງສາມາດສະໝັກເຂົ້າຮ່ວມງານຟຣີ 100% ຜ່ານແບບຟອມມາດຕະຖານ 4 ຂັ້ນຕອນ:',
      summaryTh:
          'ช่างซ่อมแซมสามารถสมัครเข้าร่วมงานฟรี 100% ผ่านแบบฟอร์มมาตรฐาน 4 ขั้นตอน:',
      summaryEn:
          'Technicians join ProfixLaos 100% free via our standardized 4-step registration modal:',
      steps: [
        {
          'lo': 'ຕິດຕາມແຖບ 4 ຂັ້ນຕອນ: (1) ຂໍ້ມູນສ່ວນຕົວ ➔ (2) ຄວາມຊຳນານ ➔ (3) ພື້ນທີ່ & ລາຄາ ➔ (4) ຢືນຢັນຕົວຕົນ.',
          'th': 'ทำตามแถบ 4 ขั้นตอน: (1) ข้อมูลส่วนตัว ➔ (2) ความชำนาญ ➔ (3) พื้นที่ & ราคา ➔ (4) ยืนยันตัวตน',
          'en': 'Follow the 4-step bar: (1) Personal Info ➔ (2) Skills ➔ (3) Area & Price ➔ (4) KYC.',
        },
        {
          'lo': 'ປ້ອນຊື່ຊ່າງ/ຮ້ານ, ເບີໂທ, ອີເມວ, ເລືອກໝວດຊ່າງ, ປີປະສົບການ, ເມືອງທີ່ຮັບງານ ແລະ ລາຄາເລີ່ມຕົ້ນ.',
          'th': 'กรอกชื่อช่าง/ร้าน เบอร์โทร อีเมล เลือกหมวดงาน ปีประสบการณ์ เมืองที่รับงาน และราคาเริ่มต้น',
          'en': 'Fill in your name/shop, contact info, categories, experience, service area, and base fee.',
        },
        {
          'lo': 'ອັບໂຫຼດຮູບບັດປະຈຳຕົວ / ສຳມະໂນຄົວ (KYC) ແລະ ຮູບຜົນງານ ເພື່ອສ້າງຄວາມເຊື່ອໝັ້ນໃຫ້ລູກຄ້າ.',
          'th': 'อัปโหลดรูปบัตรประชาชน / สำเนาทะเบียนบ้าน (KYC) และรูปผลงาน เพื่อสร้างความเชื่อมั่นให้ลูกค้า',
          'en': 'Upload your ID/KYC document and past portfolio photos to earn customer trust.',
        },
        {
          'lo': 'ກົດ "ສົ່ງໃບສະໝັກ" (ຫຼື ກົດ "ບັນທຶກແບບຮ່າງ" ເພື່ອກັບມາຕື່ມຂໍ້ມູນຕໍ່ພາຍຫຼັງ).',
          'th': 'กด "ส่งใบสมัคร" (หรือ กด "บันทึกแบบร่าง" เพื่อกลับมาเติมข้อมูลต่อภายหลัง)',
          'en': 'Tap "Submit Application" (or "Save Draft" to continue anytime later).',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ເມື່ອສົ່ງໃບສະໝັກແລ້ວ ລາຍຊື່ຊ່າງຈະຖືກເພີ່ມເຂົ້າໃນລະບົບຄົ້ນຫາຂອງ ProfixLaos ທັນທີ.',
      noteTh:
          'หมายเหตุ: เมื่อส่งใบสมัครแล้ว รายชื่อช่างจะถูกเพิ่มเข้าในระบบค้นหาของ ProfixLaos ทันที',
      noteEn:
          'Note: Upon submission, your technician profile is registered directly into ProfixLaos.',
    ),
    _GuideSlideData(
      stepNumber: 2,
      icon: Icons.toggle_on_rounded,
      accentColor: Color(0xFF15803D),
      titleLo: '2. ເປີດສະຖານະ "ພ້ອມຮັບງານ" & ຈັດການໂປຣໄຟລ໌',
      titleTh: '2. เปิดสถานะ "พร้อมรับงาน" & จัดการโปรไฟล์',
      titleEn: '2. Go Online ("Available") & Manage Profile',
      summaryLo:
          'ເຂົ້າສູ່ໜ້າຫຼັກຊ່າງ (Technician Dashboard) ເພື່ອຄວບຄຸມສະຖານະຮັບງານ ແລະ ເບິ່ງສະຫຼຸບລາຍໄດ້:',
      summaryTh:
          'เข้าสู่หน้าหลักช่าง (Technician Dashboard) เพื่อควบคุมสถานะรับงานและดูสรุปรายได้:',
      summaryEn:
          'Use the Technician Dashboard to manage your online status, stats, and profile details:',
      steps: [
        {
          'lo': 'ເປີດສະວິດສີຂຽວ "ພ້ອມຮັບງານ (Available)" ເພື່ອໃຫ້ລູກຄ້າເຫັນທ່ານໃນໜ້າຄົ້ນຫາ ແລະ ແຜນທີ່ GPS.',
          'th': 'เปิดสวิตช์สีเขียว "พร้อมรับงาน (Available)" เพื่อให้ลูกค้าเห็นท่านในหน้าค้นหาและแผนที่ GPS',
          'en': 'Switch the green "Available" toggle ON to appear in customer search and Live GPS.',
        },
        {
          'lo': 'ກວດເບິ່ງສະຖິຕິ: ຈຳນວນຄິວງານໃໝ່, ງານທີ່ປິດສຳເລັດແລ້ວ ແລະ ຍອດລາຍໄດ້ສະສົມທັງໝົດ.',
          'th': 'ตรวจสอบสถิติ: จำนวนคิวงานใหม่ งานที่ปิดสำเร็จแล้ว และยอดรายได้สะสมทั้งหมด',
          'en': 'Monitor your live KPI cards: incoming requests, completed jobs, and total earnings.',
        },
        {
          'lo': 'ສາມາດກົດ "ແກ້ໄຂຂໍ້ມູນຊ່າງ" ເພື່ອປ່ຽນຮູບໂປຣໄຟລ໌, ເພີ່ມທັກສະ ຫຼື ປັບລາຄາເລີ່ມຕົ້ນໄດ້ຕະຫຼອດ.',
          'th': 'สามารถกด "แก้ไขข้อมูลช่าง" เพื่อเปลี่ยนรูปโปรไฟล์ เพิ่มทักษะ หรือปรับราคาเริ่มต้นได้ตลอด',
          'en': 'Tap "Edit Technician Details" anytime to update your photo, skills, or base price.',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ຖ້າຊ່າງຕິດພາລະກິດ ຫຼື ພັກຜ່ອນ ໃຫ້ປິດສະວິດພ້ອມຮັບງານໄວ້ຊົ່ວຄາວ.',
      noteTh:
          'หมายเหตุ: หากช่างติดภารกิจหรือพักผ่อน ให้ปิดสวิตช์พร้อมรับงานไว้ชั่วคราว',
      noteEn:
          'Note: Toggle availability OFF whenever you are resting or fully booked.',
    ),
    _GuideSlideData(
      stepNumber: 3,
      icon: Icons.notifications_active_rounded,
      accentColor: Color(0xFF0D47A1),
      titleLo: '3. ກວດສອບຄຳຂໍຈອງໃໝ່ & ກົດຮັບງານ',
      titleTh: '3. ตรวจสอบคำขอจองใหม่ & กดรับงาน',
      titleEn: '3. Review Incoming Request & Accept Job',
      summaryLo:
          'ເມື່ອລູກຄ້າຈອງເຂົ້າມາ ໃຫ້ກວດລາຍລະອຽດໜ້າງານກ່ອນກົດຕອບຮັບ:',
      summaryTh:
          'เมื่อลูกค้าจองเข้ามา ให้ตรวจรายละเอียดหน้างานก่อนกดตอบรับ:',
      summaryEn:
          'Review every new booking request and its attached site photos before accepting:',
      steps: [
        {
          'lo': 'ກວດເບິ່ງການແຈ້ງເຕືອນຄຳຂໍຈອງໃໝ່ (#BK-...) ໃນແຖບ "ຮັບງານໃໝ່" ຂອງຊ່າງ.',
          'th': 'ตรวจสอบการแจ้งเตือนคำขอจองใหม่ (#BK-...) ในแถบ "รับงานใหม่" ของช่าง',
          'en': 'Check new booking alerts (#BK-...) under the "Incoming Jobs" tab.',
        },
        {
          'lo': 'ອ່ານອາການເປ່ເພ, ວັນ-ເວລານັດ ແລະ ກົດຂະຫຍາຍເບິ່ງ "ຮູບໜ້າງານ / ແບບ" ທີ່ລູກຄ້າແນບມາ.',
          'th': 'อ่านอาการเสีย วัน-เวลานัด และกดขยายดู "รูปหน้างาน / แบบ" ที่ลูกค้าแนบมา',
          'en': 'Read the problem details, schedule, and tap attached work-site photos to inspect.',
        },
        {
          'lo': 'ຖ້າບໍ່ສະດວກ ຫຼື ເຄື່ອງມືບໍ່ພ້ອມ ສາມາດກົດ "ປະຕິເສດ" ເພື່ອໃຫ້ລູກຄ້າເລືອກຊ່າງທ່ານອື່ນໄດ້ໄວ.',
          'th': 'หากไม่สะดวกหรือเครื่องมือไม่พร้อม สามารถกด "ปฏิเสธ" เพื่อให้ลูกค้าเลือกช่างท่านอื่นได้ไว',
          'en': 'If unavailable, tap "Reject" promptly so the customer can book another technician.',
        },
        {
          'lo': 'ຖ້າພ້ອມໃຫ້ບໍລິການ ກົດປຸ່ມສີຂຽວ "ຮັບງານນີ້" (ລະບົບປ້ອງກັນຄິວຊ້ອນອັດຕະໂນມັດ).',
          'th': 'หากพร้อมให้บริการ กดปุ่มสีเขียว "รับงานนี้" (ระบบป้องกันคิวซ้อนอัตโนมัติ)',
          'en': 'Ready to take the job? Tap "Accept Job" (auto double-booking protection included).',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ການກົດຮັບງານໄວພາຍໃນ 5–10 ນາທີ ຊ່ວຍສ້າງຄວາມປະທັບໃຈໃຫ້ລູກຄ້າຕັ້ງແຕ່ທຳອິດ.',
      noteTh:
          'หมายเหตุ: การกดรับงานไวภายใน 5–10 นาที ช่วยสร้างความประทับใจให้ลูกค้าตั้งแต่แรก',
      noteEn:
          'Note: Responding within 5–10 minutes greatly boosts booking success and trust.',
    ),
    _GuideSlideData(
      stepNumber: 4,
      icon: Icons.directions_car_rounded,
      accentColor: Color(0xFF0284C7),
      titleLo: '4. ກຽມເຄື່ອງມື & ກົດ "ກຳລັງເດີນທາງ"',
      titleTh: '4. เตรียมเครื่องมือ & กด "กำลังเดินทาง"',
      titleEn: '4. Prepare Tools & Tap "On the Way"',
      summaryLo:
          'ກ່ອນອອກເດີນທາງໄປບ້ານລູກຄ້າ ໃຫ້ກວດທີ່ຢູ່ ແລະ ອັບເດດສະຖານະໃຫ້ລູກຄ້າຮູ້:',
      summaryTh:
          'ก่อนออกเดินทางไปบ้านลูกค้า ให้ตรวจที่อยู่และอัปเดตสถานะให้ลูกค้ารู้:',
      summaryEn:
          'Check the customer’s address, pack your tools, and notify them before heading out:',
      steps: [
        {
          'lo': 'ເປີດແຖບ "ວຽກຂອງຂ້ອຍ" ເພື່ອກວດເບິ່ງທີ່ຢູ່ (ບ້ານ/ເມືອງ/ແຂວງ) ແລະ ໂທຢືນຢັນເສັ້ນທາງກັບລູກຄ້າ.',
          'th': 'เปิดแถบ "งานของฉัน" เพื่อตรวจดูที่อยู่ (บ้าน/เมือง/แขวง) และโทรยืนยันเส้นทางกับลูกค้า',
          'en': 'Open "My Jobs" to review the full address and call the customer for directions.',
        },
        {
          'lo': 'ກຽມເຄື່ອງມືຊ່າງ ແລະ ອາໄຫຼ່ໃຫ້ຄົບຖ້ວນຕາມຮູບໜ້າງານທີ່ລູກຄ້າສົ່ງມາ.',
          'th': 'เตรียมเครื่องมือช่างและอะไหล่ให้ครบถ้วนตามรูปหน้างานที่ลูกค้าส่งมา',
          'en': 'Pack all required tools and parts based on the customer’s attached photos.',
        },
        {
          'lo': 'ກົດປຸ່ມ "ກຳລັງເດີນທາງ (On the Way)" ເພື່ອແຈ້ງເຕືອນໃຫ້ລູກຄ້າກຽມພ້ອມຕ້ອນຮັບ.',
          'th': 'กดปุ่ม "กำลังเดินทาง (On the Way)" เพื่อแจ้งเตือนให้ลูกค้าเตรียมพร้อมต้อนรับ',
          'en': 'Tap "On the Way" so the customer knows you are heading to their home.',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ການໄປຮອດຕົງຕາມເວລານັດໝາຍ ເປັນປັດໄຈສຳຄັນທີ່ເຮັດໃຫ້ລູກຄ້າໃຫ້ຄະແນນ 5 ດາວ.',
      noteTh:
          'หมายเหตุ: การไปถึงตรงตามเวลานัดหมาย เป็นปัจจัยสำคัญที่ทำให้ลูกค้าให้คะแนน 5 ดาว',
      noteEn:
          'Note: Arriving on time is the #1 key to earning 5-star reviews.',
    ),
    _GuideSlideData(
      stepNumber: 5,
      icon: Icons.handyman_rounded,
      accentColor: Color(0xFFEA580C),
      titleLo: '5. ຮອດໜ້າງານ & ເລີ່ມດຳເນີນການສ້ອມແປງ',
      titleTh: '5. ถึงหน้างาน & เริ่มดำเนินการซ่อมแซม',
      titleEn: '5. Arrive On-Site & Start Repair Work',
      summaryLo:
          'ເມື່ອຮອດບ້ານລູກຄ້າ ໃຫ້ກົດເລີ່ມງານ ແລະ ແຈ້ງລາຄາຢ່າງໂປ່ງໃສກ່ອນລົງມືສ້ອມ:',
      summaryTh:
          'เมื่อถึงบ้านลูกค้า ให้กดเริ่มงานและแจ้งราคาอย่างโปร่งใสก่อนลงมือซ่อม:',
      summaryEn:
          'Start the job upon arrival, confirm pricing transparently, and complete repairs safely:',
      steps: [
        {
          'lo': 'ກົດປຸ່ມ "ຮອດໜ້າງານ & ເລີ່ມສ້ອມແປງບ້ານ" ເພື່ອບັນທຶກເວລາເລີ່ມຕົ້ນເຮັດວຽກ.',
          'th': 'กดปุ่ม "ถึงหน้างาน & เริ่มซ่อมแซมบ้าน" เพื่อบันทึกเวลาเริ่มต้นทำงาน',
          'en': 'Tap "Arrived On-Site & Start Repair" to log your arrival and begin.',
        },
        {
          'lo': 'ກວດເຊັກອາການຕົວຈິງ ແລະ ແຈ້ງຄ່າອາໄຫຼ່/ຄ່າແຮງໃຫ້ລູກຄ້າຕົກລົງຢ່າງຊັດເຈນກ່ອນລົງມືສ້ອມ.',
          'th': 'ตรวจเช็คอาการจริง และแจ้งค่าอะไหล่/ค่าแรงให้ลูกค้าตกลงอย่างชัดเจนก่อนลงมือซ่อม',
          'en': 'Inspect the actual issue and agree clearly on any parts or labor fees first.',
        },
        {
          'lo': 'ດຳເນີນການສ້ອມແປງ (In Progress) ຢ່າງປອດໄພ, ທົດສອບການໃຊ້ງານ ແລະ ເກັບມ້ຽນໜ້າງານໃຫ້ສະອາດ.',
          'th': 'ดำเนินการซ่อมแซม (In Progress) อย่างปลอดภัย ทดสอบการใช้งาน และเก็บกวาดหน้างานให้สะอาด',
          'en': 'Perform the repair safely, test functionality, and leave the area clean.',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ຄວາມໂປ່ງໃສເລື່ອງລາຄາ ແລະ ຄວາມລະອຽດຮອບຄອບ ຊ່ວຍໃຫ້ລູກຄ້າກັບມາໃຊ້ບໍລິການຊ້ຳ.',
      noteTh:
          'หมายเหตุ: ความโปร่งใสเรื่องราคา และความละเอียดรอบคอบ ช่วยให้ลูกค้ากลับมาใช้บริการซ้ำ',
      noteEn:
          'Note: Honest pricing and neat workmanship drive repeat customers and referrals.',
    ),
    _GuideSlideData(
      stepNumber: 6,
      icon: Icons.task_alt_rounded,
      accentColor: Color(0xFF15803D),
      titleLo: '6. ປິດງານສຳເລັດ, ຮັບເງິນ & ສະສົມຄະແນນດາວ',
      titleTh: '6. ปิดงานสำเร็จ, รับเงิน & สะสมคะแนนดาว',
      titleEn: '6. Complete Job, Collect Payment & Earn Stars',
      summaryLo:
          'ຂັ້ນຕອນສຸດທ້າຍຂອງຊ່າງ ເພື່ອປິດງານຢ່າງສົມບູນ ແລະ ບັນທຶກລາຍໄດ້ເຂົ້າລະບົບ:',
      summaryTh:
          'ขั้นตอนสุดท้ายของช่าง เพื่อปิดงานอย่างสมบูรณ์ และบันทึกรายได้เข้าระบบ:',
      summaryEn:
          'Close out the completed job, confirm payment, and build your 5-star reputation:',
      steps: [
        {
          'lo': 'ຫຼັງລູກຄ້າກວດຮັບງານຮຽບຮ້ອຍແລ້ວ ກົດປຸ່ມສີຂຽວ "ຢືນຢັນສຳເລັດວຽກ (Completed)".',
          'th': 'หลังลูกค้าตรวจรับงานเรียบร้อยแล้ว กดปุ่มสีเขียว "ยืนยันสำเร็จงาน (Completed)"',
          'en': 'After customer approval, tap the green "Mark Job Completed" button.',
        },
        {
          'lo': 'ກວດຮັບຍອດໂອນ QR / E-Wallet ຫຼື ກົດປຸ່ມສີສົ້ມ "ຢືນຢັນຮັບເງິນສົດໜ້າງານແລ້ວ" ຖ້າລູກຄ້າຈ່າຍສົດ.',
          'th': 'ตรวจรับยอดโอน QR / E-Wallet หรือกดปุ่มสีส้ม "ยืนยันรับเงินสดหน้างานแล้ว" หากลูกค้าจ่ายสด',
          'en': 'Verify QR/Wallet payment or tap "Confirm Cash Received On-Site" for cash jobs.',
        },
        {
          'lo': 'ລະບົບຈະບັນທຶກລາຍໄດ້ເຂົ້າ Dashboard ອັດຕະໂນມັດ ພ້ອມຮັບຄະແນນດາວ 5⭐ ຈາກລູກຄ້າ!',
          'th': 'ระบบจะบันทึกรายได้เข้า Dashboard อัตโนมัติ พร้อมรับคะแนนดาว 5⭐ จากลูกค้า!',
          'en': 'Earnings update automatically on your Dashboard along with 5⭐ customer reviews!',
        },
      ],
      noteLo:
          'ໝາຍເຫດ: ຊ່າງທີ່ມີຄະແນນ 4.8–5.0 ດາວ ຈະຖືກແນະນຳຢູ່ອັນດັບຕົ້ນໆ ໃນໜ້າຄົ້ນຫາຂອງລູກຄ້າ!',
      noteTh:
          'หมายเหตุ: ช่างที่มีคะแนน 4.8–5.0 ดาว จะถูกแนะนำอยู่อันดับต้นๆ ในหน้าค้นหาของลูกค้า!',
      noteEn:
          'Note: Top-rated technicians (4.8–5.0★) are featured at the top of customer search!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedRoleTab = widget.initialRoleTab.clamp(0, 1);
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<_GuideSlideData> get _activeSlides =>
      _selectedRoleTab == 0 ? _customerSlides : _technicianSlides;

  void _switchRoleTab(int newTab) {
    if (_selectedRoleTab == newTab) return;
    setState(() {
      _selectedRoleTab = newTab;
      _currentSlideIndex = 0;
      _highlightedPin = null;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  void _goToSlide(int index) {
    if (index < 0 || index >= _activeSlides.length) return;
    setState(() {
      _currentSlideIndex = index;
      _highlightedPin = null;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final slides = _activeSlides;
    final currentSlide = slides[_currentSlideIndex];
    final isFirst = _currentSlideIndex == 0;
    final isLast = _currentSlideIndex == slides.length - 1;
    final screenSize = MediaQuery.of(context).size;
    final dialogHeight = (screenSize.height * 0.88).clamp(540.0, 760.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 940,
          maxHeight: dialogHeight,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // 1. Top Royal-Blue Banner Header + Role Switcher Tabs
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF06385B),
                      Color(0xFF0D47A1),
                      Color(0xFF1976D2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB800),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Color(0xFF06385B),
                            size: 24,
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
                                  lo: 'ຄູ່ມືແນະນຳການນຳໃຊ້ ProfixLaos (ພ້ອມພາບປະກອບແຕ່ລະຂັ້ນຕອນ)',
                                  th: 'คู่มือแนะนำการใช้งาน ProfixLaos (พร้อมภาพประกอบแต่ละขั้นตอน)',
                                  en: 'ProfixLaos Visual User Guide (Illustrated Step-by-Step)',
                                ),
                                style: const TextStyle(
                                  fontFamily: AppTheme.primaryFontFamily,
                                  fontFamilyFallback: AppTheme.fontFallback,
                                  color: Colors.white,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  height: 1.35,
                                ),
                              ),
                              Text(
                                AppStrings.tr(
                                  lang,
                                  lo: 'ກົດໝາຍເລກ ① ② ③ ④ ເພື່ອເບິ່ງຕຳແໜ່ງປຸ່ມເທິງພາບໜ້າຈໍແອັບໄດ້ທັນທີ',
                                  th: 'กดหมายเลข ① ② ③ ④ เพื่อดูตำแหน่งปุ่มบนภาพหน้าจอแอปได้ทันที',
                                  en: 'Tap any numbered step ① ② ③ ④ to highlight its exact button on the screen preview',
                                ),
                                style: const TextStyle(
                                  fontFamily: AppTheme.primaryFontFamily,
                                  fontFamilyFallback: AppTheme.fontFallback,
                                  color: Color(0xFFDBEAFE),
                                  fontSize: 11.8,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: AppStrings.tr(
                            lang,
                            lo: 'ປິດ',
                            th: 'ปิด',
                            en: 'Close',
                          ),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Segmented Role Switcher: Customer vs Technician
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _RoleTabButton(
                              icon: Icons.person_rounded,
                              label: AppStrings.tr(
                                lang,
                                lo: 'ຄູ່ມືລູກຄ້າ: ລົງທະບຽນ ➔ ຊຳລະເງິນ & ໃຫ້ດາວ (6 ຂັ້ນຕອນ)',
                                th: 'คู่มือลูกค้า: ลงทะเบียน ➔ ชำระเงิน & ให้ดาว (6 ขั้นตอน)',
                                en: 'Customer Guide: Register ➔ Pay & Rate (6 Steps)',
                              ),
                              isSelected: _selectedRoleTab == 0,
                              onTap: () => _switchRoleTab(0),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _RoleTabButton(
                              icon: Icons.engineering_rounded,
                              label: AppStrings.tr(
                                lang,
                                lo: 'ຄູ່ມືຊ່າງ: ລົງທະບຽນ ➔ ປິດງານສຳເລັດ (6 ຂັ້ນຕອນ)',
                                th: 'คู่มือช่าง: ลงทะเบียน ➔ ปิดงานสำเร็จ (6 ขั้นตอน)',
                                en: 'Technician Guide: Register ➔ Complete Job (6 Steps)',
                              ),
                              isSelected: _selectedRoleTab == 1,
                              onTap: () => _switchRoleTab(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Step Progress Strip (Clickable Steps 1..6)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                color: const Color(0xFFF0F7FF),
                child: Row(
                  children: [
                    Text(
                      '${AppStrings.tr(lang, lo: 'ສະໄລ້ທີ', th: 'สไลด์ที่', en: 'Slide')} ${_currentSlideIndex + 1} / ${slides.length}',
                      style: const TextStyle(
                        fontFamily: AppTheme.primaryFontFamily,
                        fontFamilyFallback: AppTheme.fontFallback,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryColor,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Row(
                        children: List.generate(slides.length, (i) {
                          final active = i == _currentSlideIndex;
                          final passed = i < _currentSlideIndex;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => _goToSlide(i),
                              child: Container(
                                height: 7,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 2.5),
                                decoration: BoxDecoration(
                                  color: active
                                      ? currentSlide.accentColor
                                      : passed
                                          ? AppTheme.primaryLight
                                              .withValues(alpha: 0.55)
                                          : const Color(0xFFCBD5E1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Swipeable Visual Manual Slides (Left: ①②③④ Steps | Right: Annotated App Screen)
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (idx) {
                    setState(() {
                      _currentSlideIndex = idx;
                      _highlightedPin = null;
                    });
                  },
                  itemBuilder: (ctx, index) {
                    return _VisualManualSlidePage(
                      roleTab: _selectedRoleTab,
                      stepIndex: index,
                      slide: slides[index],
                      lang: lang,
                      highlightedPin: _highlightedPin,
                      onHighlightPin: (pin) {
                        setState(() {
                          _highlightedPin = _highlightedPin == pin ? null : pin;
                        });
                      },
                    );
                  },
                ),
              ),

              // 4. Bottom Navigation Bar (< Back | Interactive Dots | Next >)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: isFirst
                          ? null
                          : () => _goToSlide(_currentSlideIndex - 1),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      label: Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ກັບຄືນ',
                          th: 'ย้อนกลับ',
                          en: 'Back',
                        ),
                        style: const TextStyle(
                          fontFamily: AppTheme.primaryFontFamily,
                          fontFamilyFallback: AppTheme.fontFallback,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(slides.length, (i) {
                        final isActive = i == _currentSlideIndex;
                        return GestureDetector(
                          onTap: () => _goToSlide(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isActive ? 22 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? currentSlide.accentColor
                                  : const Color(0xFFCBD5E1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        );
                      }),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (!isLast) {
                          _goToSlide(_currentSlideIndex + 1);
                        } else if (_selectedRoleTab == 0) {
                          _switchRoleTab(1);
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentSlide.accentColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(
                        !isLast
                            ? Icons.chevron_right_rounded
                            : _selectedRoleTab == 0
                                ? Icons.engineering_rounded
                                : Icons.check_circle_rounded,
                        size: 19,
                      ),
                      label: Text(
                        !isLast
                            ? AppStrings.tr(
                                lang,
                                lo: 'ຂັ້ນຕອນຖັດໄປ',
                                th: 'ขั้นตอนถัดไป',
                                en: 'Next Step',
                              )
                            : _selectedRoleTab == 0
                                ? AppStrings.tr(
                                    lang,
                                    lo: 'ເບິ່ງຄູ່ມືຊ່າງ',
                                    th: 'ดูคู่มือช่าง',
                                    en: 'Tech Guide',
                                  )
                                : AppStrings.tr(
                                    lang,
                                    lo: 'ເຂົ້າໃຈແລ້ວ',
                                    th: 'เข้าใจแล้ว',
                                    en: 'Done',
                                  ),
                        style: const TextStyle(
                          fontFamily: AppTheme.primaryFontFamily,
                          fontFamilyFallback: AppTheme.fontFallback,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleTabButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTabButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected ? AppTheme.primaryColor : Colors.white,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.primaryFontFamily,
                  fontFamilyFallback: AppTheme.fontFallback,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? AppTheme.primaryColor : Colors.white,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Visual Manual Slide Page styled like a clean step-by-step handbook:
/// - Blue section header bar (e.g. "1. ລົງທະບຽນ & ເຂົ້າສູ່ລະບົບດ້ວຍເບີໂທ")
/// - Side-by-side on wide screens: Left = ① ② ③ ④ numbered steps | Right = Annotated App Screen Preview
/// - Stacked cleanly on narrow mobile screens
/// - Bottom Note Box ("ໝາຍເຫດ: ...")
class _VisualManualSlidePage extends StatelessWidget {
  final int roleTab;
  final int stepIndex;
  final _GuideSlideData slide;
  final AppLanguage lang;
  final int? highlightedPin;
  final ValueChanged<int> onHighlightPin;

  const _VisualManualSlidePage({
    required this.roleTab,
    required this.stepIndex,
    required this.slide,
    required this.lang,
    required this.highlightedPin,
    required this.onHighlightPin,
  });

  @override
  Widget build(BuildContext context) {
    final title = AppStrings.tr(
      lang,
      lo: slide.titleLo,
      th: slide.titleTh,
      en: slide.titleEn,
    );
    final summary = AppStrings.tr(
      lang,
      lo: slide.summaryLo,
      th: slide.summaryTh,
      en: slide.summaryEn,
    );
    final note = AppStrings.tr(
      lang,
      lo: slide.noteLo,
      th: slide.noteTh,
      en: slide.noteEn,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 660;

        final stepsListWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.play_arrow_rounded,
                    size: 18, color: slide.accentColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ຂັ້ນຕອນການປະຕິບັດ (ກົດໝາຍເລກເພື່ອເບິ່ງຈຸດເທິງພາບ):',
                      th: 'ขั้นตอนการปฏิบัติ (กดหมายเลขเพื่อดูจุดบนภาพ):',
                      en: 'Step-by-Step Instructions (Tap number to highlight):',
                    ),
                    style: TextStyle(
                      fontFamily: AppTheme.primaryFontFamily,
                      fontFamilyFallback: AppTheme.fontFallback,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: slide.accentColor,
                      decoration: TextDecoration.underline,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...List.generate(slide.steps.length, (i) {
              final pinNum = i + 1;
              final isSelected = highlightedPin == pinNum;
              final stepText = AppStrings.tr(
                lang,
                lo: slide.steps[i]['lo']!,
                th: slide.steps[i]['th']!,
                en: slide.steps[i]['en']!,
              );

              return GestureDetector(
                onTap: () => onHighlightPin(pinNum),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFDC2626)
                          : const Color(0xFFE2E8F0),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: GuideCalloutPin(
                          number: pinNum,
                          highlighted: isSelected,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          stepText,
                          style: const TextStyle(
                            fontFamily: AppTheme.primaryFontFamily,
                            fontFamilyFallback: AppTheme.fontFallback,
                            fontSize: 13.2,
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );

        final previewWidget = GuideScreenPreviewFrame(
          roleTab: roleTab,
          stepIndex: stepIndex,
          lang: lang,
          highlightedPin: highlightedPin,
          onPinTap: onHighlightPin,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Clean Blue Section Banner (like reference manual header bar)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      slide.accentColor,
                      slide.accentColor.withValues(alpha: 0.85),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(slide.icon, color: Colors.white, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontFamily: AppTheme.primaryFontFamily,
                          fontFamilyFallback: AppTheme.fontFallback,
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          height: 1.38,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Overview description line
              Text(
                summary,
                style: const TextStyle(
                  fontFamily: AppTheme.primaryFontFamily,
                  fontFamilyFallback: AppTheme.fontFallback,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                  height: 1.48,
                ),
              ),
              const SizedBox(height: 14),

              // Main Visual Manual Area: Left Steps + Right Annotated Screen Preview
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: stepsListWidget),
                    const SizedBox(width: 18),
                    Expanded(flex: 12, child: previewWidget),
                  ],
                )
              else ...[
                previewWidget,
                const SizedBox(height: 16),
                stepsListWidget,
              ],

              const SizedBox(height: 10),

              // Bottom Note Box ("ໝາຍເຫດ: ...")
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_rounded,
                      color: AppTheme.primaryColor,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        note,
                        style: const TextStyle(
                          fontFamily: AppTheme.primaryFontFamily,
                          fontFamilyFallback: AppTheme.fontFallback,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E3A8A),
                          height: 1.48,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
