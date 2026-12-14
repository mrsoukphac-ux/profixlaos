import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/technician_provider.dart';
import '../screens/customer/customer_bookings_screen.dart';
import '../screens/profile/profile_screen.dart';
import 'all_functions_hub_dialog.dart';
import 'app_user_guide_dialog.dart';
import 'contact_admin_whatsapp_widget.dart';
import 'live_gps_tracking_section.dart';
import 'user_avatar.dart';

/// Slide-out Side Menu Drawer in a Clean White & Blue Theme matching ProfixLaos brand colors:
/// - Clean white/soft-blue background (`#FFFFFF` / `#F8FAFC`)
/// - Rounded-square profile avatar with royal blue border + Phone number (`2055551234`) & User Name
/// - Highlighted Blue Gradient Active Pill Button for `ໜ້າຫຼັກ` (Home) with `>` arrow
/// - `ກ່ຽວກັບແອັບ` (About App) + Quick access items (`ການຈອງ & ປະຫວັດຊຳລະເງິນ`, `ແຜນທີ່ GPS ຊ່າງ`, `ສູນລວມຟັງຊັ່ນທັງໝົດ`, `ຕິດຕໍ່ຜູ້ດູແລລະບົບ`)
/// - Bottom section separated by a thin divider with `ລຶບບັນຊີ` (Delete Account) and `ອອກຈາກລະບົບ` (Logout)
class ProFixSideDrawer extends StatelessWidget {
  final VoidCallback? onSelectHome;

  const ProFixSideDrawer({
    super.key,
    this.onSelectHome,
  });

