import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/technician_provider.dart';
import 'all_functions_hub_dialog.dart';
import 'live_gps_tracking_section.dart';
import 'rate_technician_dialog.dart';
import 'user_avatar.dart';

/// Reusable Top-Right AppBar & Sub-Header Controls showing:
/// - "ຟັງຊັ່ນລວມ" button
/// - Theme Mode pill ("☀️ ໂໝດແຈ້ງ / 🌙 ໂໝດມືດ")
/// - User Avatar + Name + Green Role Dot ("🟢 ລູກຄ້າ / ຊ່າງ / Admin")
/// - Soft-pink "ອອກຈາກລະບົບ" (Power Icon) Logout button matching the requested design
class TopAccountLogoutBar extends StatelessWidget {
  final bool showFunctionsHubButton;

  const TopAccountLogoutBar({
    super.key,
    this.showFunctionsHubButton = true,
  });

  Future<void> _confirmAndLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.power_settings_new_rounded, color: Color(0xFFE11D48)),
            SizedBox(width: 8),
            Text('ຢືນຢັນອອກຈາກລະບົບ'),
          ],
        ),
        content: const Text('ທ່ານຕ້ອງການອອກຈາກລະບົບ ProfixLaos ແທ້ບໍ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ຍົກເລີກ'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.power_settings_new_rounded, size: 18),
            label: const Text('ອອກຈາກລະບົບ'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final techProvider = context.watch<TechnicianProvider>();
    final user = auth.currentUser;
    if (user == null) return const SizedBox.shrink();

    final techProfile = user.role == UserRole.technician
        ? techProvider.getTechnicianById(user.technicianId ?? 'tech_01')
        : null;
    final avatarUrl = user.avatarUrl ?? techProfile?.avatarUrl;
    final lang = auth.language;

    // Always use compact non-overlapping bar on Android/iOS phones (even in Chrome Desktop-site mode)
    // or narrow windows (< 1100px). Full wide desktop bar stays unchanged on PC!
    final isMobilePlatform =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (isMobilePlatform || MediaQuery.sizeOf(context).width < 1100) {
      return _buildCompactBar(context, auth, user, avatarUrl, lang);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!showFunctionsHubButton) ...[
          Tooltip(
            message: AppStrings.tr(
              lang,
              lo: 'ກັບໄປໜ້າແລກ (ໜ້າຫຼັກຄົ້ນຫາຊ່າງ)',
              th: 'กลับหน้าแรก (ค้นหาช่าง)',
              en: 'Back to Home Screen',
            ),
            child: TextButton.icon(
              onPressed: () => auth.switchRole(UserRole.customer),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.home_rounded, size: 17),
              label: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ກັບໄປໜ້າແລກ',
                  th: 'กลับหน้าแรก',
                  en: 'Home',
                ),
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
        if (showFunctionsHubButton) ...[
          Tooltip(
            message: AppStrings.tr(
              lang,
              lo: 'ເປີດແຜນທີ່ GPS ຊ່າງສົດໆ (Live GPS Map)',
              th: 'เปิดแผนที่ GPS ช่างสดๆ',
              en: 'Open Live GPS Technician Map',
            ),
            child: TextButton.icon(
              onPressed: () => showLiveGpsTrackingModal(context),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor:
                    const Color(0xFF10B981).withValues(alpha: 0.28),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: const Color(0xFF34D399).withValues(alpha: 0.5),
                  ),
                ),
              ),
              icon: const Icon(
                Icons.location_on_rounded,
                size: 16,
                color: Color(0xFF6EE7B7),
              ),
              label: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ແຜນທີ່ GPS',
                  th: 'แผนที่ GPS',
                  en: 'GPS Map',
                ),
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton.icon(
            onPressed: () => showAllFunctionsHubDialog(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.grid_view_rounded, size: 16),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ຟັງຊັ່ນລວມ',
                th: 'ฟังก์ชันรวม',
                en: 'All Tools',
              ),
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 6),
        ],

        // Customer Notification Bell (🔔 alerts when technician completes a job -> Rate Technician!)
        if (user.role == UserRole.customer) ...[
          const CustomerNotificationBellButton(),
          const SizedBox(width: 6),
        ],

        // 3-Language Selector Dropdown (Lao / Thai / Eng with Flag Icon)
        LanguageSelectorButton(
          currentLanguage: lang,
          onLanguageChanged: (newLang) => auth.setLanguage(newLang),
          darkBackground: true,
        ),
        const SizedBox(width: 4),

        // Role Switcher Icon
        PopupMenuButton<UserRole>(
          tooltip: AppStrings.tr(
            lang,
            lo: 'ສະຫຼັບບົດບາດ (Demo)',
            th: 'สลับบทบาท (Demo)',
            en: 'Switch Role (Demo)',
          ),
          icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
          onSelected: (role) => auth.switchRole(role),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: UserRole.customer,
              child: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ໂໝດລູກຄ້າ (Customer)',
                  th: 'โหมดลูกค้า (Customer)',
                  en: 'Customer Mode',
                ),
              ),
            ),
            PopupMenuItem(
              value: UserRole.technician,
              child: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ໂໝດຊ່າງ / ຜູ້ໃຫ້ບໍລິການ (Technician)',
                  th: 'โหมดช่างซ่อม (Technician)',
                  en: 'Technician Mode',
                ),
              ),
            ),
            PopupMenuItem(
              value: UserRole.admin,
              child: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ໂໝດຜູ້ດູແລລະບົບ (Admin)',
                  th: 'โหมดผู้ดูแลระบบ (Admin)',
                  en: 'Admin Mode',
                ),
              ),
            ),
          ],
        ),

        // User Profile Pill + Pink Logout Button
        Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar with pink/blue ring (Tap to open Slide-out Account Side Drawer)
              InkWell(
                onTap: () {
                  final scaffoldState = Scaffold.maybeOf(context);
                  if (scaffoldState != null && scaffoldState.hasDrawer) {
                    scaffoldState.openDrawer();
                  }
                },
                borderRadius: BorderRadius.circular(14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFE11D48), Color(0xFF0284C7)],
                        ),
                      ),
                      child: UserAvatar(
                        avatarUrl: avatarUrl,
                        fallbackText: user.name,
                        radius: 15,
                      ),
                    ),
                    const SizedBox(width: 7),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 92),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.personName(lang, user.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  AppStrings.roleShortLabel(
                                      lang, user.role.value),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textSecondary,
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
              const SizedBox(width: 8),

              // Pink Logout Button ("ອອກຈາກລະບົບ" + Power Icon)
              InkWell(
                onTap: () => _confirmAndLogout(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFECDD3),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ອອກຈາກລະບົບ',
                          th: 'ออกจากระบบ',
                          en: 'Logout',
                        ),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFE11D48),
                        ),
                      ),
                      const SizedBox(height: 1),
                      const Icon(
                        Icons.power_settings_new_rounded,
                        size: 16,
                        color: Color(0xFFE11D48),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Compact phone layout: [Home (admin/tech pages)] [🔔] [Avatar] [⋮ More Menu]
  Widget _buildCompactBar(
    BuildContext context,
    AuthProvider auth,
    UserModel user,
    String? avatarUrl,
    AppLanguage lang,
  ) {
    PopupMenuItem<String> menuItem(
      String value,
      IconData icon,
      String label, {
      Color? color,
      Widget? leading,
      bool selected = false,
    }) {
      return PopupMenuItem<String>(
        value: value,
        height: 44,
        child: Row(
          children: [
            leading ??
                Icon(icon, size: 20, color: color ?? AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: color ?? AppTheme.textPrimary,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_rounded,
                size: 18,
                color: AppTheme.successColor,
              ),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!showFunctionsHubButton)
          IconButton(
            tooltip: AppStrings.tr(
              lang,
              lo: 'ກັບໄປໜ້າແລກ',
              th: 'กลับหน้าแรก',
              en: 'Home',
            ),
            visualDensity: VisualDensity.compact,
            onPressed: () => auth.switchRole(UserRole.customer),
            icon: const Icon(Icons.home_rounded, color: Colors.white),
          ),

        // Customer Notification Bell stays visible on phones
        if (user.role == UserRole.customer) ...[
          const CustomerNotificationBellButton(),
          const SizedBox(width: 4),
        ],

        // Small avatar (tap to open side drawer)
        InkWell(
          onTap: () {
            final scaffoldState = Scaffold.maybeOf(context);
            if (scaffoldState != null && scaffoldState.hasDrawer) {
              scaffoldState.openDrawer();
            }
          },
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFE11D48), Color(0xFF0284C7)],
              ),
            ),
            child: UserAvatar(
              avatarUrl: avatarUrl,
              fallbackText: user.name,
              radius: 14,
            ),
          ),
        ),

        // "⋮" More menu containing every other top-bar function
        PopupMenuButton<String>(
          tooltip: AppStrings.tr(
            lang,
            lo: 'ເມນູເພີ່ມເຕີມ',
            th: 'เมนูเพิ่มเติม',
            en: 'More',
          ),
          icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          onSelected: (value) {
            switch (value) {
              case 'gps':
                showLiveGpsTrackingModal(context);
                break;
              case 'tools':
                showAllFunctionsHubDialog(context);
                break;
              case 'lang_lo':
                auth.setLanguage(AppLanguage.lo);
                break;
              case 'lang_th':
                auth.setLanguage(AppLanguage.th);
                break;
              case 'lang_en':
                auth.setLanguage(AppLanguage.en);
                break;
              case 'role_customer':
                auth.switchRole(UserRole.customer);
                break;
              case 'role_technician':
                auth.switchRole(UserRole.technician);
                break;
              case 'role_admin':
                auth.switchRole(UserRole.admin);
                break;
              case 'logout':
                _confirmAndLogout(context);
                break;
            }
          },
          itemBuilder: (_) => [
            // Account header (non-selectable)
            PopupMenuItem<String>(
              enabled: false,
              height: 40,
              child: Text(
                '${AppStrings.personName(lang, user.name)} • ${AppStrings.roleShortLabel(lang, user.role.value)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            const PopupMenuDivider(),
            if (showFunctionsHubButton) ...[
              menuItem(
                'gps',
                Icons.location_on_rounded,
                AppStrings.tr(lang,
                    lo: 'ແຜນທີ່ GPS ຊ່າງ', th: 'แผนที่ GPS ช่าง', en: 'Live GPS Map'),
                color: const Color(0xFF047857),
              ),
              menuItem(
                'tools',
                Icons.grid_view_rounded,
                AppStrings.tr(lang,
                    lo: 'ຟັງຊັ່ນລວມ', th: 'ฟังก์ชันรวม', en: 'All Tools'),
              ),
              const PopupMenuDivider(),
            ],
            menuItem(
              'lang_lo',
              Icons.language,
              'ພາສາລາວ (Lao)',
              leading: const CountryFlagIcon(
                  language: AppLanguage.lo, width: 22, height: 15),
              selected: lang == AppLanguage.lo,
            ),
            menuItem(
              'lang_th',
              Icons.language,
              'ภาษาไทย (Thai)',
              leading: const CountryFlagIcon(
                  language: AppLanguage.th, width: 22, height: 15),
              selected: lang == AppLanguage.th,
            ),
            menuItem(
              'lang_en',
              Icons.language,
              'English',
              leading: const CountryFlagIcon(
                  language: AppLanguage.en, width: 22, height: 15),
              selected: lang == AppLanguage.en,
            ),
            const PopupMenuDivider(),
            menuItem(
              'role_customer',
              Icons.person_rounded,
              AppStrings.tr(lang,
                  lo: 'ໂໝດລູກຄ້າ', th: 'โหมดลูกค้า', en: 'Customer Mode'),
              selected: user.role == UserRole.customer,
            ),
            menuItem(
              'role_technician',
              Icons.engineering_rounded,
              AppStrings.tr(lang,
                  lo: 'ໂໝດຊ່າງ', th: 'โหมดช่าง', en: 'Technician Mode'),
              selected: user.role == UserRole.technician,
            ),
            menuItem(
              'role_admin',
              Icons.admin_panel_settings_rounded,
              AppStrings.tr(lang,
                  lo: 'ໂໝດ Admin', th: 'โหมด Admin', en: 'Admin Mode'),
              selected: user.role == UserRole.admin,
            ),
            const PopupMenuDivider(),
            menuItem(
              'logout',
              Icons.power_settings_new_rounded,
              AppStrings.tr(lang,
                  lo: 'ອອກຈາກລະບົບ', th: 'ออกจากระบบ', en: 'Logout'),
              color: const Color(0xFFE11D48),
            ),
          ],
        ),
      ],
    );
  }
}
