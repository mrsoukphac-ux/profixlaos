import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';

class _CompanyGiftTier {
  final String id;
  final int requiredPoints;
  final String imageAsset;
  final String? secondaryImageAsset;
  final IconData fallbackIcon;
  final Color color;
  final Color bgColor;
  final bool isGrandPrize;
  final String badgeLo;
  final String badgeTh;
  final String badgeEn;
  final String titleLo;
  final String titleTh;
  final String titleEn;
  final String descLo;
  final String descTh;
  final String descEn;

  const _CompanyGiftTier({
    required this.id,
    required this.requiredPoints,
    required this.imageAsset,
    this.secondaryImageAsset,
    required this.fallbackIcon,
    required this.color,
    required this.bgColor,
    this.isGrandPrize = false,
    required this.badgeLo,
    required this.badgeTh,
    required this.badgeEn,
    required this.titleLo,
    required this.titleTh,
    required this.titleEn,
    required this.descLo,
    required this.descTh,
    required this.descEn,
  });
}

/// Customer Loyalty & Visual Prize Showcase Shelf Card (3 -> 10 -> 20 -> 35 -> 50 uses Grand Prize)
/// Tier 1 (3 - 20 uses): 15% Discount Coupon (3), Red Electric Pot (10), Digital Rice Cooker (20)
/// Tier 2 VIP (35 - 50 uses): Cordless Vacuum (35), Front-Load Washing Machine OR 2-Door Refrigerator (50)
class CustomerLoyaltyRewardsCard extends StatelessWidget {
  final String customerId;

  const CustomerLoyaltyRewardsCard({
    super.key,
    required this.customerId,
  });

  static const int _maxMilestone = 50;

  static const List<_CompanyGiftTier> _shelf1StandardTiers = [
    _CompanyGiftTier(
      id: 'gift_coupon_15_3',
      requiredPoints: 3,
      imageAsset: '',
      fallbackIcon: Icons.local_offer_rounded,
      color: Color(0xFF0D47A1),
      bgColor: Color(0xFFEFF6FF),
      badgeLo: '🎟️ 3 ຄັ້ງ',
      badgeTh: '🎟️ 3 ครั้ง',
      badgeEn: '🎟️ 3 Uses',
      titleLo: 'ຄູປອງສ່ວນຫຼຸດ 15%',
      titleTh: 'คูปองส่วนลด 15%',
      titleEn: '15% Off Coupon',
      descLo: 'ຫຼື ກວດເຊັກຟຣີ 1 ຄັ້ງ',
      descTh: 'หรือ ตรวจเช็กฟรี 1 ครั้ง',
      descEn: 'Or 1 free checkup',
    ),
    _CompanyGiftTier(
      id: 'gift_red_pot_10',
      requiredPoints: 10,
      imageAsset: 'assets/images/rewards/gift_red_pot.jpg',
      fallbackIcon: Icons.soup_kitchen_rounded,
      color: Color(0xFFDC2626),
      bgColor: Color(0xFFFFF1F2),
      badgeLo: '🥉 10 ຄັ້ງ',
      badgeTh: '🥉 10 ครั้ง',
      badgeEn: '🥉 10 Uses',
      titleLo: 'ໝໍ້ແດງໄຟຟ້າ',
      titleTh: 'หม้อแดงไฟฟ้า',
      titleEn: 'Electric Red Pot',
      descLo: 'ໝໍ້ແດງໄຟຟ້າຝາແກ້ວ',
      descTh: 'หม้อแดงไฟฟ้าฝาแก้ว',
      descEn: 'Electric hot pot',
    ),
    _CompanyGiftTier(
      id: 'gift_rice_cooker_20',
      requiredPoints: 20,
      imageAsset: 'assets/images/rewards/gift_rice_cooker.jpg',
      fallbackIcon: Icons.rice_bowl_rounded,
      color: Color(0xFF0284C7),
      bgColor: Color(0xFFF0F9FF),
      badgeLo: '🥈 20 ຄັ້ງ',
      badgeTh: '🥈 20 ครั้ง',
      badgeEn: '🥈 20 Uses',
      titleLo: 'ໝໍ້ຫຸງເຂົ້າດິຈິຕອນ',
      titleTh: 'หม้อหุงข้าวดิจิทัล',
      titleEn: 'Digital Rice Cooker',
      descLo: 'ລະບົບດິຈິຕອນ ຄຸນນະພາບແທ້',
      descTh: 'ระบบดิจิทัล คุณภาพแท้',
      descEn: 'Digital LED rice cooker',
    ),
  ];