  String _formatDisplayPhone(String rawPhone) {
    final digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('856') && digits.length > 5) {
      return digits.substring(3);
    }
    if (digits.startsWith('020') && digits.length >= 10) {
      return digits.substring(1); // e.g. 2055551234 / 2058431562
    }
    return rawPhone.trim().isNotEmpty ? rawPhone.trim() : '2058431562';
  }

  void _showAboutAppDialog(BuildContext context, AppLanguage lang) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: AppTheme.primaryColor.withValues(alpha: 0.18),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.primaryLight],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.handyman_rounded,
                color: Colors.white,
                size: 22,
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
                      lo: 'ກ່ຽວກັບແອັບ ProfixLaos',
                      th: 'เกี่ยวกับแอป ProfixLaos',
                      en: 'About ProfixLaos App',
                    ),
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Version 2.0.0 • Soutsaka Institute of Technology',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11.5,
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
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ຫົວຂໍ້ບົດຈົບຊັ້ນ:\n"ແອັບພີເຄຊັ້ນ ProfixLaos ສຳລັບຄົ້ນຫາຊ່າງ, ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ"',
                    th: 'หัวข้อวิทยานิพนธ์:\n"แอปพลิเคชัน ProfixLaos สำหรับค้นหาช่าง, จองการบริการช่างซ่อมแซมบ้าน"',
                    en: 'Thesis Project:\n"ProfixLaos Application for Finding and Booking Home Repair Technicians"',
                  ),
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.tr(
                  lang,
                  lo: '• ຄົ້ນຫາຊ່າງສ້ອມແປງບ້ານມືອາຊີບ 15 ໝວດໝູ່ ຄົບ 18 ແຂວງ 148 ເມືອງ\n'
                      '• ແນບຮູບໜ້າງານ ຫຼື ແບບຕົວຢ່າງທີ່ຕ້ອງການເຮັດ\n'
                      '• ຕິດຕາມພິກັດ GPS ຊ່າງສົດໆ ແລະ ຊຳລະຜ່ານ LAO QR / E-Wallet / ເງິນສົດ\n'
                      '• ຮອງຮັບການປ່ຽນພາສາ 3 ພາສາ (ລາວ, ໄທ, ອັງກິດ)\n'
                      '• ຕິດຕໍ່ຜູ້ດູແລລະບົບ WhatsApp: 020 5843 1562',
                  th: '• ค้นหาช่างซ่อมแซมบ้านมืออาชีพ 15 หมวดหมู่ ครบ 18 แขวง 148 เมือง\n'
                      '• แนบรูปหน้างาน หรือ แบบตัวอย่างที่ต้องการทำ\n'
                      '• ติดตามพิกัด GPS ช่างสดๆ และ ชำระผ่าน LAO QR / E-Wallet / เงินสด\n'
                      '• รองรับการเปลี่ยนภาษา 3 ภาษา (ลาว, ไทย, อังกฤษ)\n'
                      '• ติดต่อผู้ดูแลระบบ WhatsApp: 020 5843 1562',
                  en: '• Find verified home repair technicians across 15 categories, 18 provinces & 148 districts\n'
                      '• Attach work-site or design reference photos\n'
                      '• Live GPS technician tracking & LAO QR / E-Wallet / Cash payments\n'
                      '• Trilingual support (Lao, Thai, English)\n'
                      '• Admin WhatsApp Support: 020 5843 1562',
                ),
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12.5,
                  height: 1.5,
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppStrings.tr(lang, lo: 'ປິດ', th: 'ปิด', en: 'Close'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    AppLanguage lang,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.person_remove_outlined,
              color: Color(0xFFDC2626),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ຢືນຢັນການລຶບບັນຊີ',
                  th: 'ยืนยันการลบบัญชี',
                  en: 'Confirm Delete Account',
                ),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          AppStrings.tr(
            lang,
            lo: 'ທ່ານຕ້ອງການລຶບບັນຊີຜູ້ໃຊ້ນີ້ ແລະ ອອກຈາກລະບົບແທ້ບໍ?',
            th: 'ท่านต้องการลบบัญชีผู้ใช้นี้ และ ออกจากระบบใช่หรือไม่?',
            en: 'Are you sure you want to delete this account and sign out?',
          ),
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              AppStrings.tr(lang, lo: 'ຍົກເລີກ', th: 'ยกเลิก', en: 'Cancel'),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.person_remove_rounded, size: 18),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ລຶບບັນຊີ',
                th: 'ลบบัญชี',
                en: 'Delete Account',
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      Navigator.of(context).pop();
      final auth = context.read<AuthProvider>();
      await auth.deleteCurrentAccount();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.tr(
                lang,
                lo: 'ລຶບບັນຊີຜູ້ໃຊ້ສຳເລັດແລ້ວ',
                th: 'ลบบัญชีผู้ใช้สำเร็จแล้ว',
                en: 'Account deleted successfully',
              ),
            ),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    }
  }

  Future<void> _confirmLogout(BuildContext context, AppLanguage lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: AppTheme.primaryColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ຢືນຢັນອອກຈາກລະບົບ',
                  th: 'ยืนยันออกจากระบบ',
                  en: 'Confirm Logout',
                ),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          AppStrings.tr(
            lang,
            lo: 'ທ່ານຕ້ອງການອອກຈາກລະບົບ ProfixLaos ແທ້ບໍ?',
            th: 'ท่านต้องการออกจากระบบ ProfixLaos ใช่หรือไม่?',
            en: 'Are you sure you want to log out of ProfixLaos?',
          ),
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              AppStrings.tr(lang, lo: 'ຍົກເລີກ', th: 'ยกเลิก', en: 'Cancel'),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ອອກຈາກລະບົບ',
                th: 'ออกจากระบบ',
                en: 'Logout',
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      Navigator.of(context).pop();
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final techProvider = context.watch<TechnicianProvider>();
    final user = auth.currentUser;
    final lang = auth.language;

    final techProfile = user?.role == UserRole.technician
        ? techProvider.getTechnicianById(user?.technicianId ?? 'tech_01')
        : null;
    final avatarUrl = user?.avatarUrl ?? techProfile?.avatarUrl;
    final displayPhone = _formatDisplayPhone(user?.phone ?? '020 5843 1562');
    final displayName =
        user != null ? AppStrings.personName(lang, user.name) : 'ProfixLaos';

    return Drawer(
      width: 305,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(22)),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF0F7FF),
              Colors.white,
              Color(0xFFF8FAFC),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Top User Profile Header (Clean White/Blue Card with Rounded Square Avatar + Phone Number)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFBFDBFE),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Rounded-square avatar frame with Royal Blue outer border + soft blue inner box
                        Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppTheme.primaryLight,
                              width: 1.6,
                            ),
                          ),
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFDBEAFE), Color(0xFFEFF6FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFF93C5FD),
                                width: 1.2,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: (avatarUrl != null &&
                                    avatarUrl.trim().isNotEmpty)
                                ? UserAvatar(
                                    avatarUrl: avatarUrl,
                                    fallbackText: user?.name ?? 'U',
                                    radius: 27,
                                  )
                                : const Icon(
                                    Icons.person_rounded,
                                    color: AppTheme.primaryColor,
                                    size: 34,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayPhone,
                                style: const TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. Active Blue Gradient Button: "ໜ້າຫຼັກ" (Home) with '>' chevron
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.of(context).pop();
                    if (onSelectHome != null) {
                      onSelectHome!();
                    } else if (user?.role != UserRole.customer) {
                      auth.switchRole(UserRole.customer);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryColor, AppTheme.primaryLight],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.home_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ໜ້າຫຼັກ',
                              th: 'หน้าหลัก',
                              en: 'Home',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // 3. Secondary Menu Items ("ກ່ຽວກັບແອັບ" + Helpful Quick Actions in Blue/Slate)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _DrawerMenuTile(
                      icon: Icons.info_outline_rounded,
                      label: AppStrings.tr(
                        lang,
                        lo: 'ກ່ຽວກັບແອັບ',
                        th: 'เกี่ยวกับแอป',
                        en: 'About App',
                      ),
                      onTap: () => _showAboutAppDialog(context, lang),
                    ),
                    _DrawerMenuTile(
                      icon: Icons.menu_book_rounded,
                      label: AppStrings.tr(
                        lang,
                        lo: 'ຄູ່ມືແນະນຳການນຳໃຊ້ແອັບ',
                        th: 'คู่มือแนะนำการใช้งานแอป',
                        en: 'App User Guide (Slides)',
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        showAppUserGuideDialog(
                          context,
                          initialRoleTab:
                              user?.role == UserRole.technician ? 1 : 0,
                        );
                      },
                    ),
                    _DrawerMenuTile(
                      icon: Icons.calendar_month_outlined,
                      label: AppStrings.tr(
                        lang,
                        lo: 'ການຈອງ & ປະຫວັດຊຳລະເງິນ',
                        th: 'การจอง & ประวัติชำระเงิน',
                        en: 'My Bookings & Payments',
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CustomerBookingsScreen(),
                          ),
                        );
                      },
                    ),
                    _DrawerMenuTile(
                      icon: Icons.location_on_outlined,
                      label: AppStrings.tr(
                        lang,
                        lo: 'ແຜນທີ່ GPS ຊ່າງ (LIVE)',
                        th: 'แผนที่ GPS ช่าง (LIVE)',
                        en: 'Live Technician GPS Map',
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        showLiveGpsTrackingModal(context);
                      },
                    ),
                    _DrawerMenuTile(
                      icon: Icons.grid_view_rounded,
                      label: AppStrings.tr(
                        lang,
                        lo: 'ສູນລວມຟັງຊັ່ນທັງໝົດ',
                        th: 'ศูนย์รวมฟังก์ชันทั้งหมด',
                        en: 'All Functions Hub',
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        showAllFunctionsHubDialog(context);
                      },
                    ),
                    _DrawerMenuTile(
                      icon: Icons.support_agent_rounded,
                      label: AppStrings.tr(
                        lang,
                        lo: 'ຕິດຕໍ່ຜູ້ດູແລລະບົບ (WhatsApp)',
                        th: 'ติดต่อผู้ดูแลระบบ (WhatsApp)',
                        en: 'Contact Admin (WhatsApp)',
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        showContactAdminWhatsappDialog(context);
                      },
                    ),
                  ],
                ),
              ),

              // 4. Bottom Divider + "ລຶບບັນຊີ" (Delete Account) & "ອອກຈາກລະບົບ" (Logout)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  color: AppTheme.primaryColor.withValues(alpha: 0.14),
                  height: 1,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _DrawerDestructiveTile(
                  icon: Icons.person_remove_outlined,
                  color: const Color(0xFFE11D48),
                  bgColor: const Color(0xFFFFF1F2),
                  label: AppStrings.tr(
                    lang,
                    lo: 'ລຶບບັນຊີ',
                    th: 'ลบบัญชี',
                    en: 'Delete Account',
                  ),
                  onTap: () => _confirmDeleteAccount(context, lang),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
                child: _DrawerDestructiveTile(
                  icon: Icons.logout_rounded,
                  color: AppTheme.primaryColor,
                  bgColor: const Color(0xFFEFF6FF),
                  label: AppStrings.tr(
                    lang,
                    lo: 'ອອກຈາກລະບົບ',
                    th: 'ออกจากระบบ',
                    en: 'Logout',
                  ),
                  onTap: () => _confirmLogout(context, lang),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerMenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerDestructiveTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _DrawerDestructiveTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 22,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
