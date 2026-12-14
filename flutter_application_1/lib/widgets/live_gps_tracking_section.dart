import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/technician_model.dart';
import '../providers/booking_provider.dart';
import '../providers/technician_provider.dart';
import '../screens/customer/technician_detail_screen.dart';
import '../services/mock_data.dart';
import 'real_live_gps_panel.dart';
import 'user_avatar.dart';

/// Opens the full Live GPS & Movement Map + Verified Technicians Directory in a clean modal dialog
Future<void> showLiveGpsTrackingModal(BuildContext context) async {
  await showDialog(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Modal Top Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF064E3B), Color(0xFF047857)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.map_rounded, color: Colors.white, size: 22),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'ແຜນທີ່ຕິດຕາມຕຳແໜ່ງຊ່າງສົດໆ (Live GPS & Movement)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: const LiveGpsTrackingSection(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Complete "ແຜນທີ່ຕິດຕາມຕຳແໜ່ງຊ່າງ (Live GPS & Movement) • LIVE"
/// and "ຖານຂໍ້ມູນຊ່າງສ້ອມແປງຕົວຈິງ (Live Verified Technicians Directory)" section
/// matching the user's reference screenshots.
class LiveGpsTrackingSection extends StatefulWidget {
  const LiveGpsTrackingSection({super.key});

  @override
  State<LiveGpsTrackingSection> createState() => _LiveGpsTrackingSectionState();
}

class _LiveGpsTrackingSectionState extends State<LiveGpsTrackingSection> {
  bool _useRealGpsMode = true; // true = Real Firebase + OpenStreetMap GPS, false = Simulated Map
  String _statusFilter = 'all'; // 'all', 'available', 'busy', 'customer'
  String _selectedDistrict = 'ເມືອງ: ທັງໝົດ 9';
  String _selectedVillage = 'ບ້ານ: ທັງໝົດ 75';
  bool _isSatelliteView = false;
  String? _trackedTechId;
  final TextEditingController _phoneTrackCtrl = TextEditingController();

  static const List<String> _districts = [
    'ເມືອງ: ທັງໝົດ 9',
    'ເມືອງຈັນທະບູລີ',
    'ເມືອງສີໂຄດຕະບອງ',
    'ເມືອງໄຊເສດຖາ',
    'ເມືອງສີສັດຕະນາກ',
    'ເມືອງນາຊາຍທອງ',
    'ເມືອງໄຊທານີ',
    'ເມືອງຫາດຊາຍຟອງ',
    'ເມືອງສັງທອງ',
    'ເມືອງປາກງື່ມ',
  ];

  static const List<String> _villages = [
    'ບ້ານ: ທັງໝົດ 75',
    'ບ້ານໂພນສະອາດ',
    'ບ້ານທາດຫຼວງກາງ',
    'ບ້ານດົງໂດກ',
    'ບ້ານສີໄຄ',
    'ບ້ານໂພນທັນ',
    'ບ້ານໜອງບອນ',
    'ບ້ານສີສັດຕະນາກ',
    'ບ້ານຫັດສະດີ',
  ];

  /// Predefined relative coordinates (x: 0..1, y: 0..1) on the Vientiane map canvas
  static const List<Offset> _pinPositions = [
    Offset(0.62, 0.22),
    Offset(0.46, 0.36),
    Offset(0.54, 0.44),
    Offset(0.58, 0.52),
    Offset(0.52, 0.72),
    Offset(0.65, 0.85),
    Offset(0.42, 0.50),
    Offset(0.60, 0.30),
    Offset(0.49, 0.58),
    Offset(0.56, 0.64),
    Offset(0.44, 0.43),
    Offset(0.63, 0.48),
    Offset(0.51, 0.38),
    Offset(0.67, 0.60),
    Offset(0.55, 0.78),
  ];

  @override
  void dispose() {
    _phoneTrackCtrl.dispose();
    super.dispose();
  }

