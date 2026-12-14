import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../models/service_category_model.dart';
import '../../models/technician_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/technician_provider.dart';
import '../../widgets/customer_reviews_section.dart';
import '../../widgets/lao_address_picker.dart';
import '../../widgets/user_avatar.dart';
import 'create_booking_screen.dart';

/// Reusable Dialog allowing Technicians (or Demo users) to edit all technician texts:
/// Name, Category, Starting Price, Experience Years, Service Location (Province & District),
/// Phone, About/Bio ("ກ່ຽວກັບຊ່າງ"), and Skills ("ທັກສະ ແລະ ຄວາມຊ່ຽວຊານ").
Future<void> showEditTechnicianDetailsDialog({
  required BuildContext context,
  required TechnicianModel technician,
}) async {
  final techProvider = context.read<TechnicianProvider>();
  final nameCtrl = TextEditingController(text: technician.name);
  final phoneCtrl = TextEditingController(text: technician.phone);
  final priceCtrl =
      TextEditingController(text: technician.startingPriceKip.toString());
  final expCtrl =
      TextEditingController(text: technician.experienceYears.toString());
  final bioCtrl = TextEditingController(text: technician.bioLao);
  final skillInputCtrl = TextEditingController();

  String selectedProvince =
      LaoLocationData.provinces.contains(technician.province)
          ? technician.province
          : 'ນະຄອນຫຼວງວຽງຈັນ';
  List<String> availableDistricts =
      LaoLocationData.districtsFor(selectedProvince);
  String selectedDistrict = availableDistricts.contains(technician.district)
      ? technician.district
      : (availableDistricts.isNotEmpty
          ? availableDistricts.first
          : technician.district);

  ServiceCategoryModel selectedCategory = techProvider.categories.firstWhere(
    (c) => c.id == technician.categoryId,
    orElse: () => techProvider.categories.first,
  );

  List<String> currentSkills = List<String>.from(technician.skills);

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final districts = LaoLocationData.districtsFor(selectedProvince);
        if (!districts.contains(selectedDistrict) && districts.isNotEmpty) {
          selectedDistrict = districts.first;
        }

        void addSkill() {
          final raw = skillInputCtrl.text.trim();
          if (raw.isEmpty) return;
          final parts = raw
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty && !currentSkills.contains(s))
              .toList();
          if (parts.isNotEmpty) {
            setModalState(() {
              currentSkills.addAll(parts);
              skillInputCtrl.clear();
            });
          }
        }

        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: AppTheme.primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ແກ້ໄຂຂໍ້ມູນຊ່າງ & ລາຍລະອຽດບໍລິການ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'ແປງຊື່, ເບີໂທ, ລາຄາ, ພື້ນທີ່, ກ່ຽວກັບຊ່າງ ແລະ ທັກສະ',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Name & Category
                  const Text(
                    '1. ຊື່ຊ່າງ ແລະ ໝວດໝູ່ສາຂາວຽກ:',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ຊື່ຊ່າງ ຫຼື ຊື່ທີມງານ',
                      prefixIcon: Icon(Icons.engineering_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<ServiceCategoryModel>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'ໝວດໝູ່ / ສາຂາວຽກຊ່າງ',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: techProvider.categories.map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Text(c.nameLao),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // 2. Phone, Price & Experience
                  const Text(
                    '2. ເບີໂທຕິດຕໍ່, ລາຄາເລີ່ມຕົ້ນ ແລະ ປະສົບການ:',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ເບີໂທຕິດຕໍ່ຊ່າງ',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'ຄ່າບໍລິການເລີ່ມຕົ້ນ (ກີບ)',
                            prefixIcon: Icon(Icons.payments_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: expCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'ປະສົບການ (ປີ)',
                            prefixIcon: Icon(Icons.workspace_premium_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 3. Service Area (Province & District)
                  const Text(
                    '3. ພື້ນທີ່ໃຫ້ບໍລິການ (ແຂວງ ແລະ ເມືອງ):',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedProvince,
                    decoration: const InputDecoration(
                      labelText: 'ແຂວງ',
                      prefixIcon: Icon(Icons.map_outlined),
                    ),
                    items: LaoLocationData.provinces.map((prov) {
                      return DropdownMenuItem(
                        value: prov,
                        child: Text(prov),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() {
                          selectedProvince = val;
                          final newDists = LaoLocationData.districtsFor(val);
                          if (newDists.isNotEmpty) {
                            selectedDistrict = newDists.first;
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedDistrict,
                    decoration: const InputDecoration(
                      labelText: 'ເມືອງ',
                      prefixIcon: Icon(Icons.location_city_rounded),
                    ),
                    items: districts.map((dist) {
                      return DropdownMenuItem(
                        value: dist,
                        child: Text(dist),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedDistrict = val);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // 4. About / Bio ("ກ່ຽວກັບຊ່າງ")
                  const Text(
                    '4. ກ່ຽວກັບຊ່າງ (ຄຳອະທິບາຍປະສົບການ ແລະ ການຮັບປະກັນ):',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: bioCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'ຂໍ້ຄວາມແນະນຳກ່ຽວກັບຊ່າງ',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 5. Skills & Expertise ("ທັກສະ ແລະ ຄວາມຊ່ຽວຊານ")
                  const Text(
                    '5. ທັກສະ ແລະ ຄວາມຊ່ຽວຊານ (ລຶບ ຫຼື ເພີ່ມທັກສະໃໝ່ໄດ້):',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (currentSkills.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: currentSkills.map((skill) {
                        return InputChip(
                          avatar: const Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: AppTheme.successColor,
                          ),
                          label: Text(
                            skill,
                            style: const TextStyle(fontSize: 12),
                          ),
                          onDeleted: () {
                            setModalState(() {
                              currentSkills.remove(skill);
                            });
                          },
                          deleteIconColor: AppTheme.dangerColor,
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: skillInputCtrl,
                          onSubmitted: (_) => addSkill(),
                          decoration: const InputDecoration(
                            labelText: 'ພິມທັກສະໃໝ່ເພື່ອເພີ່ມ',
                            hintText: 'ເຊັ່ນ: ຕິດຕັ້ງໂຊລາເຊວ, ສ້ອມແປງດ່ວນ...',
                            prefixIcon: Icon(Icons.add_task_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: addSkill,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('ເພີ່ມ'),
                      ),
                    ],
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
                if (nameCtrl.text.trim().isEmpty) return;

                // Also add any unsubmitted skill text
                if (skillInputCtrl.text.trim().isNotEmpty) {
                  addSkill();
                }

                final updatedTech = technician.copyWith(
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  categoryId: selectedCategory.id,
                  categoryNameLao: selectedCategory.nameLao,
                  startingPriceKip: int.tryParse(
                          priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
                      technician.startingPriceKip,
                  experienceYears: int.tryParse(
                          expCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
                      technician.experienceYears,
                  district: selectedDistrict,
                  province: selectedProvince,
                  bioLao: bioCtrl.text.trim(),
                  skills: currentSkills.isEmpty
                      ? ['ສ້ອມແປງທົ່ວໄປ']
                      : currentSkills,
                );

                await techProvider.updateTechnicianDetails(updatedTech);
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'ບັນທຶກການແກ້ໄຂຂໍ້ມູນຊ່າງສຳເລັດແລ້ວ!',
                      ),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text('ບັນທຶກຂໍ້ມູນຊ່າງ'),
            ),
          ],
        );
      },
    ),
  );
}

/// Technician Detail Screen displaying bio, skills, stats, reviews, inline Edit buttons, and Booking CTA
class TechnicianDetailScreen extends StatelessWidget {
  final TechnicianModel technician;

  const TechnicianDetailScreen({
    super.key,
    required this.technician,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final techProvider = context.watch<TechnicianProvider>();
    final liveTechnician =
        techProvider.getTechnicianById(technician.id) ?? technician;
    final localizedName = AppStrings.personName(lang, liveTechnician.name);
    final localizedCat = AppStrings.categoryName(
      lang,
      liveTechnician.categoryId,
      liveTechnician.categoryNameLao,
    );
    final localizedLocation =
        '${AppStrings.locationName(lang, liveTechnician.district)}, ${AppStrings.locationName(lang, liveTechnician.province)} (${AppStrings.formatKm(lang, liveTechnician.distanceKm)})';

    void openAvatarPicker() {
      showAvatarPickerDialog(
        context: context,
        currentName: localizedName,
        currentAvatarUrl: liveTechnician.avatarUrl,
        onAvatarSelected: (newUrl) async {
          await techProvider.updateTechnicianAvatar(
            technicianId: liveTechnician.id,
            avatarUrl: newUrl,
          );
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ອັບເດດຮູບໂປຣໄຟລ໌ຊ່າງສຳເລັດແລ້ວ!',
                    th: 'อัปเดตรูปโปรไฟล์ช่างสำเร็จแล้ว!',
                    en: 'Technician profile photo updated!',
                  ),
                ),
                backgroundColor: AppTheme.successColor,
              ),
            );
          }
        },
      );
    }

    void openTextEditor() {
      showEditTechnicianDetailsDialog(
        context: context,
        technician: liveTechnician,
      );
    }

    final isPhone = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.tr(
            lang,
            lo: isPhone ? 'ຂໍ້ມູນຊ່າງ' : 'ຂໍ້ມູນຊ່າງສ້ອມແປງ',
            th: isPhone ? 'ข้อมูลช่าง' : 'ข้อมูลช่างซ่อมแซม',
            en: isPhone ? 'Technician' : 'Technician Profile & Details',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (!isPhone) ...[
            TextButton.icon(
              onPressed: openTextEditor,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ແກ້ໄຂຂໍ້ມູນຊ່າງ',
                  th: 'แก้ไขข้อมูลช่าง',
                  en: 'Edit Details',
                ),
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: openAvatarPicker,
              tooltip: AppStrings.tr(
                lang,
                lo: 'ປ່ຽນຮູບໂປຣໄຟລ໌ຊ່າງ',
                th: 'เปลี่ยนรูปโปรไฟล์ช่าง',
                en: 'Change Photo',
              ),
              icon: const Icon(Icons.add_a_photo_outlined),
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Center(
              child: LanguageSelectorButton(
                currentLanguage: lang,
                onLanguageChanged: (newLang) =>
                    context.read<AuthProvider>().setLanguage(newLang),
                darkBackground: true,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Top Profile Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  UserAvatar(
                    avatarUrl: liveTechnician.avatarUrl,
                    fallbackText: localizedName,
                    radius: 40,
                    onEditTap: openAvatarPicker,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: openAvatarPicker,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.camera_alt_outlined, size: 15),
                        label: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ປ່ຽນຮູບ',
                            th: 'เปลี่ยนรูป',
                            en: 'Photo',
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: openTextEditor,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          foregroundColor: AppTheme.accentColor,
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 15),
                        label: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ແກ້ໄຂຂໍ້ມູນ',
                            th: 'แก้ไขข้อมูล',
                            en: 'Edit Info',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          localizedName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (liveTechnician.isVerified) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified_rounded,
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          localizedCat,
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      Builder(
                        builder: (context) {
                          final isWorkingNow = context
                              .watch<BookingProvider>()
                              .isTechnicianWorkingNow(liveTechnician.id);
                          final bgColor = isWorkingNow
                              ? const Color(0xFFF3E8FF)
                              : liveTechnician.isAvailable
                                  ? const Color(0xFFECFDF5)
                                  : const Color(0xFFFEF2F2);
                          final borderColor = isWorkingNow
                              ? const Color(0xFFC084FC)
                              : liveTechnician.isAvailable
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFFFCA5A5);
                          final textColor = isWorkingNow
                              ? const Color(0xFF7C3AED)
                              : liveTechnician.isAvailable
                                  ? const Color(0xFF047857)
                                  : const Color(0xFFDC2626);
                          final label = isWorkingNow
                              ? AppStrings.tr(
                                  lang,
                                  lo: '🟣 ກຳລັງດຳເນີນງານ',
                                  th: '🟣 กำลังดำเนินการ',
                                  en: '🟣 In Progress',
                                )
                              : liveTechnician.isAvailable
                                  ? AppStrings.tr(
                                      lang,
                                      lo: '🟢 ພ້ອມຮັບງານ',
                                      th: '🟢 พร้อมรับงาน',
                                      en: '🟢 Available',
                                    )
                                  : AppStrings.tr(
                                      lang,
                                      lo: '🔴 ຕິດວຽກໜ້າງານ',
                                      th: '🔴 ติดงาน',
                                      en: '🔴 Busy',
                                    );
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: borderColor),
                            ),
                            child: Text(
                              label,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          );
                        },
                      ),
                      if (liveTechnician.isVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF93C5FD)),
                          ),
                          child: Text(
                            AppStrings.tr(
                              lang,
                              lo: '✓ ຢືນຢັນ KYC',
                              th: '✓ ยืนยัน KYC',
                              en: '✓ KYC Verified',
                            ),
                            style: const TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatColumn(
                        icon: Icons.star_rounded,
                        iconColor: Colors.amber,
                        value: AppStrings.formatStars(
                            lang, liveTechnician.totalStars),
                        label: AppStrings.formatReviews(
                            lang, liveTechnician.reviewCount),
                      ),
                      _StatColumn(
                        icon: Icons.task_alt_rounded,
                        iconColor: AppTheme.successColor,
                        value:
                            '${liveTechnician.completedJobs} ${AppStrings.tr(lang, lo: 'ຄັ້ງ', th: 'งาน', en: 'jobs')}',
                        label: AppStrings.tr(
                          lang,
                          lo: 'ວຽກທີ່ສຳເລັດ',
                          th: 'งานที่สำเร็จ',
                          en: 'Completed Jobs',
                        ),
                      ),
                      _StatColumn(
                        icon: Icons.workspace_premium_rounded,
                        iconColor: AppTheme.primaryLight,
                        value:
                            '${liveTechnician.experienceYears} ${AppStrings.tr(lang, lo: 'ປີ', th: 'ปี', en: 'yrs')}',
                        label: AppStrings.tr(
                          lang,
                          lo: 'ປະສົບການ',
                          th: 'ประสบการณ์',
                          en: 'Experience',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Location, Phone, Starting Price & Bio Card (with Edit button)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ຂໍ້ມູນບໍລິການ',
                          th: 'ข้อมูลบริการ',
                          en: 'Service Info',
                        ),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: openTextEditor,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.edit_note_rounded, size: 17),
                        label: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ແກ້ໄຂ',
                            th: 'แก้ไข',
                            en: 'Edit',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: AppStrings.tr(
                      lang,
                      lo: 'ພື້ນທີ່ບໍລິການ',
                      th: 'พื้นที่บริการ',
                      en: 'Service Area',
                    ),
                    value: localizedLocation,
                  ),
                  _InfoRow(
                    icon: Icons.phone_outlined,
                    label: AppStrings.tr(
                      lang,
                      lo: 'ເບີໂທຕິດຕໍ່',
                      th: 'เบอร์โทรติดต่อ',
                      en: 'Phone Number',
                    ),
                    value: liveTechnician.phone,
                  ),
                  _InfoRow(
                    icon: Icons.payments_outlined,
                    label: AppStrings.tr(
                      lang,
                      lo: 'ລາຄາເລີ່ມຕົ້ນ',
                      th: 'ราคาเริ่มต้น',
                      en: 'Starting Price',
                    ),
                    value: AppStrings.formatKip(
                        lang, liveTechnician.startingPriceKip),
                    valueColor: AppTheme.accentColor,
                  ),
                  _InfoRow(
                    icon: Icons.schedule_rounded,
                    label: AppStrings.tr(
                      lang,
                      lo: 'ເວລາໃຫ້ບໍລິການ',
                      th: 'เวลาให้บริการ',
                      en: 'Working Hours',
                    ),
                    value: AppStrings.tr(
                      lang,
                      lo: 'ທຸກມື້ 08:00 – 20:00 (ຮັບງານດ່ວນ 24 ຊມ)',
                      th: 'ทุกวัน 08:00 – 20:00 (รับงานด่วน 24 ชม.)',
                      en: 'Daily 08:00 – 20:00 (24/7 Urgent)',
                    ),
                  ),
                  _InfoRow(
                    icon: Icons.verified_user_outlined,
                    label: AppStrings.tr(
                      lang,
                      lo: 'ການຮັບປະກັນງານ',
                      th: 'การรับประกันงาน',
                      en: 'Warranty & Guarantee',
                    ),
                    value: AppStrings.tr(
                      lang,
                      lo: 'ຮັບປະກັນງານສ້ອມ 30 ວັນ • ກວດເຊັກໜ້າງານຟຣີ',
                      th: 'รับประกันงานซ่อม 30 วัน • ตรวจเช็กหน้างานฟรี',
                      en: '30-Day Repair Warranty • Free On-site Check',
                    ),
                    valueColor: AppTheme.successColor,
                  ),
                  _InfoRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: AppStrings.tr(
                      lang,
                      lo: 'ຊ່ອງທາງຮັບຊຳລະ',
                      th: 'ช่องทางชำระเงิน',
                      en: 'Payment Methods',
                    ),
                    value: AppStrings.tr(
                      lang,
                      lo: 'ເງິນສົດ • BCEL One / LAO QR • E-Wallet',
                      th: 'เงินสด • โอนธนาคาร / QR • E-Wallet',
                      en: 'Cash • Bank Transfer / LAO QR • E-Wallet',
                    ),
                  ),
                  _InfoRow(
                    icon: Icons.badge_outlined,
                    label: AppStrings.tr(
                      lang,
                      lo: 'ລະຫັດຊ່າງ & ການຢືນຢັນ',
                      th: 'รหัสช่าง & การยืนยันตัวตน',
                      en: 'Technician ID & KYC',
                    ),
                    value: AppStrings.tr(
                      lang,
                      lo: '#${liveTechnician.id.toUpperCase()} • ຢືນຢັນບັດປະຈຳຕົວແລ້ວ',
                      th: '#${liveTechnician.id.toUpperCase()} • ยืนยันตัวตนแล้ว',
                      en: '#${liveTechnician.id.toUpperCase()} • ID Verified',
                    ),
                    showDivider: false,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ກ່ຽວກັບຊ່າງ:',
                            th: 'เกี่ยวกับช่าง:',
                            en: 'About Technician:',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.technicianBio(
                              lang, liveTechnician.id, liveTechnician.bioLao),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Skills Card (with Edit Skills button)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ທັກສະຊ່າງ',
                          th: 'ทักษะช่าง',
                          en: 'Skills',
                        ),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: openTextEditor,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.add_task_rounded, size: 16),
                        label: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ເພີ່ມທັກສະ',
                            th: 'เพิ่มทักษะ',
                            en: 'Edit Skills',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: liveTechnician.skills.map((skill) {
                      return Chip(
                        avatar: const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: AppTheme.successColor,
                        ),
                        label: Text(
                          AppStrings.skillName(lang, skill),
                          style: const TextStyle(fontSize: 12.5),
                        ),
                        backgroundColor: Colors.grey.shade50,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Customer Reviews & Star Audit Section (Row List View & Dashboard View)
          CustomerReviewsSection(technician: liveTechnician),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ລາຄາເລີ່ມຕົ້ນ',
                        th: 'ราคาเริ่มต้น',
                        en: 'Starting Price',
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      AppStrings.formatKip(
                          lang, liveTechnician.startingPriceKip),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: liveTechnician.isAvailable
                    ? () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CreateBookingScreen(
                              technician: liveTechnician,
                            ),
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(
                  liveTechnician.isAvailable
                      ? AppStrings.tr(
                          lang,
                          lo: 'ຈອງຊ່າງຄົນນີ້',
                          th: 'จองช่างคนนี้',
                          en: 'Book This Technician',
                        )
                      : AppStrings.tr(
                          lang,
                          lo: 'ຊ່າງບໍ່ວ່າງຮັບງານ',
                          th: 'ช่างไม่ว่างรับงาน',
                          en: 'Technician Busy',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatColumn({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 19),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool showDivider;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: showDivider ? const Color(0xFFF1F5F9) : Colors.transparent,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: valueColor ?? AppTheme.textPrimary,
                    height: 1.35,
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
