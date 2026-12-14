import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/service_category_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/technician_provider.dart';
import '../screens/customer/technician_detail_screen.dart';
import '../services/mock_data.dart';
import 'live_gps_tracking_section.dart';
import 'technician_partner_registration_dialog.dart';
import 'user_avatar.dart';

/// Shows the "ຟັງຊັ່ນລວມ & ຄົ້ນຫາຊ່າງ" (All Functions & Technician Search Hub) dialog
/// matching the requested UI layout with search + province filter, 6 feature cards, and theme mode switcher.
Future<void> showAllFunctionsHubDialog(BuildContext context) async {
  await showDialog(
    context: context,
    builder: (_) => const AllFunctionsHubDialog(),
  );
}

class AllFunctionsHubDialog extends StatefulWidget {
  const AllFunctionsHubDialog({super.key});

  @override
  State<AllFunctionsHubDialog> createState() => _AllFunctionsHubDialogState();
}

class _AllFunctionsHubDialogState extends State<AllFunctionsHubDialog> {
  late TextEditingController _searchCtrl;
  String _selectedProvince = 'ທຸກແຂວງທົ່ວປະເທດ';

  @override
  void initState() {
    super.initState();
    final techProvider = context.read<TechnicianProvider>();
    _searchCtrl = TextEditingController(text: techProvider.searchQuery);
    _selectedProvince = techProvider.selectedProvince;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applySearchAndClose() {
    final techProvider = context.read<TechnicianProvider>();
    techProvider.setProvince(_selectedProvince);
    techProvider.setSearchQuery(_searchCtrl.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final techProvider = context.watch<TechnicianProvider>();
    final isDark = auth.isDarkMode;
    final lang = auth.language;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header: Grid Icon + Title + Subtitle + Close Button
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0284C7).withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.grid_view_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ຟັງຊັ່ນລວມ & ຄົ້ນຫາຊ່າງ',
                            th: 'ฟังก์ชันรวม & ค้นหาช่าง',
                            en: 'All Functions & Technician Hub',
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ຊອກຫາຊ່າງ, ແຜນທີ່ ແລະ ເຄື່ອງມືທັງໝົດ',
                            th: 'ค้นหาช่าง, แผนที่ และ เครื่องมือทั้งหมด',
                            en: 'Find technicians, GPS map, and all tools',
                          ),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Search & Province Filter Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onSubmitted: (_) => _applySearchAndClose(),
                      decoration: InputDecoration(
                        hintText: AppStrings.tr(
                          lang,
                          lo: 'ຊອກຫາຊ່າງຫຍັງ? ເຊັ່ນ: aluminum, ປະປາ, ແອ...',
                          th: 'ค้นหาช่างอะไร? เช่น: อลูมิเนียม, ประปา, แอร์...',
                          en: 'Search technicians: aluminum, plumbing, AC...',
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF0284C7),
                        ),
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF1E293B)
                            : Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark
                                ? const Color(0xFF475569)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark
                                ? const Color(0xFF475569)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1E293B)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF475569)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedProvince,
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                ),
                                items: MockData.laoProvinces.map((prov) {
                                  return DropdownMenuItem(
                                    value: prov,
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          size: 18,
                                          color: Color(0xFF10B981),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            AppStrings.locationName(lang, prov),
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedProvince = val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: _applySearchAndClose,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0284C7),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.search_rounded, size: 18),
                          label: Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ຄົ້ນຫາ',
                              th: 'ค้นหา',
                              en: 'Search',
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Six Feature Cards (2x3 Grid)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.15,
                children: [
                  _HubFeatureCard(
                    icon: Icons.calculate_outlined,
                    iconColor: const Color(0xFFF59E0B),
                    iconBgColor: const Color(0xFFFEF3C7),
                    title: AppStrings.tr(
                      lang,
                      lo: 'ປະເມີນລາຄາສ້ອມ',
                      th: 'ประเมินราคาซ่อม',
                      en: 'Price Estimator',
                    ),
                    subtitle: AppStrings.tr(
                      lang,
                      lo: 'ຄິດໄລ່ລາຄາລ່ວງໜ້າ',
                      th: 'คำนวณราคาล่วงหน้า',
                      en: 'Calculate cost in advance',
                    ),
                    onTap: () => _showPriceEstimatorModal(context),
                  ),
                  _HubFeatureCard(
                    icon: Icons.location_on_outlined,
                    iconColor: const Color(0xFF10B981),
                    iconBgColor: const Color(0xFFD1FAE5),
                    title: AppStrings.tr(
                      lang,
                      lo: 'ແຜນທີ່ GPS ຊ່າງ',
                      th: 'แผนที่ GPS ช่าง',
                      en: 'Live GPS Map',
                    ),
                    subtitle: AppStrings.tr(
                      lang,
                      lo: 'ເບິ່ງຊ່າງໃກ້ທ່ານສົດໆ',
                      th: 'ดูช่างใกล้คุณสดๆ',
                      en: 'Track nearby technicians',
                    ),
                    onTap: () => _showGpsTechnicianMapModal(context),
                  ),
                  _HubFeatureCard(
                    icon: Icons.search_rounded,
                    iconColor: const Color(0xFF0284C7),
                    iconBgColor: const Color(0xFFE0F2FE),
                    title: AppStrings.tr(
                      lang,
                      lo: 'ຄົ້ນຫາຊ່າງ ${techProvider.categories.length} ສາຂາ',
                      th: 'ค้นหาช่าง ${techProvider.categories.length} สาขา',
                      en: 'Browse ${techProvider.categories.length} Branches',
                    ),
                    subtitle: AppStrings.tr(
                      lang,
                      lo: 'ເລືອກຊ່າງທຸກໝວດໝູ່',
                      th: 'เลือกช่างทุกหมวดหมู่',
                      en: 'All service categories',
                    ),
                    onTap: () => _show15BranchesPickerModal(context),
                  ),
                  _HubFeatureCard(
                    icon: Icons.add_rounded,
                    iconColor: const Color(0xFF6366F1),
                    iconBgColor: const Color(0xFFE0E7FF),
                    title: AppStrings.tr(
                      lang,
                      lo: 'ເພີ່ມປະເພດໜ້າວຽກ',
                      th: 'เพิ่มประเภทหน้างาน',
                      en: 'Add Work Category',
                    ),
                    subtitle: AppStrings.tr(
                      lang,
                      lo: 'ເພີ່ມສາຂາວຽກສຳລັບຊ່າງ',
                      th: 'เพิ่มสาขางานสำหรับช่าง',
                      en: 'Create new service branch',
                    ),
                    onTap: () => _showAddCategoryModal(context),
                  ),
                  _HubFeatureCard(
                    icon: Icons.build_outlined,
                    iconColor: const Color(0xFFF97316),
                    iconBgColor: const Color(0xFFFFEDD5),
                    title: AppStrings.tr(
                      lang,
                      lo: 'ສະໝັກເປັນຊ່າງ',
                      th: 'สมัครเป็นช่าง',
                      en: 'Apply as Technician',
                    ),
                    subtitle: AppStrings.tr(
                      lang,
                      lo: 'ລົງທະບຽນຮັບງານຟຣີ',
                      th: 'ลงทะเบียนรับงานฟรี',
                      en: 'Free partner registration',
                    ),
                    onTap: () => _showApplyAsTechnicianModal(context),
                  ),
                  _HubFeatureCard(
                    icon: Icons.storage_rounded,
                    iconColor: const Color(0xFF06B6D4),
                    iconBgColor: const Color(0xFFCFFAFE),
                    title: AppStrings.tr(
                      lang,
                      lo: 'ຖານຂໍ້ມູນ Firestore',
                      th: 'ฐานข้อมูลระบบ',
                      en: 'Database Status',
                    ),
                    subtitle: AppStrings.tr(
                      lang,
                      lo: 'ກວດສອບສະຖານະລະບົບ',
                      th: 'ตรวจสอบสถานะระบบ',
                      en: 'Inspect system health',
                    ),
                    onTap: () => _showDatabaseStatusModal(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // 4. Footer: App Color Mode Selector + User Account & Pink Logout Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'ໂໝດສີແອັບ:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<bool>(
                        tooltip: 'ປ່ຽນໂໝດສີແອັບ',
                        onSelected: (darkValue) => auth.setDarkMode(darkValue),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: false,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.wb_sunny_rounded,
                                  color: Color(0xFFF59E0B),
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text('ໂໝດແຈ້ງ (Light Mode)'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: true,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.nightlight_round,
                                  color: Color(0xFF38BDF8),
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text('ໂໝດມືດ (Dark Mode)'),
                              ],
                            ),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFF59E0B)
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isDark
                                    ? Icons.nightlight_round
                                    : Icons.wb_sunny_outlined,
                                color: const Color(0xFFFBBF24),
                                size: 15,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isDark ? 'ໂໝດມືດ' : 'ໂໝດແຈ້ງ',
                                style: const TextStyle(
                                  color: Color(0xFFFBBF24),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white70,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Pink Logout Button inside Hub Footer too
                  InkWell(
                    onTap: () async {
                      Navigator.of(context).pop();
                      await auth.logout();
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFECDD3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.power_settings_new_rounded,
                            size: 17,
                            color: Color(0xFFE11D48),
                          ),
                          SizedBox(width: 5),
                          Text(
                            'ອອກຈາກລະບົບ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFE11D48),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // Feature 1: ປະເມີນລາຄາສ້ອມ (Interactive Price Estimator)
  // ===========================================================================
  void _showPriceEstimatorModal(BuildContext context) {
    final categories = context.read<TechnicianProvider>().categories;
    ServiceCategoryModel selectedCat = categories.first;
    int quantity = 1;
    bool isUrgent = false;
    bool includeMaterials = false;

    int baseRateForCategory(String catId) {
      switch (catId) {
        case 'cat_ac':
          return 150000;
        case 'cat_clean':
          return 200000;
        case 'cat_alu':
          return 250000;
        case 'cat_paint':
          return 200000;
        case 'cat_roof':
          return 220000;
        default:
          return 120000;
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final baseRate = baseRateForCategory(selectedCat.id);
          final urgentFee = isUrgent ? 50000 : 0;
          final materialFee = includeMaterials ? (80000 * quantity) : 0;
          final totalEstimate = (baseRate * quantity) + urgentFee + materialFee;

          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.calculate_rounded, color: Color(0xFFF59E0B)),
                SizedBox(width: 8),
                Text('ປະເມີນລາຄາສ້ອມແປງບ້ານ'),
              ],
            ),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ເລືອກປະເພດບໍລິການ:',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<ServiceCategoryModel>(
                      initialValue: selectedCat,
                      items: categories.map((c) {
                        return DropdownMenuItem(
                          value: c,
                          child: Text(c.nameLao),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedCat = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'ຈຳນວນຈຸດ / ຈຳນວນເຄື່ອງ / ຫ້ອງ:',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: quantity > 1
                                  ? () => setModalState(() => quantity--)
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text(
                              '$quantity',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            IconButton(
                              onPressed: () => setModalState(() => quantity++),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('ບໍລິການດ່ວນພາຍໃນ 1-2 ຊົ່ວໂມງ (+50,000 ກີບ)'),
                      value: isUrgent,
                      onChanged: (v) =>
                          setModalState(() => isUrgent = v ?? false),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('ລວມອຸປະກອນ/ອາໄຫຼ່ພື້ນຖານ (+80,000 ກີບ/ຈຸດ)'),
                      value: includeMaterials,
                      onChanged: (v) =>
                          setModalState(() => includeMaterials = v ?? false),
                    ),
                    const Divider(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'ລາຄາປະເມີນເບື້ອງຕົ້ນ',
                            style: TextStyle(fontSize: 12.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppTheme.formatKip(totalEstimate),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accentColor,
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
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('ປິດ'),
              ),
              ElevatedButton(
                onPressed: () {
                  context
                      .read<TechnicianProvider>()
                      .selectCategory(selectedCat.id);
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('ຄົ້ນຫາຊ່າງໃນໝວດນີ້'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ===========================================================================
  // Feature 2: ແຜນທີ່ GPS ຊ່າງ (Live Nearby Technicians GPS Radar & Distance)
  // ===========================================================================
  void _showGpsTechnicianMapModal(BuildContext context) {
    showLiveGpsTrackingModal(context);
  }

  // ===========================================================================
  // Feature 3: ຄົ້ນຫາຊ່າງ 15 ສາຂາ (All 15 Branches Selector)
  // ===========================================================================
  void _show15BranchesPickerModal(BuildContext context) {
    final techProvider = context.read<TechnicianProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('ເລືອກຊ່າງທັງໝົດ ${techProvider.categories.length} ສາຂາ'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: techProvider.categories.map((cat) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cat.color.withValues(alpha: 0.14),
                      child: Icon(cat.iconData, color: cat.color, size: 20),
                    ),
                    title: Text(
                      cat.nameLao,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      cat.descriptionLao,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      techProvider.selectCategory(cat.id);
                      Navigator.of(ctx).pop();
                      Navigator.of(context).pop();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              techProvider.clearFilters();
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('ສະແດງທຸກສາຂາ'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ປິດ'),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // Feature 4: ເພີ່ມປະເພດໜ້າວຽກ (Add New Service Branch)
  // ===========================================================================
  void _showAddCategoryModal(BuildContext context) {
    final nameLaoCtrl = TextEditingController();
    final nameEnCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ເພີ່ມປະເພດໜ້າວຽກ / ສາຂາຊ່າງໃໝ່'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameLaoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ຊື່ສາຂາວຽກ (ພາສາລາວ)',
                    hintText: 'ເຊັ່ນ: ຊ່າງຕິດຕັ້ງໂຊລາເຊວ (Solar Cell)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameEnCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ຊື່ພາສາອັງກິດ',
                    hintText: 'Solar Panel Technician',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'ລາຍລະອຽດໜ້າວຽກ',
                  ),
                ),
              ],
            ),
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
                        ? 'Custom Service'
                        : nameEnCtrl.text.trim(),
                    descriptionLao: descCtrl.text.trim().isEmpty
                        ? 'ບໍລິການຊ່າງສ້ອມແປງ ແລະ ຕິດຕັ້ງເຖິງບ້ານ'
                        : descCtrl.text.trim(),
                  );
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ເພີ່ມປະເພດໜ້າວຽກໃໝ່ສຳເລັດແລ້ວ!'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              }
            },
            child: const Text('ບັນທຶກສາຂາວຽກ'),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // Feature 5: ສະໝັກເປັນຊ່າງ (4-Step Technician Partner Registration Modal)
  // ===========================================================================
  void _showApplyAsTechnicianModal(BuildContext context) {
    showTechnicianPartnerRegistrationDialog(context);
  }

  // ===========================================================================
  // Feature 6: ຖານຂໍ້ມູນ Firestore & ລະບົບ API (System & DB Inspector)
  // ===========================================================================
  void _showDatabaseStatusModal(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final techProvider = context.read<TechnicianProvider>();
    final bookingProvider = context.read<BookingProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.storage_rounded, color: Color(0xFF06B6D4)),
            SizedBox(width: 8),
            Text('ສະຖານະຖານຂໍ້ມູນ & ລະບົບ'),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.successColor.withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.successColor,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'ລະບົບຖານຂໍ້ມູນ ProfixLaos ພ້ອມໃຊ້ງານ 100%',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.successColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                  '• ໂໝດການເຊື່ອມຕໍ່: ${auth.useMockData ? "Local Storage + Mock Sync" : "Live REST API / MySQL"}'),
              const SizedBox(height: 6),
              Text('• API Endpoint: ${auth.baseUrl}'),
              const SizedBox(height: 6),
              Text(
                  '• ຈຳນວນສາຂາອາຊີບຊ່າງ: ${techProvider.categories.length} ສາຂາ'),
              const SizedBox(height: 6),
              Text(
                  '• ຈຳນວນຊ່າງໃນລະບົບ: ${techProvider.technicians.length} ຄົນ'),
              const SizedBox(height: 6),
              Text(
                  '• ຈຳນວນລາຍການຈອງທັງໝົດ: ${bookingProvider.bookings.length} ລາຍການ'),
              const SizedBox(height: 6),
              Text(
                  '• ບັນທຶກຮູບໂປຣໄຟລ໌ຖາວອນ (SharedPreferences): ເປີດໃຊ້ງານຢູ່'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ປິດ'),
          ),
        ],
      ),
    );
  }
}

class _HubFeatureCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HubFeatureCard({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? const Color(0xFF334155)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? Colors.grey.shade400
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
