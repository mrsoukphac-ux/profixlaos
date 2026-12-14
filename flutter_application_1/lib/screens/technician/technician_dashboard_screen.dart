import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/technician_provider.dart';
import '../../services/live_gps_service.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/live_gps_tracking_section.dart';
import '../../widgets/top_account_logout_bar.dart';

/// Technician Dashboard Screen: Availability Toggle, Earnings Summary, Job Stats,
/// and Incoming Job Requests with Double-Booking Prevention.
class TechnicianDashboardScreen extends StatelessWidget {
  const TechnicianDashboardScreen({super.key});

  void _showAddCategoryDialog(
    BuildContext context, {
    required String technicianName,
  }) {
    final nameLaoCtrl = TextEditingController();
    final nameEnCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedIcon = 'general';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.add_circle_outline_rounded,
                  color: AppTheme.primaryColor),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ເພີ່ມປະເພດວຽກໃໝ່',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameLaoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ຊື່ປະເພດວຽກ (ພາສາລາວ) *',
                      hintText: 'ເຊັ່ນ: ຊ່າງຕິດຕັ້ງໂຊລ້າເຊວ / ຕັດຫຍ້າສວນ',
                      prefixIcon: Icon(Icons.work_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameEnCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ຊື່ປະເພດວຽກ (ພາສາອັງກິດ)',
                      hintText: 'ເຊັ່ນ: Solar Installation / Gardening',
                      prefixIcon: Icon(Icons.translate_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'ລາຍລະອຽດບໍລິການ',
                      hintText: 'ອະທິບາຍໜ້າວຽກສັ້ນໆໃຫ້ລູກຄ້າເຂົ້າໃຈ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedIcon,
                    decoration: const InputDecoration(labelText: 'ໄອຄອນປະເພດວຽກ'),
                    items: const [
                      DropdownMenuItem(
                        value: 'general',
                        child: Text('🔧 ສ້ອມແປງທົ່ວໄປ'),
                      ),
                      DropdownMenuItem(
                        value: 'electrical',
                        child: Text('⚡ ໄຟຟ້າ'),
                      ),
                      DropdownMenuItem(
                        value: 'plumbing',
                        child: Text('🚰 ປະປາ'),
                      ),
                      DropdownMenuItem(
                        value: 'ac',
                        child: Text('❄️ ແອ / ຄວາມເຢັນ'),
                      ),
                      DropdownMenuItem(
                        value: 'cleaning',
                        child: Text('🧹 ອະນາໄມ / ທຳຄວາມສະອາດ'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedIcon = val);
                      }
                    },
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
            ElevatedButton.icon(
              onPressed: () async {
                final nameLao = nameLaoCtrl.text.trim();
                if (nameLao.isEmpty) return;
                final messenger = ScaffoldMessenger.of(context);
                await context.read<TechnicianProvider>().addNewCategory(
                      nameLao: nameLao,
                      nameEn: nameEnCtrl.text.trim().isEmpty
                          ? nameLao
                          : nameEnCtrl.text.trim(),
                      descriptionLao: descCtrl.text.trim().isEmpty
                          ? 'ບໍລິການ$nameLao ໂດຍຊ່າງມືອາຊີບ ProfixLaos'
                          : descCtrl.text.trim(),
                      iconName: selectedIcon,
                      addedBy: technicianName,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'ເພີ່ມປະເພດວຽກ "$nameLao" ແລ້ວ — ຊິງຂຶ້ນໜ້າລູກຄ້າ & Admin ທັນທີ!',
                    ),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              },
              icon: const Icon(Icons.cloud_upload_rounded, size: 17),
              label: const Text('ບັນທຶກ & ຊິງທັນທີ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final techProvider = context.watch<TechnicianProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    final techId = auth.currentUser?.technicianId ?? 'tech_01';
    final techProfile = techProvider.getTechnicianById(techId);
    final incomingRequests =
        bookingProvider.incomingRequestsForTechnician(techId);
    final activeJobs = bookingProvider
        .activeAndHistoryJobsForTechnician(techId)
        .where((b) => b.status.isActiveJob)
        .toList();
    final completedJobs = bookingProvider
        .activeAndHistoryJobsForTechnician(techId)
        .where((b) => b.status == BookingStatus.completed)
        .toList();
    final totalEarnings =
        bookingProvider.totalEarningsForTechnician(techId);

    final isPhone = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: isPhone ? 48 : 130,
        leading: isPhone
            ? IconButton(
                tooltip: 'ກັບໜ້າແລກ',
                onPressed: () => auth.switchRole(UserRole.customer),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              )
            : Padding(
                padding: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
                child: TextButton.icon(
                  onPressed: () => auth.switchRole(UserRole.customer),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 17),
                  label: const Text(
                    'ກັບໜ້າແລກ',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
        title: Text(
          isPhone ? 'ໜ້າຫຼັກຊ່າງ' : 'ໜ້າຫຼັກຊ່າງ - ຈັດການຄິວງານ',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [
          TopAccountLogoutBar(showFunctionsHubButton: false),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Availability Status Switch Card
          if (techProfile != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: techProfile.isAvailable
                      ? [const Color(0xFF1B5E20), const Color(0xFF2E7D32)]
                      : [Colors.blueGrey.shade700, Colors.blueGrey.shade500],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Icon(
                      techProfile.isAvailable
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          techProfile.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          techProfile.isAvailable
                              ? 'ສະຖານະ: ເປີດຮັບຄິວງານສ້ອມແປງ/ອະນາໄມ'
                              : 'ສະຖານະ: ປິດຮັບງານຊົ່ວຄາວ',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: techProfile.isAvailable,
                    activeThumbColor: Colors.white,
                    activeTrackColor: Colors.greenAccent.shade400,
                    onChanged: (_) =>
                        techProvider.toggleTechnicianAvailability(techId),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),

          // Real-Time Live GPS Sharing Card (Broadcasts Technician's real phone GPS to Firebase!)
          ListenableBuilder(
            listenable: LiveGpsService.instance,
            builder: (context, _) {
              final gps = LiveGpsService.instance;
              final techPhone =
                  techProfile?.phone ?? auth.currentUser?.phone ?? '020 9988 7766';
              final techName =
                  techProfile?.name ?? auth.currentUser?.name ?? 'ຊ່າງ ProfixLaos';
              final techCat = techProfile?.categoryNameLao ?? 'ຊ່າງສ້ອມແປງ';

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: gps.isSharing
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: gps.isSharing
                        ? const Color(0xFF10B981)
                        : const Color(0xFF93C5FD),
                    width: 1.4,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: gps.isSharing
                              ? const Color(0xFF059669)
                              : AppTheme.primaryColor,
                          child: Icon(
                            gps.isSharing
                                ? Icons.sensors_rounded
                                : Icons.gps_fixed_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                gps.isSharing
                                    ? '🟢 ກຳລັງແຊຣ໌ GPS ແທ້ສົດໆ (LIVE)'
                                    : '📡 ແຊຣ໌ຕຳແໜ່ງ GPS ແທ້ໃຫ້ລູກຄ້າຕິດຕາມ',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: gps.isSharing
                                      ? const Color(0xFF065F46)
                                      : AppTheme.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                gps.isSharing
                                    ? 'ເບີ: ${gps.sharingPhone} • ພິກັດ ${gps.myLat?.toStringAsFixed(4)}, ${gps.myLng?.toStringAsFixed(4)}'
                                    : 'ເປີດສະວິດເພື່ອສົ່ງພິກັດມືຖືແທ້ ($techPhone) ຂຶ້ນແຜນທີ່ສົດ',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: gps.isSharing,
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF10B981),
                          onChanged: gps.isBusy
                              ? null
                              : (val) async {
                                  if (val) {
                                    final ok = await gps.startSharing(
                                      phone: techPhone,
                                      name: techName,
                                      role: 'technician',
                                      category: techCat,
                                    );
                                    if (!ok &&
                                        context.mounted &&
                                        gps.lastError != null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(gps.lastError!),
                                          backgroundColor:
                                              const Color(0xFFDC2626),
                                        ),
                                      );
                                    }
                                  } else {
                                    await gps.stopSharing();
                                  }
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => showLiveGpsTrackingModal(context),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.map_rounded, size: 16),
                        label: const Text(
                          'ເປີດແຜນທີ່ GPS ແທ້ / ປ່ຽນເບີແຊຣ໌',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Technician Earnings Summary Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.accentColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor:
                          AppTheme.accentColor.withValues(alpha: 0.14),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: AppTheme.accentColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ລາຍຮັບສະສົມຈາກວຽກທີ່ສຳເລັດ',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'ຄິດໄລ່ຈາກວຽກສ້ອມແປງ/ອະນາໄມທີ່ສຳເລັດແລ້ວ',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  AppTheme.formatKip(totalEarnings),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accentColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Service Categories Counter & Real-Time Add Category Card for Technicians
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.category_rounded,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ປະເພດວຽກທັງໝົດໃນລະບົບ (${techProvider.categories.length} ປະເພດ)',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const Text(
                            'ເພີ່ມປະເພດວຽກໃໝ່ ➔ ຊິງຂຶ້ນໜ້າລູກຄ້າ & Admin ແບບ Real-time ທັນທີ',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isPhone) ...[
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _showAddCategoryDialog(
                          context,
                          technicianName:
                              techProfile?.name ?? auth.currentUser?.name ?? 'ຊ່າງ',
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 17),
                        label: const Text(
                          'ເພີ່ມປະເພດວຽກ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (isPhone) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showAddCategoryDialog(
                        context,
                        technicianName:
                            techProfile?.name ?? auth.currentUser?.name ?? 'ຊ່າງ',
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text(
                        'ເພີ່ມປະເພດວຽກໃໝ່ (ຊິງຂຶ້ນລູກຄ້າ & Admin ທັນທີ)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: techProvider.categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, idx) {
                      final cat = techProvider.categories[idx];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          '${idx + 1}. ${cat.nameLao}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Summary Metrics Row
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'ລໍຖ້າຕອບຮັບ',
                  count: '${incomingRequests.length}',
                  color: AppTheme.warningColor,
                  icon: Icons.notification_important_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'ກຳລັງດຳເນີນງານ',
                  count: '${activeJobs.length}',
                  color: AppTheme.primaryColor,
                  icon: Icons.handyman_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'ສຳເລັດແລ້ວ',
                  count: '${completedJobs.length}',
                  color: AppTheme.successColor,
                  icon: Icons.verified_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Incoming Requests Header
          Text(
            'ຄຳຂໍຈອງບໍລິການເຂົ້າໃໝ່ (${incomingRequests.length})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),

          if (incomingRequests.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_rounded,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'ຍັງບໍ່ມີຄຳຂໍຈອງຊ່າງເຂົ້າໃໝ່ໃນຂະນະນີ້',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...incomingRequests.map(
              (booking) => BookingCard(
                booking: booking,
                isTechnicianView: true,
                onAccept: () async {
                  final ok = await bookingProvider.updateStatus(
                    bookingId: booking.id,
                    newStatus: BookingStatus.accepted,
                    technicianNote: 'ຊ່າງຮັບງານແລ້ວ ຈະເຂົ້າໄປຕາມນັດໝາຍ',
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'ຮັບງານສຳເລັດ! ກວດເບິ່ງໃນແຖບ "ວຽກຂອງຂ້ອຍ"'
                              : (bookingProvider.errorMessage ??
                                  'ບໍ່ສາມາດຮັບງານໄດ້'),
                        ),
                        backgroundColor:
                            ok ? AppTheme.successColor : AppTheme.dangerColor,
                      ),
                    );
                  }
                },
                onReject: () async {
                  await bookingProvider.updateStatus(
                    bookingId: booking.id,
                    newStatus: BookingStatus.rejected,
                    technicianNote: 'ຂໍອະໄພ ຊ່າງຕິດຄິວງານອື່ນໃນຊ່ວງເວລາດັ່ງກ່າວ',
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String count;
  final Color color;
  final IconData icon;

  const _MetricTile({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            count,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
