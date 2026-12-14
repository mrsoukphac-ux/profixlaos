import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/technician_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import 'user_avatar.dart';

/// Reusable Card displaying Technician summary on Customer Home & Search
/// Fully localized in Lao (Lao), Thai (Thai), and English (Eng).
class TechnicianCard extends StatelessWidget {
  final TechnicianModel technician;
  final VoidCallback onTap;

  const TechnicianCard({
    super.key,
    required this.technician,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final bookingProvider = context.watch<BookingProvider>();
    final isWorkingNow = bookingProvider.isTechnicianWorkingNow(technician.id);
    final activeJobsCount =
        bookingProvider.activeJobsCountForTechnician(technician.id);
    final localizedName = AppStrings.personName(lang, technician.name);
    final localizedCategory = AppStrings.categoryName(
      lang,
      technician.categoryId,
      technician.categoryNameLao,
    );
    final localizedDistrict =
        AppStrings.locationName(lang, technician.district);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar with availability dot
                  Stack(
                    children: [
                      UserAvatar(
                        avatarUrl: technician.avatarUrl,
                        fallbackText: localizedName,
                        radius: 28,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: isWorkingNow
                                ? const Color(0xFF7C3AED)
                                : technician.isAvailable
                                    ? AppTheme.successColor
                                    : Colors.grey,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Name, Category, Rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                localizedName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            if (technician.isVerified)
                              Tooltip(
                                message: AppStrings.tr(
                                  lang,
                                  lo: 'ຊ່າງຜ່ານການຢືນຢັນຕົວຕົນແລ້ວ',
                                  th: 'ช่างผ่านการยืนยันตัวตนแล้ว',
                                  en: 'Verified Technician (KYC)',
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  color: AppTheme.primaryLight,
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                localizedCategory,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isWorkingNow
                                    ? const Color(0xFFF3E8FF)
                                    : technician.isAvailable
                                        ? AppTheme.successColor
                                            .withValues(alpha: 0.12)
                                        : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(6),
                                border: isWorkingNow
                                    ? Border.all(
                                        color: const Color(0xFFC084FC),
                                        width: 0.8,
                                      )
                                    : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isWorkingNow) ...[
                                    const Icon(
                                      Icons.engineering_rounded,
                                      size: 12,
                                      color: Color(0xFF7C3AED),
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    isWorkingNow
                                        ? (activeJobsCount > 1
                                            ? AppStrings.tr(
                                                lang,
                                                lo: 'ກຳລັງດຳເນີນງານ ($activeJobsCount)',
                                                th: 'กำลังดำเนินการ ($activeJobsCount)',
                                                en: 'In Progress ($activeJobsCount)',
                                              )
                                            : AppStrings.tr(
                                                lang,
                                                lo: 'ກຳລັງດຳເນີນງານ',
                                                th: 'กำลังดำเนินการ',
                                                en: 'In Progress',
                                              ))
                                        : technician.isAvailable
                                            ? AppStrings.tr(
                                                lang,
                                                lo: 'ພ້ອມຮັບງານ',
                                                th: 'พร้อมรับงาน',
                                                en: 'Available',
                                              )
                                            : AppStrings.tr(
                                                lang,
                                                lo: 'ບໍ່ວ່າງ',
                                                th: 'ไม่ว่าง',
                                                en: 'Busy',
                                              ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isWorkingNow
                                          ? const Color(0xFF7C3AED)
                                          : technician.isAvailable
                                              ? AppTheme.successColor
                                              : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                              size: 18,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${AppStrings.formatStars(lang, technician.totalStars)} (${AppStrings.formatReviews(lang, technician.reviewCount)})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                '$localizedDistrict (${AppStrings.formatKm(lang, technician.distanceKm)})',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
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
              const SizedBox(height: 10),
              // Translated Skills tags
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: technician.skills.take(3).map((skill) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      AppStrings.skillName(lang, skill),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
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
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        AppStrings.formatKip(lang, technician.startingPriceKip),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accentColor,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                    ),
                    icon: const Icon(Icons.calendar_month_rounded, size: 17),
                    label: Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ເບິ່ງຂໍ້ມູນ / ຈອງຊ່າງ',
                        th: 'ดูข้อมูล / จองช่าง',
                        en: 'View / Book Now',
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
}