  static const List<_CompanyGiftTier> _shelf2VipTiers = [
    _CompanyGiftTier(
      id: 'gift_vacuum_35',
      requiredPoints: 35,
      imageAsset: 'assets/images/rewards/gift_vacuum.jpg',
      fallbackIcon: Icons.cleaning_services_rounded,
      color: Color(0xFF7C3AED),
      bgColor: Color(0xFFF5F3FF),
      badgeLo: '💎 35 ຄັ້ງ VIP',
      badgeTh: '💎 35 ครั้ง VIP',
      badgeEn: '💎 35 Uses VIP',
      titleLo: 'ເຄື່ອງດູດຝຸ່ນໄຮ້ສາຍ',
      titleTh: 'เครื่องดูดฝุ่นไร้สาย',
      titleEn: 'Cordless Vacuum',
      descLo: 'ພະລັງດູດແຮງ ນ້ຳໜັກເບົາ',
      descTh: 'พลังดูดแรง น้ำหนักเบา',
      descEn: 'High-suction cordless',
    ),
    _CompanyGiftTier(
      id: 'gift_grand_50',
      requiredPoints: 50,
      imageAsset: 'assets/images/rewards/gift_washing_machine.jpg',
      secondaryImageAsset: 'assets/images/rewards/gift_refrigerator.jpg',
      fallbackIcon: Icons.local_laundry_service_rounded,
      color: Color(0xFFD97706),
      bgColor: Color(0xFFFFFBEB),
      badgeLo: '👑 50 ຄັ້ງ 🏆',
      badgeTh: '👑 50 ครั้ง 🏆',
      badgeEn: '👑 50 Uses 🏆',
      isGrandPrize: true,
      titleLo: 'ເຄື່ອງຊັກຜ້າ / ຕູ້ເຢັນ',
      titleTh: 'เครื่องซักผ้า / ตู้เย็น',
      titleEn: 'Washer / Fridge',
      descLo: 'ຝາໜ້າ ຫຼື ຕູ້ເຢັນ 2 ປະຕູ',
      descTh: 'ฝาหน้า หรือ ตู้เย็น 2 ประตู',
      descEn: 'Choose 1 Grand Prize',
    ),
  ];

  static List<_CompanyGiftTier> get _allTiers => [
        ..._shelf1StandardTiers,
        ..._shelf2VipTiers,
      ];

  String _membershipTierLabel(AppLanguage lang, int totalUses) {
    if (totalUses >= 50) {
      return AppStrings.tr(lang,
          lo: '👑 ສະມາຊິກ VIP Diamond',
          th: '👑 สมาชิก VIP Diamond',
          en: '👑 VIP Diamond');
    } else if (totalUses >= 35) {
      return AppStrings.tr(lang,
          lo: '💎 ສະມາຊິກ VIP Platinum',
          th: '💎 สมาชิก VIP Platinum',
          en: '💎 VIP Platinum');
    } else if (totalUses >= 20) {
      return AppStrings.tr(lang,
          lo: '🥇 ສະມາຊິກ Gold', th: '🥇 สมาชิก Gold', en: '🥇 Gold');
    } else if (totalUses >= 10) {
      return AppStrings.tr(lang,
          lo: '🥈 ສະມາຊິກ Silver', th: '🥈 สมาชิก Silver', en: '🥈 Silver');
    } else if (totalUses >= 3) {
      return AppStrings.tr(lang,
          lo: '🥉 ສະມາຊິກ Bronze', th: '🥉 สมาชิก Bronze', en: '🥉 Bronze');
    }
    return AppStrings.tr(lang,
        lo: '🌱 ສະມາຊິກສະສົມຄະແນນ',
        th: '🌱 สมาชิกสะสมคะแนน',
        en: '🌱 Loyalty Starter');
  }