  void _trackByPhone(List<TechnicianModel> allTechs) {
    final q = _phoneTrackCtrl.text.replaceAll(RegExp(r'\s+'), '');
    if (q.isEmpty) {
      setState(() => _trackedTechId = null);
      return;
    }
    try {
      final found = allTechs.firstWhere(
        (t) =>
            t.phone.replaceAll(RegExp(r'\s+'), '').contains(q) ||
            t.name.toLowerCase().contains(q.toLowerCase()),
      );
      setState(() => _trackedTechId = found.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'ພົບພິກັດ GPS ຂອງ ${found.name} (${found.district} • ${found.distanceKm} ກມ)'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ບໍ່ພົບເບີໂທຊ່າງທີ່ຄົ້ນຫາ'),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final techProvider = context.watch<TechnicianProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    final allTechs = techProvider.technicians;
    final availableTechs = allTechs.where((t) => t.isAvailable).toList();
    final busyTechs = allTechs.where((t) => !t.isAvailable).toList();

    List<TechnicianModel> visiblePins = allTechs;
    if (_statusFilter == 'available') {
      visiblePins = availableTechs;
    } else if (_statusFilter == 'busy') {
      visiblePins = busyTechs;
    }
    if (_selectedDistrict != 'ເມືອງ: ທັງໝົດ 9') {
      visiblePins =
          visiblePins.where((t) => t.district == _selectedDistrict).toList();
    }
    if (_trackedTechId != null) {
      final tracked =
          allTechs.where((t) => t.id == _trackedTechId).toList();
      if (tracked.isNotEmpty) {
        visiblePins = tracked;
      }
    }

    // Active booking banner info
    final activeBooking = bookingProvider.bookings.isNotEmpty
        ? bookingProvider.bookings.first
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mode Switcher: Real Live GPS (Firebase + OpenStreetMap) vs Simulated 15-Tech Map
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _useRealGpsMode = true),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _useRealGpsMode
                          ? const Color(0xFF059669)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.satellite_alt_rounded,
                          size: 16,
                          color: _useRealGpsMode
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'GPS ແທ້ (Firebase LIVE)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: _useRealGpsMode
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _useRealGpsMode = false),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: !_useRealGpsMode
                          ? AppTheme.primaryColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.map_outlined,
                          size: 16,
                          color: !_useRealGpsMode
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'ແຜນທີ່ຈຳລອງ & 15 ຊ່າງ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: !_useRealGpsMode
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_useRealGpsMode) ...[
          const RealLiveGpsPanel(),
        ] else ...[
        // =====================================================================
        // PART 1: Live GPS & Movement Map Card (Simulated 15 Technicians)
        // =====================================================================
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1.1 Top Header Bar (White)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFF0284C7),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                children: [
                                  const Text(
                                    'ແຜນທີ່ຕິດຕາມຕຳແໜ່ງຊ່າງ (Live GPS & Movement)',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD1FAE5),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          size: 7,
                                          color: Color(0xFF10B981),
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'LIVE',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF047857),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ຕິດຕາມວ່າຊ່າງກຳລັງເຮັດວຽກຢູ່ໃສ ພ້ອມສະຖານະ 🟢 ພ້ອມຮັບງານ / 🔴 ຕິດວຽກ (${allTechs.length} ຄົນ)',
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(
                                () => _isSatelliteView = !_isSatelliteView);
                          },
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                          ),
                          icon: const Icon(Icons.layers_outlined, size: 15),
                          label: const Text(
                            'ປ່ຽນປະເພດແຜນທີ່',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'ຣີເຊັດມຸມມອງແຜນທີ່',
                          onPressed: () {
                            setState(() {
                              _trackedTechId = null;
                              _statusFilter = 'all';
                              _selectedDistrict = 'ເມືອງ: ທັງໝົດ 9';
                              _phoneTrackCtrl.clear();
                            });
                          },
                          icon: const Icon(
                            Icons.my_location_rounded,
                            size: 19,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 1.2 Dark Control Panel (Filters, Phone Search, Active Job Alert, Phone Quick-Pick)
              Container(
                color: const Color(0xFF0B192C),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Row A: Status Filter Pills + Phone Search Box
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 10,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _GpsStatusFilterPill(
                              label: 'ທັງໝົດ (${allTechs.length})',
                              isSelected: _statusFilter == 'all',
                              activeBg: Colors.white,
                              activeTextColor: const Color(0xFF0F172A),
                              onTap: () => setState(() {
                                _statusFilter = 'all';
                                _trackedTechId = null;
                              }),
                            ),
                            _GpsStatusFilterPill(
                              label: 'ພ້ອມຮັບງານ (${availableTechs.length})',
                              dotColor: const Color(0xFF10B981),
                              isSelected: _statusFilter == 'available',
                              activeBg: const Color(0xFF064E3B),
                              activeTextColor: const Color(0xFF34D399),
                              borderColor: const Color(0xFF059669),
                              onTap: () => setState(() {
                                _statusFilter = 'available';
                                _trackedTechId = null;
                              }),
                            ),
                            _GpsStatusFilterPill(
                              label: 'ຕິດວຽກໜ້າງານ (${busyTechs.length})',
                              dotColor: const Color(0xFFEF4444),
                              isSelected: _statusFilter == 'busy',
                              activeBg: const Color(0xFF450A0A),
                              activeTextColor: const Color(0xFFF87171),
                              borderColor: const Color(0xFFDC2626),
                              onTap: () => setState(() {
                                _statusFilter = 'busy';
                                _trackedTechId = null;
                              }),
                            ),
                            _GpsStatusFilterPill(
                              label: 'ຕຳແໜ່ງລູກຄ້າ',
                              dotColor: const Color(0xFFF59E0B),
                              isSelected: _statusFilter == 'customer',
                              activeBg: const Color(0xFF451A03),
                              activeTextColor: const Color(0xFFFBBF24),
                              borderColor: const Color(0xFFD97706),
                              onTap: () => setState(() {
                                _statusFilter = 'customer';
                              }),
                            ),
                          ],
                        ),

                        // Phone Tracking Input + "ຕິດຕາມ" Button
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 330),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 36,
                                  child: TextField(
                                    controller: _phoneTrackCtrl,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                    onSubmitted: (_) => _trackByPhone(allTechs),
                                    decoration: InputDecoration(
                                      hintText:
                                          'ພິມເບີໂທຊ່າງເພື່ອຕິດຕາມ (ເຊັ່ນ: 02058131528)...',
                                      hintStyle: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 11.5,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.phone_outlined,
                                        size: 15,
                                        color: Color(0xFF38BDF8),
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFF1E293B),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 0,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(18),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(18),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              ElevatedButton.icon(
                                onPressed: () => _trackByPhone(allTechs),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0284C7),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.my_location_rounded,
                                  size: 14,
                                ),
                                label: const Text(
                                  'ຕິດຕາມ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Row B: Active Job Tracking Banner (ກຳລັງດຳເນີນງານ: ...)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2E2318), Color(0xFF0F293A)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontFamily: AppTheme.primaryFontFamily,
                                  fontSize: 12.5,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'ກຳລັງດຳເນີນງານ: ',
                                    style: TextStyle(
                                      color: Color(0xFFFBBF24),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  TextSpan(
                                    text: activeBooking != null
                                        ? '${activeBooking.problemDescription} '
                                        : 'ຕິດຕັ້ງໄດນ້ຳແລ່ນທໍ່ (3 ຫ້ອງນ້ຳ) ',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: activeBooking != null
                                        ? '(${activeBooking.technicianName})'
                                        : '(ຊ່າງ ແຈັກ aluminum)',
                                    style: const TextStyle(
                                      color: Color(0xFF38BDF8),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _trackedTechId =
                                    activeBooking?.technicianId ?? 'tech_07';
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: const Color(0xFF0F172A),
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.near_me_rounded, size: 14),
                            label: const Text(
                              'ຕິດຕາມ GPS',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Row C: Quick Phone Dropdowns (ກົດເບີໂທຕິດຕາມດ່ວນ: ເບີລູກຄ້າ | ເບີຊ່າງ 15)
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.sensors_rounded,
                              size: 15,
                              color: Color(0xFF38BDF8),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'ກົດເບີໂທຕິດຕາມດ່ວນ:',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                        PopupMenuButton<String>(
                          onSelected: (phone) {
                            _phoneTrackCtrl.text = phone;
                            setState(() => _statusFilter = 'customer');
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: '020 5555 1234',
                              child: Text('ທ້າວ ສົມພອນ (020 5555 1234)'),
                            ),
                            PopupMenuItem(
                              value: '020 7777 8899',
                              child: Text('ນາງ ດາລາວັນ (020 7777 8899)'),
                            ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B1D11),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFF97316)
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 13,
                                  color: Color(0xFFFB923C),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'ເບີລູກຄ້າ',
                                  style: TextStyle(
                                    color: Color(0xFFFED7AA),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 14,
                                  color: Color(0xFFFED7AA),
                                ),
                              ],
                            ),
                          ),
                        ),
                        PopupMenuButton<TechnicianModel>(
                          onSelected: (tech) {
                            _phoneTrackCtrl.text = tech.phone;
                            setState(() => _trackedTechId = tech.id);
                          },
                          itemBuilder: (_) => allTechs.map((t) {
                            return PopupMenuItem(
                              value: t,
                              child: Text('${t.name} (${t.phone})'),
                            );
                          }).toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF064E3B),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFF10B981)
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.build_outlined,
                                  size: 12,
                                  color: Color(0xFF34D399),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'ເບີຊ່າງ ${allTechs.length}',
                                  style: const TextStyle(
                                    color: Color(0xFFA7F3D0),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 14,
                                  color: Color(0xFFA7F3D0),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_trackedTechId != null)
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _trackedTechId = null;
                                _phoneTrackCtrl.clear();
                              });
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.amberAccent,
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.clear_rounded, size: 14),
                            label: const Text(
                              'ສະແດງຊ່າງທັງໝົດ',
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // 1.3 Province / District / Village Filter Bar
              Container(
                color: const Color(0xFFF8FAFC),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    // Province Pill
                    PopupMenuButton<String>(
                      onSelected: (prov) => techProvider.setProvince(prov),
                      itemBuilder: (_) => MockData.laoProvinces
                          .map((p) => PopupMenuItem(value: p, child: Text(p)))
                          .toList(),
                      child: _LocationDropdownPill(
                        icon: Icons.place_outlined,
                        iconColor: const Color(0xFFE11D48),
                        label: 'ແຂວງ: ${techProvider.selectedProvince}',
                      ),
                    ),
                    // District Pill
                    PopupMenuButton<String>(
                      onSelected: (dist) =>
                          setState(() => _selectedDistrict = dist),
                      itemBuilder: (_) => _districts
                          .map((d) => PopupMenuItem(value: d, child: Text(d)))
                          .toList(),
                      child: _LocationDropdownPill(
                        icon: Icons.explore_outlined,
                        iconColor: const Color(0xFF0284C7),
                        label: _selectedDistrict,
                      ),
                    ),
                    // Village Pill
                    PopupMenuButton<String>(
                      onSelected: (vil) =>
                          setState(() => _selectedVillage = vil),
                      itemBuilder: (_) => _villages
                          .map((v) => PopupMenuItem(value: v, child: Text(v)))
                          .toList(),
                      child: _LocationDropdownPill(
                        icon: Icons.home_work_outlined,
                        iconColor: const Color(0xFF10B981),
                        label: _selectedVillage,
                      ),
                    ),
                  ],
                ),
              ),

              // 1.4 Interactive Map Canvas with Vientiane Roads, Mekong River & Live Technician Pins
              SizedBox(
                height: 360,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;

                    return Stack(
                      children: [
                        // Custom Vientiane Map Background Painter
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _VientianeMapPainter(
                              isSatellite: _isSatelliteView,
                            ),
                          ),
                        ),

                        // Map / Satellite Toggle Top-Left ("ແຜນທີ່ | ດາວທຽມ")
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => setState(
                                      () => _isSatelliteView = false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: !_isSatelliteView
                                          ? Colors.white
                                          : Colors.grey.shade100,
                                      borderRadius: const BorderRadius.horizontal(
                                        left: Radius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      'ແຜນທີ່',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: !_isSatelliteView
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 24,
                                  color: Colors.grey.shade300,
                                ),
                                InkWell(
                                  onTap: () => setState(
                                      () => _isSatelliteView = true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _isSatelliteView
                                          ? Colors.white
                                          : Colors.grey.shade100,
                                      borderRadius: const BorderRadius.horizontal(
                                        right: Radius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      'ດາວທຽມ',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: _isSatelliteView
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Customer Position Marker
                        Positioned(
                          left: width * 0.50 - 20,
                          top: height * 0.48 - 20,
                          child: Tooltip(
                            message: 'ຕຳແໜ່ງລູກຄ້າປັດຈຸບັນ (ນະຄອນຫຼວງວຽງຈັນ)',
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFF59E0B)
                                    .withValues(alpha: 0.25),
                                border: Border.all(
                                  color: const Color(0xFFF59E0B),
                                  width: 2,
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.person_pin_circle_rounded,
                                  color: Color(0xFFD97706),
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Technician Avatar Pins + Dark Floating Info Badges
                        ...List.generate(visiblePins.length, (index) {
                          final tech = visiblePins[index];
                          final pos =
                              _pinPositions[index % _pinPositions.length];
                          final dx = (width * pos.dx).clamp(70.0, width - 175.0);
                          final dy =
                              (height * pos.dy).clamp(16.0, height - 92.0);

                          return Positioned(
                            left: dx,
                            top: dy,
                            child: _TechnicianMapPin(
                              technician: tech,
                              isHighlighted: _trackedTechId == tech.id,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TechnicianDetailScreen(
                                      technician: tech,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // =====================================================================
        // PART 2: Live Verified Technicians Directory Dark Banner (ຖານຂໍ້ມູນຊ່າງສ້ອມແປງຕົວຈິງ)
        // =====================================================================
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0A192F), Color(0xFF0F2942), Color(0xFF0B2545)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0A192F).withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top badge row
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Color(0xFFF43F5E),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'ຖານຂໍ້ມູນຊ່າງສ້ອມແປງຕົວຈິງ (Live Verified Technicians Directory)',
                          style: TextStyle(
                            color: Color(0xFF38BDF8),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'ກຳລັງສະແດງ: ${allTechs.length} / ${allTechs.length} ຄົນ',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'ສູນລວມຊ່າງສ້ອມແປງມືອາຊີບ, ປະຫວັດຄວາມຊຳນານ ແລະ ຕຳແໜ່ງຕົວຈິງ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'ລວບລວມລາຍຊື່ຊ່າງສ້ອມແປງທີ່ຜ່ານການຢືນຢັນຕົວຕົນ (KYC), ປະຫວັດການເຮັດວຽກຕົວຈິງ, ໃບຢັ້ງຢືນສີມື ແລະ ພິກັດ GPS ທີ່ຕັ້ງ.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 16),

              // 4 KPI Metric Boxes
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 230,
                  mainAxisExtent: 74,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                children: [
                  _DirectoryStatBox(
                    icon: Icons.people_alt_rounded,
                    iconColor: const Color(0xFF818CF8),
                    bgColor: const Color(0xFF1E293B),
                    borderColor: const Color(0xFF334155),
                    label: 'ຊ່າງທັງໝົດ',
                    value: '${allTechs.length} ຄົນ',
                  ),
                  _DirectoryStatBox(
                    icon: Icons.circle,
                    iconColor: const Color(0xFF10B981),
                    bgColor: const Color(0xFF064E3B).withValues(alpha: 0.7),
                    borderColor: const Color(0xFF059669),
                    label: 'ພ້ອມຮັບງານດຽວນີ້',
                    value: '${availableTechs.length} ຄົນ',
                  ),
                  _DirectoryStatBox(
                    icon: Icons.circle,
                    iconColor: const Color(0xFFEF4444),
                    bgColor: const Color(0xFF450A0A).withValues(alpha: 0.65),
                    borderColor: const Color(0xFFDC2626),
                    label: 'ກຳລັງເຮັດວຽກໜ້າງານ',
                    value: '${busyTechs.length} ຄົນ',
                  ),
                  _DirectoryStatBox(
                    icon: Icons.verified_user_rounded,
                    iconColor: const Color(0xFF38BDF8),
                    bgColor: const Color(0xFF0C4A6E).withValues(alpha: 0.7),
                    borderColor: const Color(0xFF0284C7),
                    label: 'ຢືນຢັນ KYC',
                    value: '100% ປອດໄພ',
                  ),
                ],
              ),
            ],
          ),
        ),
        ],
      ],
    );
  }
}

class _GpsStatusFilterPill extends StatelessWidget {
  final String label;
  final Color? dotColor;
  final bool isSelected;
  final Color activeBg;
  final Color activeTextColor;
  final Color? borderColor;
  final VoidCallback onTap;

  const _GpsStatusFilterPill({
    required this.label,
    this.dotColor,
    required this.isSelected,
    required this.activeBg,
    required this.activeTextColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? (borderColor ?? Colors.white)
                : const Color(0xFF334155),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? activeTextColor : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationDropdownPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _LocationDropdownPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(width: 3),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 15,
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _TechnicianMapPin extends StatelessWidget {
  final TechnicianModel technician;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _TechnicianMapPin({
    required this.technician,
    required this.isHighlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = technician.isAvailable
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Circular Photo Avatar with Green/Red Ring
          Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: isHighlighted ? const Color(0xFFF59E0B) : statusColor,
                width: isHighlighted ? 3.5 : 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: UserAvatar(
              avatarUrl: technician.avatarUrl,
              fallbackText: technician.name,
              radius: 17,
            ),
          ),
          const SizedBox(height: 3),
          // Dark Floating Label Badge: Name + Rating + Status
          Container(
            constraints: const BoxConstraints(maxWidth: 165),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isHighlighted
                    ? const Color(0xFFF59E0B)
                    : Colors.white24,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        technician.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.amber,
                      size: 11,
                    ),
                    Text(
                      '${technician.totalStars}',
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      technician.isAvailable ? 'ພ້ອມຮັບງານ' : 'ຕິດວຽກ',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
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
}

class _DirectoryStatBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;
  final String label;
  final String value;

  const _DirectoryStatBox({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// CustomPainter rendering Vientiane map background (Mekong River, roads, and landmarks)
class _VientianeMapPainter extends CustomPainter {
  final bool isSatellite;

  const _VientianeMapPainter({required this.isSatellite});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Land background
    final bgPaint = Paint()
      ..color =
          isSatellite ? const Color(0xFF1B3B2B) : const Color(0xFFF1F5F2);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // 2. Green park / forest zones
    final parkPaint = Paint()
      ..color = isSatellite
          ? const Color(0xFF143022)
          : const Color(0xFFDCECD5).withValues(alpha: 0.7);
    canvas.drawCircle(
        Offset(size.width * 0.72, size.height * 0.28), 65, parkPaint);
    canvas.drawCircle(
        Offset(size.width * 0.25, size.height * 0.20), 50, parkPaint);

    // 3. Mekong River winding along bottom-left to bottom-right
    final riverPath = Path()
      ..moveTo(0, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.76,
        size.width * 0.48,
        size.height * 0.78,
      )
      ..quadraticBezierTo(
        size.width * 0.56,
        size.height * 0.85,
        size.width * 0.54,
        size.height,
      )
      ..lineTo(size.width * 0.47, size.height)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.84,
        size.width * 0.22,
        size.height * 0.82,
      )
      ..lineTo(0, size.height * 0.64)
      ..close();

    final riverPaint = Paint()
      ..color =
          isSatellite ? const Color(0xFF0E4B68) : const Color(0xFF93C5FD);
    canvas.drawPath(riverPath, riverPaint);

    // 4. Major Vientiane Road Arteries (Route 13, Kaysone Phomvihane, Samsenthai, T4)
    final roadPaint = Paint()
      ..color = isSatellite
          ? Colors.amber.withValues(alpha: 0.45)
          : const Color(0xFFFCD34D)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    final minorRoadPaint = Paint()
      ..color = isSatellite ? Colors.white24 : Colors.white
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final r1 = Path()
      ..moveTo(size.width * 0.35, 0)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.45,
        size.width * 0.55,
        size.height * 0.78,
      );
    canvas.drawPath(r1, roadPaint);

    final r2 = Path()
      ..moveTo(size.width * 0.50, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.65,
        size.height * 0.35,
        size.width * 0.85,
        0,
      );
    canvas.drawPath(r2, roadPaint);

    final r3 = Path()
      ..moveTo(size.width * 0.20, size.height * 0.35)
      ..lineTo(size.width * 0.90, size.height * 0.55);
    canvas.drawPath(r3, minorRoadPaint);
  }

  @override
  bool shouldRepaint(covariant _VientianeMapPainter oldDelegate) =>
      oldDelegate.isSatellite != isSatellite;
}
