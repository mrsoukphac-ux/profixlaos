import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';

class _AdminGiftCatalogItem {
  final String id;
  final int points;
  final String imageAsset;
  final String titleLo;
  final String titleTh;
  final String titleEn;
  final Color color;

  const _AdminGiftCatalogItem({
    required this.id,
    required this.points,
    required this.imageAsset,
    required this.titleLo,
    required this.titleTh,
    required this.titleEn,
    required this.color,
  });
}

/// Admin Tab: Customer Loyalty Accumulation (10 -> 100 uses) & Company Gift Voucher Pickup Verification
class AdminLoyaltyRewardsTab extends StatefulWidget {
  const AdminLoyaltyRewardsTab({super.key});

  @override
  State<AdminLoyaltyRewardsTab> createState() => _AdminLoyaltyRewardsTabState();
}

class _AdminLoyaltyRewardsTabState extends State<AdminLoyaltyRewardsTab> {
  String _voucherFilter = 'all'; // all | pending | handed_over

  static const List<_AdminGiftCatalogItem> _giftCatalog = [
    _AdminGiftCatalogItem(
      id: 'gift_coupon_15_3',
      points: 3,
      imageAsset: '',
      titleLo: 'ຄູປອງສ່ວນຫຼຸດ 15%',
      titleTh: 'คูปองส่วนลด 15%',
      titleEn: '15% Off Coupon',
      color: Color(0xFF0D47A1),
    ),
    _AdminGiftCatalogItem(
      id: 'gift_red_pot_10',
      points: 10,
      imageAsset: 'assets/images/rewards/gift_red_pot.jpg',
      titleLo: 'ໝໍ້ແດງໄຟຟ້າ',
      titleTh: 'หม้อแดงไฟฟ้า',
      titleEn: 'Electric Red Pot',
      color: Color(0xFFDC2626),
    ),
    _AdminGiftCatalogItem(
      id: 'gift_rice_cooker_20',
      points: 20,
      imageAsset: 'assets/images/rewards/gift_rice_cooker.jpg',
      titleLo: 'ໝໍ້ຫຸງເຂົ້າດິຈິຕອນ',
      titleTh: 'หม้อหุงข้าวดิจิทัล',
      titleEn: 'Digital Rice Cooker',
      color: Color(0xFF0284C7),
    ),
    _AdminGiftCatalogItem(
      id: 'gift_vacuum_35',
      points: 35,
      imageAsset: 'assets/images/rewards/gift_vacuum.jpg',
      titleLo: 'ເຄື່ອງດູດຝຸ່ນໄຮ້ສາຍ (VIP)',
      titleTh: 'เครื่องดูดฝุ่นไร้สาย (VIP)',
      titleEn: 'Cordless Vacuum (VIP)',
      color: Color(0xFF7C3AED),
    ),
    _AdminGiftCatalogItem(
      id: 'gift_grand_50',
      points: 50,
      imageAsset: 'assets/images/rewards/gift_washing_machine.jpg',
      titleLo: 'ເຄື່ອງຊັກຜ້າ / ຕູ້ເຢັນ 🏆',
      titleTh: 'เครื่องซักผ้า / ตู้เย็น 🏆',
      titleEn: 'Washer / Refrigerator 🏆',
      color: Color(0xFFD97706),
    ),
  ];

  String _assetForGift(String giftId, int pointsUsed) {
    for (final g in _giftCatalog) {
      if (g.id == giftId) return g.imageAsset;
    }
    if (pointsUsed >= 50) return 'assets/images/rewards/gift_washing_machine.jpg';
    if (pointsUsed >= 35) return 'assets/images/rewards/gift_vacuum.jpg';
    if (pointsUsed >= 20) return 'assets/images/rewards/gift_rice_cooker.jpg';
    if (pointsUsed >= 10) return 'assets/images/rewards/gift_red_pot.jpg';
    return '';
  }