  int _nextMilestone(int availablePoints) {
    for (final tier in _allTiers) {
      if (availablePoints < tier.requiredPoints) {
        return tier.requiredPoints;
      }
    }
    return _maxMilestone;
  }

  Widget _buildTierVisual(
    _CompanyGiftTier tier,
    AppLanguage lang, {
    required bool large,
  }) {
    // Custom crisp 15% Discount Coupon Visual for the 3-use Starter Reward
    if (tier.imageAsset.isEmpty) {
      return Container(
        width: large ? 280 : double.infinity,
        height: large ? 170 : double.infinity,
        padding: EdgeInsets.all(large ? 16 : 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1E40AF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(large ? 16 : 8),
          border: Border.all(
            color: const Color(0xFFFFB800),
            width: large ? 2 : 1.3,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: large ? 12 : 6,
                vertical: large ? 4 : 1.5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB800),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'PROFIX VIP COUPON',
                style: TextStyle(
                  fontSize: large ? 11 : 7.5,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF06385B),
                ),
              ),
            ),
            SizedBox(height: large ? 10 : 3),
            Text(
              '15% OFF',
              style: TextStyle(
                fontSize: large ? 36 : 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.05,
              ),
            ),
            SizedBox(height: large ? 6 : 2),
            Text(
              AppStrings.tr(
                lang,
                lo: 'ສ່ວນຫຼຸດ 15% ຫຼື ກວດເຊັກຟຣີ',
                th: 'ส่วนลด 15% หรือ ตรวจเช็กฟรี',
                en: '15% Off or Free Checkup',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: large ? 13 : 8.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFEF3C7),
              ),
            ),
          ],
        ),
      );
    }

    // Dual appliance visual for 50-use Grand Prize (Washing Machine OR 2-Door Refrigerator)
    if (tier.secondaryImageAsset != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Image.asset(
              tier.imageAsset,
              height: large ? 210 : null,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                tier.fallbackIcon,
                size: large ? 64 : 34,
                color: tier.color,
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: large ? 8 : 3),
            padding: EdgeInsets.symmetric(
              horizontal: large ? 8 : 4,
              vertical: large ? 4 : 2,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Text(
              AppStrings.tr(lang, lo: 'ຫຼື', th: 'หรือ', en: 'OR'),
              style: TextStyle(
                fontSize: large ? 12 : 8.5,
                fontWeight: FontWeight.w900,
                color: const Color(0xFFB45309),
              ),
            ),
          ),
          Expanded(
            child: Image.asset(
              tier.secondaryImageAsset!,
              height: large ? 210 : null,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                Icons.kitchen_rounded,
                size: large ? 64 : 34,
                color: tier.color,
              ),
            ),
          ),
        ],
      );
    }

    return Image.asset(
      tier.imageAsset,
      height: large ? 240 : null,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(
        tier.fallbackIcon,
        size: large ? 88 : 40,
        color: tier.color,
      ),
    );
  }

  void _showZoomedPrizeImage(
    BuildContext context,
    _CompanyGiftTier tier,
    AppLanguage lang,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                backgroundColor: tier.color,
                foregroundColor: Colors.white,
                automaticallyImplyLeading: false,
                title: Text(
                  AppStrings.tr(
                    lang,
                    lo: tier.titleLo,
                    th: tier.titleTh,
                    en: tier.titleEn,
                  ),
                  style: const TextStyle(fontSize: 15),
                ),
                actions: [
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _buildTierVisual(tier, lang, large: true),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: tier.bgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: tier.color.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        AppStrings.tr(
                          lang,
                          lo: '${tier.badgeLo} • ໃຊ້ ${tier.requiredPoints} ຄະແນນແລກທີ່ບໍລິສັດ',
                          th: '${tier.badgeTh} • ใช้ ${tier.requiredPoints} คะแนนแลกที่บริษัท',
                          en: '${tier.badgeEn} • Redeem with ${tier.requiredPoints} pts at HQ',
                        ),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: tier.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: tier.descLo,
                        th: tier.descTh,
                        en: tier.descEn,
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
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

  Future<void> _confirmRedeemGift(
    BuildContext context,
    _CompanyGiftTier tier,
    AppLanguage lang,
  ) async {
    final giftTitle = AppStrings.tr(
      lang,
      lo: tier.titleLo,
      th: tier.titleTh,
      en: tier.titleEn,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                tier.imageAsset,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    Icon(tier.fallbackIcon, color: tier.color, size: 30),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ຢືນຢັນການແລກຂອງລາງວັນ',
                  th: 'ยืนยันการแลกของรางวัล',
                  en: 'Confirm Prize Redemption',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              giftTitle,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Text(
                AppStrings.tr(
                  lang,
                  lo: '• ໃຊ້ຄະແນນສະສົມ: ${tier.requiredPoints} ຄັ້ງ (ຄະແນນ)\n'
                      '• ສະຖານທີ່ຮັບຂອງລາງວັນ: ບໍລິສັດ ProfixLaos (ບ້ານໂພນສະອາດ, ເມືອງໄຊເສດຖາ, ນະຄອນຫຼວງວຽງຈັນ)\n'
                      '• ໂທ/WhatsApp: 020 5843 1562',
                  th: '• ใช้คะแนนสะสม: ${tier.requiredPoints} ครั้ง (คะแนน)\n'
                      '• สถานที่รับของรางวัล: บริษัท ProfixLaos (บ้านโพนสะอาด, เมืองไซเสดถา, นครหลวงเวียงจันทน์)\n'
                      '• โทร/WhatsApp: 020 5843 1562',
                  en: '• Points Required: ${tier.requiredPoints} uses (points)\n'
                      '• Pickup Location: ProfixLaos HQ (Phonesa-at, Xaysetha, Vientiane Capital)\n'
                      '• Phone/WhatsApp: 020 5843 1562',
                ),
                style: const TextStyle(fontSize: 12.5, height: 1.5),
              ),
            ),
          ],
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
              backgroundColor: tier.color,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.card_giftcard_rounded, size: 18),
            label: Text(
              AppStrings.tr(
                lang,
                lo: 'ຢືນຢັນແລກ (${tier.requiredPoints} ຄະແນນ)',
                th: 'ยืนยันแลก (${tier.requiredPoints} คะแนน)',
                en: 'Redeem (${tier.requiredPoints} pts)',
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final voucher = await context.read<BookingProvider>().redeemCompanyGift(
            customerId: customerId,
            giftId: tier.id,
            giftTitleLo: tier.titleLo,
            giftTitleTh: tier.titleTh,
            giftTitleEn: tier.titleEn,
            requiredPoints: tier.requiredPoints,
          );
      if (voucher != null && context.mounted) {
        _showVoucherTicketDialog(context, voucher, lang);
      }
    }
  }

  void _showVoucherTicketDialog(
    BuildContext context,
    RedeemedGiftVoucher voucher,
    AppLanguage lang,
  ) {
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(voucher.redeemedAt);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: Color(0xFFD1FAE5),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  color: AppTheme.successColor,
                  size: 36,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.tr(
                  lang,
                  lo: '🎉 ແລກຂອງລາງວັນສຳເລັດແລ້ວ!',
                  th: '🎉 แลกของรางวัลสำเร็จแล้ว!',
                  en: '🎉 Prize Redeemed Successfully!',
                ),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.successColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.tr(
                  lang,
                  lo: voucher.giftTitleLo,
                  th: voucher.giftTitleTh,
                  en: voucher.giftTitleEn,
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFF59E0B),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ລະຫັດຮັບຂອງລາງວັນທີ່ບໍລິສັດ ProfixLaos',
                        th: 'รหัสรับของรางวัลที่บริษัท ProfixLaos',
                        en: 'ProfixLaos Company Pickup Code',
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      voucher.voucherCode,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryColor,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppStrings.tr(lang, lo: 'ວັນທີແລກ', th: 'วันที่แลก', en: 'Redeemed')}: $dateStr',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.tr(
                  lang,
                  lo: 'ກະລຸນານຳລະຫັດນີ້ມາສະແດງທີ່ສຳນັກງານບໍລິສັດ ProfixLaos ເພື່ອຮັບຂອງລາງວັນ (ໂທ: 020 5843 1562)',
                  th: 'กรุณานำรหัสนี้มาแสดงที่สำนักงานบริษัท ProfixLaos เพื่อรับของรางวัล (โทร: 020 5843 1562)',
                  en: 'Please show this code at the ProfixLaos Office to collect your prize (Tel: 020 5843 1562)',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text(
                AppStrings.tr(lang, lo: 'ຕົກລົງ', th: 'ตกลง', en: 'OK'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Renders a compact, realistic styled Prize Display Shelf with product photo cards sitting on a shelf ledge
  Widget _buildShowcaseShelf({
    required BuildContext context,
    required AppLanguage lang,
    required String shelfTitle,
    required Color shelfAccent,
    required List<_CompanyGiftTier> tiers,
    required int availablePts,
    required Set<String> redeemedGiftIds,
    required bool isVipShelf,
    EdgeInsetsGeometry margin = const EdgeInsets.only(bottom: 12),
  }) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isVipShelf ? const Color(0xFFFFFDF5) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isVipShelf
              ? const Color(0xFFFCD34D)
              : const Color(0xFFDBEAFE),
          width: isVipShelf ? 1.4 : 1.1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Compact Shelf Header Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: shelfAccent.withValues(alpha: 0.1),
              border: Border(
                bottom: BorderSide(
                  color: shelfAccent.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isVipShelf
                      ? Icons.emoji_events_rounded
                      : Icons.storefront_rounded,
                  size: 15,
                  color: shelfAccent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    shelfTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: shelfAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Compact Products Standing on the Shelf
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final isHorizontalThreeShelf =
                    tiers.length == 3 && constraints.maxWidth < 430;
                final cols = constraints.maxWidth >= (tiers.length * 145)
                    ? tiers.length
                    : (constraints.maxWidth >= 280 ? 2 : 1);
                final rawW = isHorizontalThreeShelf
                    ? 152.0
                    : (constraints.maxWidth - (gap * (cols - 1))) / cols;
                final itemW = rawW.clamp(128.0, 225.0);

                final cards = tiers.map((tier) {
                    final alreadyRedeemed = redeemedGiftIds.contains(tier.id);
                    final canRedeem =
                        !alreadyRedeemed && availablePts >= tier.requiredPoints;
                    final progress =
                        (availablePts / tier.requiredPoints).clamp(0.0, 1.0);
                    final missing = (tier.requiredPoints - availablePts)
                        .clamp(0, tier.requiredPoints);

                    return SizedBox(
                      width: itemW,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: canRedeem
                                ? AppTheme.successColor
                                : tier.isGrandPrize
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFFE2E8F0),
                            width: (canRedeem || tier.isGrandPrize) ? 1.5 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Tier Pill + Points Counter
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tier.color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      AppStrings.tr(
                                        lang,
                                        lo: tier.badgeLo,
                                        th: tier.badgeTh,
                                        en: tier.badgeEn,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: tier.color,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$availablePts/${tier.requiredPoints}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: canRedeem
                                        ? AppTheme.successColor
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            // Compact Real Product Image Showcase (Tap to zoom!)
                            GestureDetector(
                              onTap: () =>
                                  _showZoomedPrizeImage(context, tier, lang),
                              child: Container(
                                height: 82,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFF1F5F9),
                                  ),
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    _buildTierVisual(tier, lang, large: false),
                                    if (tier.imageAsset.isNotEmpty)
                                      Positioned(
                                        right: 2,
                                        bottom: 2,
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withValues(alpha: 0.06),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.zoom_in_rounded,
                                            size: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Compact Prize Name
                            Text(
                              AppStrings.tr(
                                lang,
                                lo: tier.titleLo,
                                th: tier.titleTh,
                                en: tier.titleEn,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppStrings.tr(
                                lang,
                                lo: tier.descLo,
                                th: tier.descTh,
                                en: tier.descEn,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: AppTheme.textSecondary,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Compact Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 4.5,
                                backgroundColor: const Color(0xFFE2E8F0),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  canRedeem
                                      ? AppTheme.successColor
                                      : tier.color,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Compact Redeem / Locked Action Button
                            ElevatedButton.icon(
                              onPressed: canRedeem
                                  ? () =>
                                      _confirmRedeemGift(context, tier, lang)
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.successColor,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    const Color(0xFFF1F5F9),
                                disabledForegroundColor:
                                    AppTheme.textSecondary,
                                visualDensity: VisualDensity.compact,
                                minimumSize: const Size(0, 30),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: Icon(
                                alreadyRedeemed
                                    ? Icons.check_circle_rounded
                                    : canRedeem
                                        ? Icons.redeem_rounded
                                        : Icons.lock_outline_rounded,
                                size: 13,
                              ),
                              label: Text(
                                alreadyRedeemed
                                    ? AppStrings.tr(
                                        lang,
                                        lo: 'ແລກສິດແລ້ວ (1/1)',
                                        th: 'แลกสิทธิ์แล้ว (1/1)',
                                        en: 'Claimed (1/1)',
                                      )
                                    : canRedeem
                                        ? AppStrings.tr(
                                            lang,
                                            lo: 'ແລກຂອງລາງວັນ',
                                            th: 'แลกของรางวัล',
                                            en: 'Redeem',
                                          )
                                        : AppStrings.tr(
                                            lang,
                                            lo: 'ຂາດອີກ $missing ຄັ້ງ',
                                            th: 'ขาดอีก $missing ครั้ง',
                                            en: '$missing more',
                                          ),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList();

                if (isHorizontalThreeShelf) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < cards.length; i++) ...[
                          if (i > 0) const SizedBox(width: gap),
                          cards[i],
                        ],
                      ],
                    ),
                  );
                }

                return Wrap(
                  alignment: WrapAlignment.center,
                  spacing: gap,
                  runSpacing: 8,
                  children: cards,
                );
              },
            ),
          ),

          // Compact 3D Visual Shelf Plank Ledge underneath the prizes
          Container(
            height: 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isVipShelf
                    ? const [Color(0xFFF59E0B), Color(0xFFD97706)]
                    : const [Color(0xFF93C5FD), Color(0xFF3B82F6)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bookingProvider = context.watch<BookingProvider>();
    final lang = auth.language;

    final totalUses = bookingProvider.totalCompletedUsesForCustomer(customerId);
    final availablePts =
        bookingProvider.availableLoyaltyPointsForCustomer(customerId);
    final vouchers = bookingProvider.vouchersForCustomer(customerId);
    final redeemedGiftIds = vouchers.map((v) => v.giftId).toSet();
    final nextGoal = _nextMilestone(availablePts);
    final remainingToNext = (nextGoal - availablePts).clamp(0, _maxMilestone);
    final overallProgress = (availablePts / _maxMilestone).clamp(0.0, 1.0);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Royal-Blue & Gold VIP Loyalty Counter Banner
          Container(
            padding: const EdgeInsets.all(16),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB800),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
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
                              lo: 'ຊັ້ນວາງຂອງລາງວັນ & ສະສົມຄະແນນ ProfixLaos',
                              th: 'ชั้นวางของรางวัล & สะสมคะแนน ProfixLaos',
                              en: 'ProfixLaos Prize Showcase Shelf & Loyalty Points',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ຊ່າງປິດງານສຳເລັດ 1 ຄັ້ງ = +1 ຄະແນນທັນທີ (ສະສົມ 3–50 ຄັ້ງ ແລກຂອງລາງວັນທີ່ບໍລິສັດ)',
                              th: 'ช่างปิดงานสำเร็จ 1 ครั้ง = +1 คะแนนทันที (สะสม 3–50 ครั้ง แลกของรางวัลที่บริษัท)',
                              en: '1 Completed Job = +1 Point instantly (Redeem at 3–50 pts at ProfixLaos HQ)',
                            ),
                            style: const TextStyle(
                              color: Color(0xFFDBEAFE),
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Live Usage & Available Points Boxes
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.tr(
                                lang,
                                lo: 'ໃຊ້ບໍລິການສຳເລັດສະສົມ',
                                th: 'ใช้บริการสำเร็จสะสม',
                                en: 'Completed Uses',
                              ),
                              style: const TextStyle(
                                color: Color(0xFFDBEAFE),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$totalUses ${AppStrings.tr(lang, lo: 'ຄັ້ງ', th: 'ครั้ง', en: 'times')}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB800).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFFD54F),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.tr(
                                lang,
                                lo: 'ຄະແນນພ້ອມແລກຂອງລາງວັນ',
                                th: 'คะแนนพร้อมแลกของรางวัล',
                                en: 'Available Points',
                              ),
                              style: const TextStyle(
                                color: Color(0xFFFEF3C7),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$availablePts / $_maxMilestone ${AppStrings.tr(lang, lo: 'ຄະແນນ', th: 'คะแนน', en: 'pts')}',
                              style: const TextStyle(
                                color: Color(0xFFFFE082),
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Milestone Progress Bar (0 -> 10 -> 25 -> 50 -> 75 -> 100 Grand Prize)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _membershipTierLabel(lang, totalUses),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        availablePts >= _maxMilestone
                            ? AppStrings.tr(
                                lang,
                                lo: '🏆 ຄົບ 50 ຄັ້ງແລ້ວ! ພ້ອມແລກລາງວັນໃຫຍ່ສຸດ!',
                                th: '🏆 ครบ 50 ครั้งแล้ว! พร้อมแลกรางวัลใหญ่สุด!',
                                en: '🏆 50 pts! Grand Prize unlocked!',
                              )
                            : AppStrings.tr(
                                lang,
                                lo: 'ອີກ $remainingToNext ຄັ້ງ ➔ ລະດັບ $nextGoal ຄັ້ງ',
                                th: 'อีก $remainingToNext ครั้ง ➔ ระดับ $nextGoal ครั้ง',
                                en: '$remainingToNext more ➔ $nextGoal-pt tier',
                              ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFEF3C7),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: overallProgress,
                    minHeight: 9,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFFFB800),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0',
                        style: TextStyle(color: Colors.white70, fontSize: 10)),
                    Text('3 ຄູປອງ',
                        style: TextStyle(color: Colors.white70, fontSize: 9.5)),
                    Text('10 ໝໍ້ແດງ',
                        style: TextStyle(color: Colors.white70, fontSize: 9.5)),
                    Text('20 ໝໍ້ຫຸງເຂົ້າ',
                        style: TextStyle(color: Colors.white70, fontSize: 9.5)),
                    Text('35 ດູດຝຸ່ນ',
                        style: TextStyle(color: Colors.white70, fontSize: 9.5)),
                    Text('50 ໃຫຍ່ສຸດ 🏆',
                        style: TextStyle(
                            color: Color(0xFFFFE082),
                            fontSize: 10,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ],
            ),
          ),

          // 2. Compact Responsive Visual Showcase Shelves of Real Appliance Prizes
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, shelfConstraints) {
                    final shelf1 = _buildShowcaseShelf(
                      context: context,
                      lang: lang,
                      shelfTitle: AppStrings.tr(
                        lang,
                        lo: 'ຂັ້ນທີ 1 • 3 – 20 ຄັ້ງ (ຂອງໃຊ້ຄົວເຮືອນ)',
                        th: 'ขั้นที่ 1 • 3 – 20 ครั้ง (ของใช้ครัวเรือน)',
                        en: 'Tier 1 • 3 – 20 Uses (Home Rewards)',
                      ),
                      shelfAccent: AppTheme.primaryColor,
                      tiers: _shelf1StandardTiers,
                      availablePts: availablePts,
                      redeemedGiftIds: redeemedGiftIds,
                      isVipShelf: false,
                      margin: shelfConstraints.maxWidth >= 860
                          ? EdgeInsets.zero
                          : const EdgeInsets.only(bottom: 10),
                    );

                    final shelf2 = _buildShowcaseShelf(
                      context: context,
                      lang: lang,
                      shelfTitle: AppStrings.tr(
                        lang,
                        lo: 'ຂັ້ນທີ 2 • VIP 35 – 50 ຄັ້ງ 🏆',
                        th: 'ขั้นที่ 2 • VIP 35 – 50 ครั้ง 🏆',
                        en: 'Tier 2 • VIP 35 – 50 Uses 🏆',
                      ),
                      shelfAccent: const Color(0xFFD97706),
                      tiers: _shelf2VipTiers,
                      availablePts: availablePts,
                      redeemedGiftIds: redeemedGiftIds,
                      isVipShelf: true,
                      margin: EdgeInsets.zero,
                    );

                    if (shelfConstraints.maxWidth >= 860) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: shelf1),
                          const SizedBox(width: 10),
                          Expanded(flex: 2, child: shelf2),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        shelf1,
                        shelf2,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 10),

                // Compact Terms & Conditions Box (ເງື່ອນໄຂການສະສົມຄະແນນ)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ໝາຍເຫດ: ນັບສະເພາະການຈ້າງຊ່າງທີ່ສຳເລັດງານ ແລະ ຊຳລະຜ່ານລະບົບ ProfixLaos ທີ່ມີມູນຄ່າ 100,000 ກີບຂຶ້ນໄປຕໍ່ຄັ້ງ (ແລກໄດ້ 1 ສິດຕໍ່ 1 ລະດັບ).',
                            th: 'หมายเหตุ: นับเฉพาะการจ้างช่างที่เสร็จงานและชำระผ่านระบบ ProfixLaos มูลค่า 100,000 กีบขึ้นไปต่อครั้ง (แลกได้ 1 สิทธิ์ต่อ 1 ระดับ)',
                            en: 'Note: Counts completed & paid ProfixLaos bookings of 100,000 LAK or more per job (limit 1 redemption per reward tier).',
                          ),
                          style: const TextStyle(
                            fontFamily: AppTheme.primaryFontFamily,
                            fontFamilyFallback: AppTheme.fontFallback,
                            fontSize: 11.5,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // 3. Redeemed Company Gift Vouchers History
                if (vouchers.isNotEmpty) ...[
                  const Divider(height: 18),
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: '🎟️ ບັດແລກຂອງລາງວັນທີ່ບໍລິສັດຂອງຂ້ອຍ (${vouchers.length}):',
                      th: '🎟️ บัตรแลกของรางวัลที่บริษัทของฉัน (${vouchers.length}):',
                      en: '🎟️ My Redeemed Company Prize Vouchers (${vouchers.length}):',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...vouchers.map((v) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () =>
                              _showVoucherTicketDialog(context, v, lang),
                          tileColor: const Color(0xFFF0FDF4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Color(0xFF86EFAC)),
                          ),
                          leading: const Icon(
                            Icons.confirmation_number_rounded,
                            color: AppTheme.successColor,
                          ),
                          title: Text(
                            AppStrings.tr(
                              lang,
                              lo: v.giftTitleLo,
                              th: v.giftTitleTh,
                              en: v.giftTitleEn,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                          subtitle: Text(
                            '${v.voucherCode} • -${v.pointsUsed} ${AppStrings.tr(lang, lo: 'ຄະແນນ', th: 'คะแนน', en: 'pts')}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.qr_code_rounded,
                            color: AppTheme.successColor,
                          ),
                        ),
                      )),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
