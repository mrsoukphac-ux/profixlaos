import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/technician_provider.dart';
import '../../widgets/customer_loyalty_rewards_card.dart';
import '../../widgets/customer_reviews_section.dart';
import '../../widgets/profix_side_drawer.dart';
import '../../widgets/rate_technician_dialog.dart';
import '../../widgets/user_avatar.dart';
import '../customer/technician_detail_screen.dart';

/// Shared Profile Tab (ໂປຣໄຟລ໌) showing User Info, Role Badge, 3-Role Switcher (Customer / Technician / Admin),
/// API Config & Logout
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfileDialog(BuildContext context, UserModel user) {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final addressCtrl = TextEditingController(text: user.address);
    final auth = context.read<AuthProvider>();
    final techProvider = context.read<TechnicianProvider>();
    final techProfile = user.role == UserRole.technician
        ? techProvider.getTechnicianById(user.technicianId ?? 'tech_01')
        : null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.manage_accounts_rounded, color: AppTheme.primaryColor),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'ແກ້ໄຂໂປຣໄຟລ໌ & ຮູບພາບ',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Quick Avatar & Cover Customization Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          showAvatarPickerDialog(
                            context: context,
                            currentName: user.name,
                            currentAvatarUrl:
                                auth.currentUser?.avatarUrl ?? techProfile?.avatarUrl,
                            onAvatarSelected: (newUrl) async {
                              await auth.updateAvatarUrl(newUrl);
                              if (techProfile != null) {
                                await techProvider.updateTechnicianAvatar(
                                  technicianId: techProfile.id,
                                  avatarUrl: newUrl,
                                );
                              }
                            },
                          );
                        },
                        icon: const Icon(Icons.camera_alt_rounded, size: 17),
                        label: const Text(
                          'ປ່ຽນຮູບໂປຣໄຟລ໌',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          showCoverBackgroundPickerDialog(
                            context: context,
                            currentCoverUrl: auth.currentUser?.coverImageUrl,
                            onCoverSelected: (newCover) async {
                              await auth.updateCoverImageUrl(newCover);
                            },
                          );
                        },
                        icon: const Icon(Icons.wallpaper_rounded, size: 17),
                        label: const Text(
                          'ປ່ຽນຮູບພື້ນຫຼັງ',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ຊື່ ແລະ ນາມສະກຸນ',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ເບີໂທລະສັບ',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'ທີ່ຢູ່',
                    prefixIcon: Icon(Icons.location_on_outlined),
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
          ElevatedButton.icon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final newName = nameCtrl.text.trim();
              final newPhone = phoneCtrl.text.trim();
              final newAddress = addressCtrl.text.trim();
              if (newName.isEmpty) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('ກະລຸນາປ້ອນຊື່ ແລະ ນາມສະກຸນ'),
                    backgroundColor: AppTheme.dangerColor,
                  ),
                );
                return;
              }
              await auth.updateProfile(
                name: newName,
                phone: newPhone,
                address: newAddress,
              );
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
              messenger.showSnackBar(
                SnackBar(
                  content: Text('ບັນທຶກຊື່ "$newName" ສຳເລັດແລ້ວ!'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('ບັນທຶກ'),
          ),
        ],
      ),
    );
  }

  void _showApiConfigDialog(BuildContext context) {
    final auth = context.read<AuthProvider>();
    bool useMock = auth.useMockData;
    final urlCtrl = TextEditingController(text: auth.baseUrl);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('ຕັ້ງຄ່າການເຊື່ອມຕໍ່ REST API'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'ໃຊ້ຂໍ້ມູນຈຳລອງ (Mock Mode)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'ເປີດໄວ້ເພື່ອທົດສອບ UI ໂດຍບໍ່ຕ້ອງຕໍ່ເຊີບເວີຈິງ',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: useMock,
                  onChanged: (val) => setDialogState(() => useMock = val),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: urlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'API Base URL',
                    hintText: 'http://10.0.2.2/profixlaos_api/api',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('ປິດ'),
            ),
            ElevatedButton(
              onPressed: () {
                auth.updateApiSettings(
                  useMock: useMock,
                  newBaseUrl: urlCtrl.text,
                );
                context.read<TechnicianProvider>().loadInitialData();
                Navigator.of(ctx).pop();
              },
              child: const Text('ບັນທຶກການຕັ້ງຄ່າ'),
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
    final user = auth.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final techProfile = user.role == UserRole.technician
        ? techProvider.getTechnicianById(user.technicianId ?? 'tech_01')
        : null;
    final lang = auth.language;

    // Customer live rating stats & review history (updates immediately when customer rates!)
    final customerBookings = bookingProvider.bookingsForCustomer(user.id);
    final ratedCustomerBookings =
        customerBookings.where((b) => b.customerRating != null).toList();
    final unratedCompletedBookings =
        bookingProvider.unratedCompletedBookingsForCustomer(user.id);
    final totalStarsGiven = ratedCustomerBookings.fold<int>(
      0,
      (sum, b) => sum + (b.customerRating?.round() ?? 0),
    );
    final avgStarsGiven = ratedCustomerBookings.isEmpty
        ? 0.0
        : totalStarsGiven / ratedCustomerBookings.length;

    return Scaffold(
      drawer: const ProFixSideDrawer(),
      appBar: AppBar(
        title: Text(
          AppStrings.tr(
            lang,
            lo: 'ໂປຣໄຟລ໌ຜູ້ໃຊ້',
            th: 'โปรไฟล์ผู้ใช้',
            en: 'User Profile',
          ),
        ),
        actions: [
          LanguageSelectorButton(
            currentLanguage: lang,
            onLanguageChanged: (newLang) => auth.setLanguage(newLang),
            darkBackground: true,
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => _showEditProfileDialog(context, user),
            tooltip: AppStrings.tr(
              lang,
              lo: 'ແກ້ໄຂໂປຣໄຟລ໌',
              th: 'แก้ไขโปรไฟล์',
              en: 'Edit Profile',
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Header Card with Customizable Cover/Background & Avatar
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                // Full-bleed Customizable Cover Banner + Overlapping Avatar
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 48),
                      child: GestureDetector(
                        onTap: () {
                          showCoverBackgroundPickerDialog(
                            context: context,
                            currentCoverUrl: user.coverImageUrl,
                            onCoverSelected: (newCover) async {
                              await auth.updateCoverImageUrl(newCover);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('ປ່ຽນຮູບພາບພື້ນຫຼັງສຳເລັດແລ້ວ!'),
                                    backgroundColor: AppTheme.successColor,
                                  ),
                                );
                              }
                            },
                          );
                        },
                        child: Stack(
                          children: [
                            ProfileCoverBackground(
                              coverImageUrl: user.coverImageUrl,
                              height: 152,
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Material(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () {
                                    showCoverBackgroundPickerDialog(
                                      context: context,
                                      currentCoverUrl: user.coverImageUrl,
                                      onCoverSelected: (newCover) async {
                                        await auth.updateCoverImageUrl(newCover);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'ປ່ຽນຮູບພາບພື້ນຫຼັງສຳເລັດແລ້ວ!',
                                              ),
                                              backgroundColor: AppTheme.successColor,
                                            ),
                                          );
                                        }
                                      },
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.wallpaper_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'ປ່ຽນພື້ນຫຼັງ',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Circular Profile Avatar overlapping Cover bottom edge
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: UserAvatar(
                          avatarUrl: user.avatarUrl ?? techProfile?.avatarUrl,
                          fallbackText: user.name,
                          fallbackIcon: user.role == UserRole.technician
                              ? Icons.engineering_rounded
                              : user.role == UserRole.admin
                                  ? Icons.admin_panel_settings_rounded
                                  : Icons.person_rounded,
                          radius: 44,
                          onEditTap: () {
                            showAvatarPickerDialog(
                              context: context,
                              currentName: user.name,
                              currentAvatarUrl:
                                  user.avatarUrl ?? techProfile?.avatarUrl,
                              onAvatarSelected: (newUrl) async {
                                await auth.updateAvatarUrl(newUrl);
                                if (techProfile != null) {
                                  await techProvider.updateTechnicianAvatar(
                                    technicianId: techProfile.id,
                                    avatarUrl: newUrl,
                                  );
                                }
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('ປ່ຽນຮູບໂປຣໄຟລ໌ສຳເລັດແລ້ວ!'),
                                      backgroundColor: AppTheme.successColor,
                                    ),
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Column(
                    children: [
                      Text(
                        AppStrings.personName(lang, user.name),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: user.role == UserRole.technician
                              ? AppTheme.accentColor.withValues(alpha: 0.15)
                              : AppTheme.primaryColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          AppStrings.roleShortLabel(lang, user.role.value),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: user.role == UserRole.technician
                                ? AppTheme.accentColor
                                : AppTheme.primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3 Clean Action Pills: Change Avatar, Change Cover, Edit Profile Info
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              showAvatarPickerDialog(
                                context: context,
                                currentName: user.name,
                                currentAvatarUrl:
                                    user.avatarUrl ?? techProfile?.avatarUrl,
                                onAvatarSelected: (newUrl) async {
                                  await auth.updateAvatarUrl(newUrl);
                                  if (techProfile != null) {
                                    await techProvider.updateTechnicianAvatar(
                                      technicianId: techProfile.id,
                                      avatarUrl: newUrl,
                                    );
                                  }
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('ປ່ຽນຮູບໂປຣໄຟລ໌ສຳເລັດແລ້ວ!'),
                                        backgroundColor: AppTheme.successColor,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.primaryColor,
                              side: BorderSide(
                                color: AppTheme.primaryColor.withValues(alpha: 0.35),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.camera_alt_outlined, size: 16),
                            label: const Text(
                              'ປ່ຽນຮູບໂປຣໄຟລ໌',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              showCoverBackgroundPickerDialog(
                                context: context,
                                currentCoverUrl: user.coverImageUrl,
                                onCoverSelected: (newCover) async {
                                  await auth.updateCoverImageUrl(newCover);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'ປ່ຽນຮູບພາບພື້ນຫຼັງສຳເລັດແລ້ວ!',
                                        ),
                                        backgroundColor: AppTheme.successColor,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF0369A1),
                              side: const BorderSide(color: Color(0xFFBAE6FD)),
                              backgroundColor: const Color(0xFFF0F9FF),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.wallpaper_rounded, size: 16),
                            label: const Text(
                              'ປ່ຽນພື້ນຫຼັງ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _showEditProfileDialog(context, user),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.edit_rounded, size: 16),
                            label: const Text(
                              'ແກ້ໄຂໂປຣໄຟລ໌',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 26),
                      if (user.role != UserRole.customer) ...[
                        _ProfileDetailRow(
                          icon: Icons.email_outlined,
                          label: AppStrings.tr(lang,
                              lo: 'ອີເມວ', th: 'อีเมล', en: 'Email'),
                          value: user.email,
                        ),
                        const SizedBox(height: 10),
                      ],
                      _ProfileDetailRow(
                        icon: Icons.phone_outlined,
                        label: AppStrings.tr(lang,
                            lo: 'ເບີໂທລະສັບ', th: 'เบอร์โทรศัพท์', en: 'Phone'),
                        value: user.phone,
                      ),
                      const SizedBox(height: 10),
                      _ProfileDetailRow(
                        icon: Icons.location_on_outlined,
                        label: AppStrings.tr(lang,
                            lo: 'ທີ່ຢູ່', th: 'ที่อยู่', en: 'Address'),
                        value: AppStrings.locationName(lang, user.address),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Customer Loyalty Points & Company Gift Redemption Card (+1 per completed job: 10 to 100 uses!)
          if (user.role == UserRole.customer) ...[
            CustomerLoyaltyRewardsCard(customerId: user.id),
            const SizedBox(height: 14),
          ],

          // Customer Live Ratings & Reviews Given Card (updates immediately!)
          if (user.role == UserRole.customer) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFFCD34D),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFF59E0B),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  AppStrings.tr(
                                    lang,
                                    lo: 'ຣີວິວຂອງຂ້ອຍ',
                                    th: 'รีวิวของฉัน',
                                    en: 'My Reviews',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '$totalStarsGiven ★ (${ratedCustomerBookings.length} ${AppStrings.tr(lang, lo: 'ຄັ້ງ', th: 'ครั้ง', en: 'rated')})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Summary Metrics Row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFFDE68A),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${ratedCustomerBookings.length}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFD97706),
                                  ),
                                ),
                                Text(
                                  AppStrings.tr(
                                    lang,
                                    lo: 'ຈຳນວນຣີວິວ',
                                    th: 'จำนวนรีวิว',
                                    en: 'Reviews',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFBFDBFE),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  ratedCustomerBookings.isEmpty
                                      ? '0.0 ★'
                                      : '${avgStarsGiven.toStringAsFixed(1)} ★',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                                Text(
                                  AppStrings.tr(
                                    lang,
                                    lo: 'ຄ່າສະເລ່ຍ',
                                    th: 'ค่าเฉลี่ย',
                                    en: 'Average',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFBBF7D0),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '$totalStarsGiven ★',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.successColor,
                                  ),
                                ),
                                Text(
                                  AppStrings.tr(
                                    lang,
                                    lo: 'ລວມດາວ',
                                    th: 'รวมดาว',
                                    en: 'Total Stars',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Pending completed jobs ready to rate right from profile
                    if (unratedCompletedBookings.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFDBA74)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.notifications_active_rounded,
                              color: Color(0xFFEA580C),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppStrings.tr(
                                  lang,
                                  lo: 'ມີ ${unratedCompletedBookings.length} ງານສຳເລັດແລ້ວ ລໍຖ້າໃຫ້ຄະແນນດາວ',
                                  th: 'มี ${unratedCompletedBookings.length} งานเสร็จแล้ว รอให้คะแนนดาว',
                                  en: '${unratedCompletedBookings.length} completed job(s) waiting for rating',
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF9A3412),
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => showRateTechnicianDialog(
                                context: context,
                                booking: unratedCompletedBookings.first,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD97706),
                                foregroundColor: Colors.white,
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                              ),
                              icon: const Icon(Icons.star_rounded, size: 15),
                              label: Text(
                                AppStrings.tr(
                                  lang,
                                  lo: 'ໃຫ້ດາວ',
                                  th: 'ให้ดาว',
                                  en: 'Rate',
                                ),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // List of submitted star ratings
                    if (ratedCustomerBookings.isNotEmpty) ...[
                      const Divider(height: 22),
                      ...ratedCustomerBookings.map((b) {
                        final ratedDateStr = DateFormat('dd/MM/yyyy')
                            .format(b.ratedAt ?? b.scheduledDate);
                        final stars = b.customerRating?.round() ?? 5;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${AppStrings.personName(lang, b.technicianName)} (${AppStrings.categoryName(lang, b.categoryNameLao)})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    ratedDateStr,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  ...List.generate(
                                    5,
                                    (idx) => Icon(
                                      idx < stars
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      size: 16,
                                      color: const Color(0xFFF59E0B),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$stars / 5 ${AppStrings.tr(lang, lo: 'ດາວ', th: 'ดาว', en: 'Stars')}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                ],
                              ),
                              if (b.customerReview != null &&
                                  b.customerReview!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  b.customerReview!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Technician Specific Service Card
          if (techProfile != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'ຂໍ້ມູນບໍລິການຊ່າງຂອງຂ້ອຍ',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                showEditTechnicianDetailsDialog(
                                  context: context,
                                  technician: techProfile,
                                );
                              },
                              icon: const Icon(
                                Icons.edit_note_rounded,
                                size: 17,
                              ),
                              label: const Text('ແກ້ໄຂຂໍ້ຄວາມຊ່າງ'),
                            ),
                            Switch(
                              value: techProfile.isAvailable,
                              onChanged: (_) => techProvider
                                  .toggleTechnicianAvailability(techProfile.id),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Live Technician Star Rating & Review Count Banner
                    Container(
                      margin: const EdgeInsets.only(top: 6, bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFF59E0B),
                            size: 22,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${AppStrings.formatStars(lang, techProfile.totalStars)} (${AppStrings.formatReviews(lang, techProfile.reviewCount)}) • ${AppStrings.tr(lang, lo: 'ປິດງານແລ້ວ', th: 'ปิดงานแล้ว', en: 'Completed')}: ${techProfile.completedJobs}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'ໝວດໝູ່: ${techProfile.categoryNameLao} • ລາຄາເລີ່ມຕົ້ນ: ${AppTheme.formatKip(techProfile.startingPriceKip)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: techProfile.skills
                          .map(
                            (s) => Chip(
                              label: Text(
                                s,
                                style: const TextStyle(fontSize: 12),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Live Customer Reviews & Star Audit (Row View & Dashboard View)
            CustomerReviewsSection(technician: techProfile),
            const SizedBox(height: 14),
          ],

          // Role Switcher Card (Customer / Technician / Admin)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ສະຫຼັບບົດບາດ (Demo Mode)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: UserRole.values.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final role = entry.value;
                      final isSelected = user.role == role;
                      final shortLabel = role == UserRole.customer
                          ? 'ລູກຄ້າ'
                          : role == UserRole.technician
                              ? 'ຊ່າງ'
                              : 'Admin';
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: idx == 0 ? 0 : 4,
                            right: idx == UserRole.values.length - 1 ? 0 : 4,
                          ),
                          child: InkWell(
                            onTap: () => auth.switchRole(role),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryColor
                                        .withValues(alpha: 0.14)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : const Color(0xFFCBD5E1),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isSelected) ...[
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 15,
                                      color: AppTheme.primaryColor,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    shortLabel,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? AppTheme.primaryColor
                                          : AppTheme.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Settings Card
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.edit_note_rounded,
                    color: AppTheme.primaryColor,
                  ),
                  title: const Text('ແກ້ໄຂຂໍ້ມູນໂປຣໄຟລ໌'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showEditProfileDialog(context, user),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.cloud_sync_outlined,
                    color: AppTheme.primaryLight,
                  ),
                  title: const Text('ຕັ້ງຄ່າເຊີບເວີ REST API / Mock Mode'),
                  subtitle: Text(
                    auth.useMockData
                        ? 'ປັດຈຸບັນ: ໂໝດຂໍ້ມູນຈຳລອງ (Mock Mode)'
                        : 'ປັດຈຸບັນ: ${auth.baseUrl}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showApiConfigDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Logout Button
          OutlinedButton.icon(
            onPressed: () => auth.logout(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.dangerColor,
              side: const BorderSide(color: AppTheme.dangerColor),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('ອອກຈາກລະບົບ (Logout)'),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppTheme.textSecondary),
        const SizedBox(width: 10),
        Text(
          '$label:',
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13.5,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
        ),
      ],
    );
  }
}