  String _nextPrizeLabel(int availablePts, AppLanguage lang) {
    for (final g in _giftCatalog) {
      if (availablePts < g.points) {
        final need = g.points - availablePts;
        final name = AppStrings.tr(
          lang,
          lo: g.titleLo,
          th: g.titleTh,
          en: g.titleEn,
        );
        return AppStrings.tr(
          lang,
          lo: 'ຂາດອີກ $need ຄັ້ງ ➔ $name',
          th: 'ขาดอีก $need ครั้ง ➔ $name',
          en: '$need more ➔ $name',
        );
      }
    }
    return AppStrings.tr(
      lang,
      lo: '🏆 ພ້ອມແລກລາງວັນໃຫຍ່ສຸດ (50 ຄັ້ງ)!',
      th: '🏆 พร้อมแลกรางวัลใหญ่สุด (50 ครั้ง)!',
      en: '🏆 Eligible for Grand Prize (50 Uses)!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = auth.language;
    final bookingProvider = context.watch<BookingProvider>();

    final allVouchers = bookingProvider.allRedeemedVouchers;
    final pendingVouchers =
        allVouchers.where((v) => !v.isHandedOver).toList();
    final handedOverVouchers =
        allVouchers.where((v) => v.isHandedOver).toList();

    final visibleVouchers = _voucherFilter == 'pending'
        ? pendingVouchers
        : _voucherFilter == 'handed_over'
            ? handedOverVouchers
            : allVouchers;

    // Build customer list combining registered customer accounts + any customerIds seen in bookings
    final Map<String, UserModel> customerMap = {};
    for (final u in auth.allUsers) {
      if (u.role == UserRole.customer) {
        customerMap[u.id] = u;
      }
    }
    for (final b in bookingProvider.bookings) {
      customerMap.putIfAbsent(
        b.customerId,
        () => UserModel(
          id: b.customerId,
          name: b.customerName,
          email: '',
          phone: b.customerPhone,
          role: UserRole.customer,
          address: b.serviceAddress,
        ),
      );
    }

    final customers = customerMap.values.toList()
      ..sort((a, b) {
        final usesB = bookingProvider.totalCompletedUsesForCustomer(b.id);
        final usesA = bookingProvider.totalCompletedUsesForCustomer(a.id);
        return usesB.compareTo(usesA);
      });

    final totalCompletedUses = customers.fold<int>(
      0,
      (sum, c) => sum + bookingProvider.totalCompletedUsesForCustomer(c.id),
    );
    final eligibleCustomersCount = customers
        .where((c) => bookingProvider.availableLoyaltyPointsForCustomer(c.id) >= 3)
        .length;

    UserModel? findCustomer(String customerId) {
      if (customerMap.containsKey(customerId)) return customerMap[customerId];
      for (final u in auth.allUsers) {
        if (u.id == customerId) return u;
      }
      return null;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Top Royal Blue & Gold Loyalty Overview Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF1E3A8A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 19,
                    backgroundColor: Color(0xFFFEF3C7),
                    child: Icon(
                      Icons.card_giftcard_rounded,
                      color: Color(0xFFD97706),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ລະບົບກວດສອບຄະແນນສະສົມ & ມອບຂອງລາງວັນບໍລິສັດ',
                            th: 'ระบบตรวจสอบคะแนนสะสม & มอบของรางวัลบริษัท',
                            en: 'Customer Loyalty & Company Gift Verification',
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ສະສົມ +1 ຄັ້ງອັດຕະໂນມັດເມື່ອຊ່າງສຳເລັດງານ • ແລກຂອງຂວັນ 3–50 ຄັ້ງ ຢູ່ບໍລິສັດ ProfixLaos',
                            th: 'สะสม +1 ครั้งอัตโนมัติเมื่อช่างเสร็จงาน • แลกของรางวัล 3–50 ครั้ง ที่บริษัท ProfixLaos',
                            en: '+1 automatic point per completed service • 3–50 office gift redemption',
                          ),
                          style: const TextStyle(
                            color: Color(0xFFDBEAFE),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _topStatTile(
                      '$totalCompletedUses ${AppStrings.tr(lang, lo: 'ຄັ້ງ', th: 'ครั้ง', en: 'Uses')}',
                      AppStrings.tr(lang, lo: 'ສະສົມສຳເລັດທັງໝົດ', th: 'สะสมสำเร็จทั้งหมด', en: 'Total Completed'),
                      const Color(0xFFDBEAFE),
                      const Color(0xFF1D4ED8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _topStatTile(
                      '${pendingVouchers.length} ${AppStrings.tr(lang, lo: 'ບັດ', th: 'บัตร', en: 'Pending')}',
                      AppStrings.tr(lang, lo: 'ລໍຖ້າມາຮັບຂອງລາງວັນ', th: 'รอรับของรางวัล', en: 'Awaiting Pickup'),
                      const Color(0xFFFEF3C7),
                      const Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _topStatTile(
                      '${handedOverVouchers.length} / $eligibleCustomersCount',
                      AppStrings.tr(lang, lo: 'ມອບແລ້ວ / ພ້ອມແລກ', th: 'มอบแล้ว / พร้อมแลก', en: 'Handed / Eligible'),
                      const Color(0xFFD1FAE5),
                      const Color(0xFF047857),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Section 1: 5-Prize Visual Stock & Redemption Summary Strip
        Text(
          AppStrings.tr(
            lang,
            lo: '🎁 ຊັ້ນວາງຂອງລາງວັນບໍລິສັດທັງ 5 ລະດັບ (3 – 50 ຄັ້ງ)',
            th: '🎁 ชั้นวางของรางวัลบริษัททั้ง 5 ระดับ (3 – 50 ครั้ง)',
            en: '🎁 Company 5-Tier Prize Catalog (3 – 50 Uses)',
          ),
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 158,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _giftCatalog.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final g = _giftCatalog[index];
              final redeemedCnt = allVouchers
                  .where((v) => v.giftId == g.id || v.pointsUsed == g.points)
                  .length;
              return Container(
                width: 142,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: g.points == 50
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFFE2E8F0),
                    width: g.points == 50 ? 1.6 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: g.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${g.points} ຄັ້ງ',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: g.color,
                            ),
                          ),
                        ),
                        Text(
                          'ແລກ $redeemedCnt',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: g.imageAsset.isEmpty
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D47A1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFFFB800),
                                ),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '15% OFF',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    'VIP COUPON',
                                    style: TextStyle(
                                      color: Color(0xFFFFE082),
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Image.asset(
                              g.imageAsset,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.card_giftcard_rounded,
                                size: 38,
                                color: g.color,
                              ),
                            ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: g.titleLo,
                        th: g.titleTh,
                        en: g.titleEn,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // Section 2: Redeemed Company Gift Vouchers (with Admin Confirm Handover)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              AppStrings.tr(
                lang,
                lo: '🎟️ ບັດແລກຂອງລາງວັນທີ່ລູກຄ້າຂໍຮັບຢູ່ບໍລິສັດ (${allVouchers.length})',
                th: '🎟️ บัตรแลกของรางวัลที่ลูกค้าขอรับที่บริษัท (${allVouchers.length})',
                en: '🎟️ Redeemed Company Pickup Vouchers (${allVouchers.length})',
              ),
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _filterChip(
                  'all',
                  '${AppStrings.tr(lang, lo: 'ທັງໝົດ', th: 'ทั้งหมด', en: 'All')} (${allVouchers.length})',
                ),
                const SizedBox(width: 6),
                _filterChip(
                  'pending',
                  '⏳ ${AppStrings.tr(lang, lo: 'ລໍຖ້າມາຮັບ', th: 'รอรับ', en: 'Pending')} (${pendingVouchers.length})',
                ),
                const SizedBox(width: 6),
                _filterChip(
                  'handed_over',
                  '✅ ${AppStrings.tr(lang, lo: 'ມອບແລ້ວ', th: 'มอบแล้ว', en: 'Done')} (${handedOverVouchers.length})',
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (visibleVouchers.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFEFF6FF),
                  child: Icon(
                    Icons.confirmation_number_outlined,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ຍັງບໍ່ມີບັດແລກຂອງລາງວັນໃນໝວດນີ້ — ເມື່ອລູກຄ້າສະສົມຄົບ 10–100 ຄັ້ງ ແລະ ກົດແລກ ບັດຈະປະກົດໃຫ້ Admin ກວດສອບ ແລະ ຢືນຢັນມອບຂອງລາງວັນທັນທີ!',
                      th: 'ยังไม่มีบัตรแลกของรางวัลในหมวดนี้ — เมื่อลูกค้าสะสมครบ 10–100 ครั้งและกดแลก บัตรจะแสดงให้ Admin ตรวจสอบทันที!',
                      en: 'No redeemed gift vouchers in this filter yet. Customer office pickup vouchers appear here live.',
                    ),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...visibleVouchers.map((v) {
            final cust = findCustomer(v.customerId);
            final asset = _assetForGift(v.giftId, v.pointsUsed);
            final redeemedText =
                DateFormat('dd/MM/yyyy HH:mm').format(v.redeemedAt);
            final giftName = AppStrings.tr(
              lang,
              lo: v.giftTitleLo,
              th: v.giftTitleTh,
              en: v.giftTitleEn,
            );
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: asset.isEmpty
                              ? const Icon(
                                  Icons.local_offer_rounded,
                                  color: AppTheme.primaryColor,
                                  size: 30,
                                )
                              : Image.asset(
                                  asset,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.card_giftcard_rounded,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      v.voucherCode,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: v.isHandedOver
                                          ? const Color(0xFFD1FAE5)
                                          : const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      v.isHandedOver
                                          ? AppStrings.tr(
                                              lang,
                                              lo: '✅ ມອບຂອງລາງວັນແລ້ວ',
                                              th: '✅ มอบของรางวัลแล้ว',
                                              en: '✅ Handed Over',
                                            )
                                          : AppStrings.tr(
                                              lang,
                                              lo: '⏳ ລໍຖ້າລູກຄ້າມາຮັບ',
                                              th: '⏳ รอลูกค้ามารับ',
                                              en: '⏳ Pending Pickup',
                                            ),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: v.isHandedOver
                                            ? const Color(0xFF047857)
                                            : const Color(0xFFB45309),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$giftName (${v.pointsUsed} ${AppStrings.tr(lang, lo: 'ຄະແນນ', th: 'คะแนน', en: 'pts')})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${AppStrings.tr(lang, lo: 'ລູກຄ້າ', th: 'ลูกค้า', en: 'Customer')}: ${cust != null ? AppStrings.personName(lang, cust.name) : v.customerId}${cust != null && cust.phone.isNotEmpty ? ' • ${cust.phone}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              Text(
                                '${AppStrings.tr(lang, lo: 'ວັນທີແລກ', th: 'วันที่แลก', en: 'Redeemed')}: $redeemedText',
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
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (v.isHandedOver && v.handedOverAt != null)
                          Expanded(
                            child: Text(
                              '✅ ${AppStrings.tr(lang, lo: 'ມອບເມື່ອ', th: 'มอบเมื่อ', en: 'Delivered')}: ${DateFormat('dd/MM/yyyy HH:mm').format(v.handedOverAt!)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.successColor,
                              ),
                            ),
                          ),
                        ElevatedButton.icon(
                          onPressed: () => bookingProvider
                              .toggleVoucherHandedOver(v.voucherCode),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: v.isHandedOver
                                ? Colors.grey.shade200
                                : AppTheme.successColor,
                            foregroundColor: v.isHandedOver
                                ? AppTheme.textPrimary
                                : Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          icon: Icon(
                            v.isHandedOver
                                ? Icons.undo_rounded
                                : Icons.check_circle_rounded,
                            size: 16,
                          ),
                          label: Text(
                            v.isHandedOver
                                ? AppStrings.tr(
                                    lang,
                                    lo: 'ປ່ຽນເປັນລໍຖ້າມາຮັບ',
                                    th: 'เปลี่ยนเป็นรอรับ',
                                    en: 'Mark Pending',
                                  )
                                : AppStrings.tr(
                                    lang,
                                    lo: 'ຢືນຢັນມອບຂອງລາງວັນແລ້ວ',
                                    th: 'ยืนยันมอบของรางวัลแล้ว',
                                    en: 'Confirm Handover',
                                  ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 18),

        // Section 3: Customer Loyalty Points Accumulation Table
        Text(
          AppStrings.tr(
            lang,
            lo: '👥 ຕາຕະລາງຄະແນນສະສົມຂອງລູກຄ້າແຕ່ລະຄົນ (${customers.length} ຄົນ)',
            th: '👥 ตารางคะแนนสะสมของลูกค้าแต่ละคน (${customers.length} คน)',
            en: '👥 Customer Loyalty Points Ledger (${customers.length})',
          ),
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...customers.map((cust) {
          final totalUses =
              bookingProvider.totalCompletedUsesForCustomer(cust.id);
          final availablePts =
              bookingProvider.availableLoyaltyPointsForCustomer(cust.id);
          final redeemedPts =
              bookingProvider.redeemedPointsForCustomer(cust.id);
          final progress = (availablePts / 50.0).clamp(0.0, 1.0);
          final canRedeemAny = availablePts >= 3;

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: canRedeemAny
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFEFF6FF),
                        child: Icon(
                          canRedeemAny
                              ? Icons.workspace_premium_rounded
                              : Icons.person_rounded,
                          color: canRedeemAny
                              ? const Color(0xFFD97706)
                              : AppTheme.primaryColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.personName(lang, cust.name),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${cust.phone}${cust.address.isNotEmpty ? ' • ${AppStrings.locationName(lang, cust.address)}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: canRedeemAny
                              ? const Color(0xFFD1FAE5)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$availablePts / 50 ${AppStrings.tr(lang, lo: 'ຄັ້ງ', th: 'ครั้ง', en: 'pts')}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: canRedeemAny
                                ? const Color(0xFF047857)
                                : AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        canRedeemAny
                            ? AppTheme.successColor
                            : AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        '✅ ${AppStrings.tr(lang, lo: 'ໃຊ້ບໍລິການສຳເລັດ', th: 'ใช้บริการสำเร็จ', en: 'Completed')}: $totalUses ${AppStrings.tr(lang, lo: 'ຄັ້ງ', th: 'ครั้ง', en: 'uses')}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '🎁 ${AppStrings.tr(lang, lo: 'ແລກໄປແລ້ວ', th: 'แลกไปแล้ว', en: 'Redeemed')}: $redeemedPts ${AppStrings.tr(lang, lo: 'ຄະແນນ', th: 'คะแนน', en: 'pts')}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        _nextPrizeLabel(availablePts, lang),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _topStatTile(
    String value,
    String label,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: textColor.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String key, String label) {
    final selected = _voucherFilter == key;
    return ChoiceChip(
      selected: selected,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : AppTheme.textPrimary,
        ),
      ),
      selectedColor: AppTheme.primaryColor,
      onSelected: (_) => setState(() => _voucherFilter = key),
    );
  }
}
