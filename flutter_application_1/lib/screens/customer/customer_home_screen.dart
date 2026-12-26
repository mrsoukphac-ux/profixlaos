import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/technician_provider.dart';
import '../../widgets/all_functions_hub_dialog.dart';
import '../../widgets/contact_admin_whatsapp_widget.dart';
import '../../widgets/live_gps_tracking_section.dart';
import '../../widgets/profix_side_drawer.dart';
import '../../widgets/technician_card.dart';
import '../../widgets/top_account_logout_bar.dart';
import '../../widgets/user_avatar.dart';
import 'technician_detail_screen.dart';

/// Customer Home Screen: Home Repair & Home Cleaning Categories,
/// Interactive Search Dropdown (shows Categories & Technicians immediately on tap or typing),
/// and Technician Directory.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _showSearchPanel = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus && !_showSearchPanel) {
        setState(() => _showSearchPanel = true);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _closeSearchPanel() {
    _searchFocusNode.unfocus();
    if (_showSearchPanel) {
      setState(() => _showSearchPanel = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final techProvider = context.watch<TechnicianProvider>();
    final user = auth.currentUser;
    final lang = auth.language;
    final isMobileDevice =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final isCompactHeader =
        isMobileDevice || MediaQuery.sizeOf(context).width < 1100;
    final isPhoneWidth =
        isMobileDevice || MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      drawer: const ProFixSideDrawer(),
      appBar: AppBar(
        titleSpacing: isPhoneWidth ? 2 : 6,
        title: Row(
          children: [
            Container(
              width: isPhoneWidth ? 32 : 34,
              height: isPhoneWidth ? 32 : 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0A3A8A), Color(0xFF1E88E5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 1.1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x28000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.handyman_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPhoneWidth
                        ? 'ProfixLaos'
                        : AppStrings.tr(
                            lang,
                            lo: 'ProfixLaos - ຄົ້ນຫາຊ່າງ & ຈອງຊ່າງສ້ອມແປງບ້ານ',
                            th: 'ProfixLaos - ค้นหาช่าง & จองช่างซ่อมบ้าน',
                            en: 'ProfixLaos - Find & Book Home Repair Technicians',
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isPhoneWidth ? 16 : 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (user != null)
                    Text(
                      '${AppStrings.tr(lang, lo: 'ສະບາຍດີ', th: 'สวัสดี', en: 'Hello')}, ${AppStrings.personName(lang, user.name)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: Colors.white70,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: const [
          TopAccountLogoutBar(showFunctionsHubButton: true),
        ],
      ),
      floatingActionButton: MediaQuery.sizeOf(context).width < 600
          // Phone: small round buttons so they don't cover the category grid
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton.small(
                  heroTag: 'fab_gps_map',
                  tooltip: AppStrings.tr(
                    lang,
                    lo: 'ແຜນທີ່ GPS ຊ່າງ (LIVE)',
                    th: 'แผนที่ GPS ช่าง (LIVE)',
                    en: 'Live GPS Map',
                  ),
                  onPressed: () => showLiveGpsTrackingModal(context),
                  backgroundColor: const Color(0xFF047857),
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.location_on_rounded, size: 20),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => showContactAdminWhatsappDialog(context),
                  borderRadius: BorderRadius.circular(16),
                  child: const AdminSupportLogoBadge(size: 42),
                ),
              ],
            )
          : Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 1. Top Button: Live GPS Technician Map
          FloatingActionButton.extended(
            heroTag: 'fab_gps_map',
            onPressed: () => showLiveGpsTrackingModal(context),
            backgroundColor: const Color(0xFF047857),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.location_on_rounded),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ແຜນທີ່ GPS ຊ່າງ (LIVE)',
                th: 'แผนที่ GPS ช่าง (LIVE)',
                en: 'Live GPS Map (LIVE)',
              ),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
          const SizedBox(height: 10),

          // 2. Underneath Button: Blue Admin Support + WhatsApp Logo Icon (020 5843 1562)
          Tooltip(
            message: AppStrings.tr(
              lang,
              lo: 'ຕິດຕໍ່ຜູ້ດູແລລະບົບ (WhatsApp: 020 5843 1562)',
              th: 'ติดต่อผู้ดูแลระบบ (WhatsApp: 020 5843 1562)',
              en: 'Contact System Admin (WhatsApp: 020 5843 1562)',
            ),
            child: InkWell(
              onTap: () => showContactAdminWhatsappDialog(context),
              borderRadius: BorderRadius.circular(22),
              child: const AdminSupportLogoBadge(size: 58),
            ),
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeSearchPanel,
        child: RefreshIndicator(
          onRefresh: () => techProvider.loadInitialData(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Mobile/Phone Neat Quick-Action Bar (each function in its own separated pill — ZERO overlap!)
              if (isCompactHeader) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // 1. Live GPS Map Pill
                      ActionChip(
                        avatar: const Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: Color(0xFF047857),
                        ),
                        label: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ແຜນທີ່ GPS',
                            th: 'แผนที่ GPS',
                            en: 'GPS Map',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF065F46),
                          ),
                        ),
                        backgroundColor: const Color(0xFFECFDF5),
                        side: const BorderSide(color: Color(0xFFA7F3D0)),
                        onPressed: () => showLiveGpsTrackingModal(context),
                      ),
                      const SizedBox(width: 8),

                      // 2. All Functions Hub Pill
                      ActionChip(
                        avatar: const Icon(
                          Icons.grid_view_rounded,
                          size: 16,
                          color: AppTheme.primaryColor,
                        ),
                        label: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ຟັງຊັ່ນລວມ',
                            th: 'ฟังก์ชันรวม',
                            en: 'All Tools',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        backgroundColor: const Color(0xFFEFF6FF),
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                        onPressed: () => showAllFunctionsHubDialog(context),
                      ),
                      const SizedBox(width: 8),

                      // 3. Language Selector Pill (Lao / Thai / Eng)
                      LanguageSelectorButton(
                        currentLanguage: lang,
                        onLanguageChanged: (newLang) =>
                            auth.setLanguage(newLang),
                        darkBackground: false,
                      ),
                      const SizedBox(width: 8),

                      // 4. Role Switcher Pill (Customer / Technician / Admin)
                      PopupMenuButton<UserRole>(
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
                                lo: 'ໂໝດຊ່າງ (Technician)',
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
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFCBD5E1),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.swap_horiz_rounded,
                                size: 16,
                                color: AppTheme.primaryColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                AppStrings.tr(
                                  lang,
                                  lo: 'ສະຫຼັບໂໝດ',
                                  th: 'สลับโหมด',
                                  en: 'Role',
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Hero Banner & Interactive Search Bar
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryColor, AppTheme.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ຄົ້ນຫາຊ່າງ ແລະ ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ',
                              th: 'ค้นหาช่าง และ จองบริการช่างซ่อมแซมบ้าน',
                              en: 'Find & Book Home Repair Technicians',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (MediaQuery.sizeOf(context).width < 600)
                          // Phone: small icon-only button so the title is not covered
                          IconButton.filled(
                            tooltip: AppStrings.tr(
                              lang,
                              lo: 'ຟັງຊັ່ນລວມ & ເຄື່ອງມື',
                              th: 'ฟังก์ชันรวม & เครื่องมือ',
                              en: 'All Functions & Tools',
                            ),
                            onPressed: () => showAllFunctionsHubDialog(context),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppTheme.primaryColor,
                            ),
                            icon: const Icon(Icons.grid_view_rounded, size: 20),
                          )
                        else
                        ElevatedButton.icon(
                          onPressed: () => showAllFunctionsHubDialog(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primaryColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.grid_view_rounded, size: 17),
                          label: Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ຟັງຊັ່ນລວມ & ເຄື່ອງມື',
                              th: 'ฟังก์ชันรวม & เครื่องมือ',
                              en: 'All Functions & Tools',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ເລືອກໝວດໝູ່ ຊ່າງໄຟຟ້າ, ຊ່າງປະປາ, ຊ່າງແອ, ສ້ອມແປງບ້ານທົ່ວໄປ ໃກ້ທ່ານ',
                        th: 'เลือกหมวดหมู่ ช่างไฟฟ้า, ช่างประปา, ช่างแอร์, ซ่อมบ้านทั่วไป ใกล้คุณ',
                        en: 'Choose Electrical, Plumbing, AC, or General Home Repair near you',
                      ),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onTap: () {
                        if (!_showSearchPanel) {
                          setState(() => _showSearchPanel = true);
                        }
                      },
                      onChanged: (val) {
                        if (!_showSearchPanel) {
                          setState(() => _showSearchPanel = true);
                        }
                        techProvider.setSearchQuery(val);
                      },
                      decoration: InputDecoration(
                        hintText: AppStrings.tr(
                          lang,
                          lo: 'ກົດເພື່ອເລືອກປະເພດຊ່າງ ຫຼື ພິມຄົ້ນຫາຊື່ຊ່າງ, ທັກສະ, ເມືອງ...',
                          th: 'กดเพื่อเลือกประเภทช่าง หรือ พิมพ์ค้นหาชื่อช่าง, ทักษะ, เมือง...',
                          en: 'Tap to choose category or search technician name, skill, district...',
                        ),
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (techProvider.searchQuery.isNotEmpty ||
                                _searchController.text.isNotEmpty)
                              IconButton(
                                tooltip: 'ລ້າງຄຳຄົ້ນຫາ',
                                onPressed: () {
                                  _searchController.clear();
                                  techProvider.setSearchQuery('');
                                },
                                icon: const Icon(Icons.clear_rounded),
                              ),
                            IconButton(
                              tooltip: _showSearchPanel
                                  ? 'ເຊື່ອມລາຍການແນະນຳ'
                                  : 'ສະແດງປະເພດຊ່າງ & ລາຍຊື່ຊ່າງ',
                              onPressed: () {
                                setState(() {
                                  _showSearchPanel = !_showSearchPanel;
                                  if (!_showSearchPanel) {
                                    _searchFocusNode.unfocus();
                                  }
                                });
                              },
                              icon: Icon(
                                _showSearchPanel
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                              ),
                            ),
                          ],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    // Instant Quick-Search Panel (Categories + Matching Technicians)
                    if (_showSearchPanel) ...[
                      const SizedBox(height: 10),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 330),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Quick Category Chips header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppStrings.tr(
                                      lang,
                                      lo: 'ເລືອກປະເພດຊ່າງ / ບໍລິການດ່ວນ:',
                                      th: 'เลือกประเภทช่าง / บริการด่วน:',
                                      en: 'Quick Select Category:',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _closeSearchPanel,
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                    ),
                                    child: Text(
                                      AppStrings.tr(
                                        lang,
                                        lo: 'ປິດ',
                                        th: 'ปิด',
                                        en: 'Close',
                                      ),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ChoiceChip(
                                    label: Text(
                                      AppStrings.tr(
                                        lang,
                                        lo: 'ທັງໝົດ',
                                        th: 'ทั้งหมด',
                                        en: 'All',
                                      ),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    selected:
                                        techProvider.selectedCategoryId == null,
                                    onSelected: (_) {
                                      _searchController.clear();
                                      techProvider.clearFilters();
                                    },
                                  ),
                                  ...techProvider.categories.map((cat) {
                                    final isSelected =
                                        techProvider.selectedCategoryId ==
                                            cat.id;
                                    return ActionChip(
                                      avatar: Icon(
                                        cat.iconData,
                                        size: 16,
                                        color: isSelected
                                            ? Colors.white
                                            : cat.color,
                                      ),
                                      backgroundColor: isSelected
                                          ? cat.color
                                          : cat.color.withValues(alpha: 0.1),
                                      side: BorderSide(
                                        color: cat.color.withValues(alpha: 0.4),
                                      ),
                                      label: Text(
                                        AppStrings.categoryName(
                                          lang,
                                          cat.id,
                                          cat.nameLao,
                                          cat.nameEn,
                                        ),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.textPrimary,
                                        ),
                                      ),
                                      onPressed: () {
                                        techProvider.selectCategory(cat.id);
                                      },
                                    );
                                  }),
                                ],
                              ),
                              const Divider(height: 20),

                              // Matching Technicians Quick List
                              Text(
                                techProvider.searchQuery.isEmpty
                                    ? '${AppStrings.tr(lang, lo: 'ລາຍຊື່ຊ່າງແນະນຳ', th: 'รายชื่อช่างแนะนำ', en: 'Recommended Technicians')} (${techProvider.technicians.length}):'
                                    : '${AppStrings.tr(lang, lo: 'ຜົນການຄົ້ນຫາຊ່າງ', th: 'ผลการค้นหาช่าง', en: 'Search Results')} (${techProvider.technicians.length}):',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (techProvider.technicians.isEmpty)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  child: Text(
                                    AppStrings.tr(
                                      lang,
                                      lo: 'ບໍ່ພົບຊ່າງທີ່ກົງກັບ "${techProvider.searchQuery}"',
                                      th: 'ไม่พบช่างที่ตรงกับ "${techProvider.searchQuery}"',
                                      en: 'No technicians matching "${techProvider.searchQuery}"',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                )
                              else
                                ...techProvider.technicians.map((tech) {
                                  final tName =
                                      AppStrings.personName(lang, tech.name);
                                  final tCat = AppStrings.categoryName(
                                    lang,
                                    tech.categoryId,
                                    tech.categoryNameLao,
                                  );
                                  final tDist = AppStrings.locationName(
                                      lang, tech.district);
                                  return ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    leading: UserAvatar(
                                      avatarUrl: tech.avatarUrl,
                                      fallbackText: tName,
                                      radius: 19,
                                    ),
                                    title: Text(
                                      tName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '$tCat • $tDist • ⭐ ${tech.rating}',
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryColor
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        AppStrings.formatKip(
                                            lang, tech.startingPriceKip),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    ),
                                    onTap: () {
                                      _closeSearchPanel();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              TechnicianDetailScreen(
                                            technician: tech,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Repair Categories Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ໝວດໝູ່ບໍລິການຊ່າງສ້ອມແປງບ້ານ',
                      th: 'หมวดหมู่บริการช่างซ่อมแซมบ้าน',
                      en: 'Home Repair Service Categories',
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (techProvider.selectedCategoryId != null ||
                      techProvider.onlyAvailable ||
                      techProvider.searchQuery.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        techProvider.clearFilters();
                      },
                      child: Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ລ້າງຕົວກອງ',
                          th: 'ล้างตัวกรอง',
                          en: 'Clear Filters',
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: techProvider.categories.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 155,
                  mainAxisExtent: 96,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final cat = techProvider.categories[index];
                  final isSelected =
                      techProvider.selectedCategoryId == cat.id;

                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => techProvider.selectCategory(cat.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? cat.color.withValues(alpha: 0.14)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? cat.color
                              : Colors.grey.shade200,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor:
                                cat.color.withValues(alpha: 0.14),
                            child: Icon(
                              cat.iconData,
                              color: cat.color,
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.categoryName(
                              lang,
                              cat.id,
                              cat.nameLao,
                              cat.nameEn,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? cat.color
                                  : AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),

              // Technicians List Header & Availability Filter
              Builder(
                builder: (context) {
                  final bookingProvider = context.watch<BookingProvider>();
                  final displayedTechnicians = techProvider.onlyAvailable
                      ? techProvider.technicians
                          .where(
                            (t) =>
                                t.isAvailable &&
                                !bookingProvider.isTechnicianWorkingNow(t.id),
                          )
                          .toList()
                      : techProvider.technicians;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppStrings.tr(lang, lo: 'ຊ່າງ & ຜູ້ໃຫ້ບໍລິການ', th: 'ช่าง & ผู้ให้บริการ', en: 'Technicians & Providers')} (${displayedTechnicians.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          FilterChip(
                            label: Text(
                              AppStrings.tr(
                                lang,
                                lo: 'ສະເພາະພ້ອມຮັບງານ',
                                th: 'เฉพาะพร้อมรับงาน',
                                en: 'Available Only',
                              ),
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: techProvider.onlyAvailable,
                            onSelected: techProvider.toggleOnlyAvailable,
                            selectedColor:
                                AppTheme.successColor.withValues(alpha: 0.16),
                            checkmarkColor: AppTheme.successColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (techProvider.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (displayedTechnicians.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'ບໍ່ພົບຊ່າງ ຫຼື ຜູ້ໃຫ້ບໍລິການຕາມເງື່ອນໄຂທີ່ຄົ້ນຫາ',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  techProvider.clearFilters();
                                },
                                child: const Text('ສະແດງທັງໝົດ'),
                              ),
                            ],
                          ),
                        )
                      else
                        ...displayedTechnicians.map(
                          (tech) => TechnicianCard(
                            technician: tech,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TechnicianDetailScreen(technician: tech),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
