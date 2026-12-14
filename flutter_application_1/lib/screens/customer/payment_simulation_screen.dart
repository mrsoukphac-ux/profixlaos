import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/device_photo_picker_stub.dart'
    if (dart.library.html) '../../widgets/device_photo_picker_web.dart'
    if (dart.library.io) '../../widgets/device_photo_picker_io.dart';
import '../../widgets/status_badge.dart';

/// Complete Simulated Payment Screen for ProfixLaos supporting all 3 payment methods
/// and full Trilingual Localization (Lao / Thai / Eng).
class PaymentSimulationScreen extends StatefulWidget {
  final BookingModel booking;
  final bool isFromBookingCreation;

  const PaymentSimulationScreen({
    super.key,
    required this.booking,
    this.isFromBookingCreation = false,
  });

  @override
  State<PaymentSimulationScreen> createState() =>
       _PaymentSimulationScreenState();
}

class _PaymentSimulationScreenState extends State<PaymentSimulationScreen> {
  late PaymentMethod _selectedMethod;
  late String _referenceCode;
  String _selectedWalletProvider = 'M-Money (Lao Telecom)';
  String? _uploadedSlipDataUrl;
  String? _uploadedSlipFileName;
  final TextEditingController _slipNoteCtrl = TextEditingController();

  static const List<Map<String, dynamic>> _walletProviders = [
    {
      'name': 'M-Money (Lao Telecom)',
      'account': '020 5555 8899',
      'balanceKip': 1450000,
    },
    {
      'name': 'U-Money (Unitel)',
      'account': '020 9988 7766',
      'balanceKip': 980000,
    },
    {
      'name': 'BCEL OnePay Wallet',
      'account': 'PROFIX-WALLET-LA',
      'balanceKip': 2800000,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedMethod = widget.booking.paymentMethod;
    _referenceCode = widget.booking.paymentReference ??
        'LAOQR-${widget.booking.id.replaceAll('BK-', '')}-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
  }

  @override
  void dispose() {
    _slipNoteCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmSimulatedPayment(BookingModel liveBooking) async {
    final lang = context.read<AuthProvider>().language;
    final bookingProvider = context.read<BookingProvider>();
    final ok = await bookingProvider.payForBooking(
      bookingId: liveBooking.id,
      paymentMethod: _selectedMethod,
      paymentReference: _referenceCode,
      receiptImageUrl: _uploadedSlipDataUrl,
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.tr(
              lang,
              lo: 'ຊຳລະເງິນສຳເລັດແລ້ວ (${AppStrings.formatKip(lang, liveBooking.estimatedPriceKip)}) ຜ່ານ ${AppStrings.paymentMethodShortLabel(lang, _selectedMethod.apiValue)}!',
              th: 'ชำระเงินสำเร็จแล้ว (${AppStrings.formatKip(lang, liveBooking.estimatedPriceKip)}) ผ่าน ${AppStrings.paymentMethodShortLabel(lang, _selectedMethod.apiValue)}!',
              en: 'Payment successful (${AppStrings.formatKip(lang, liveBooking.estimatedPriceKip)}) via ${AppStrings.paymentMethodShortLabel(lang, _selectedMethod.apiValue)}!',
            ),
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = auth.language;
    final bookingProvider = context.watch<BookingProvider>();
    final liveBooking =
        bookingProvider.getBookingById(widget.booking.id) ?? widget.booking;
    final dateStr = DateFormat('dd/MM/yyyy').format(liveBooking.scheduledDate);
    final isAlreadyPaid = liveBooking.paymentStatus == PaymentStatus.paid;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAlreadyPaid
              ? AppStrings.tr(
                  lang,
                  lo: 'ໃບບິນການຊຳລະເງິນ (#${liveBooking.id})',
                  th: 'ใบเสร็จการชำระเงิน (#${liveBooking.id})',
                  en: 'Payment Receipt (#${liveBooking.id})',
                )
              : AppStrings.tr(
                  lang,
                  lo: 'ຊຳລະຄ່າບໍລິການຊ່າງສ້ອມແປງບ້ານ',
                  th: 'ชำระค่าบริการช่างซ่อมแซมบ้าน',
                  en: 'Pay Home Repair Service Fee',
                ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: LanguageSelectorButton(
                currentLanguage: lang,
                onLanguageChanged: auth.setLanguage,
                darkBackground: true,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Booking & Payment Amount Summary Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${AppStrings.tr(lang, lo: 'ລະຫັດຈອງ', th: 'รหัสจอง', en: 'Booking ID')}: #${liveBooking.id}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryColor,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            StatusBadge(status: liveBooking.status),
                          ],
                        ),
                        const Divider(height: 22),
                        _SummaryInfoRow(
                          label: AppStrings.tr(
                            lang,
                            lo: 'ໝວດໝູ່ບໍລິການ:',
                            th: 'หมวดหมู่บริการ:',
                            en: 'Service Category:',
                          ),
                          value: AppStrings.categoryName(
                              lang, liveBooking.categoryNameLao),
                        ),
                        const SizedBox(height: 6),
                        _SummaryInfoRow(
                          label: AppStrings.tr(
                            lang,
                            lo: 'ຊ່າງ / ຜູ້ໃຫ້ບໍລິການ:',
                            th: 'ช่าง / ผู้ให้บริการ:',
                            en: 'Technician / Provider:',
                          ),
                          value:
                              '${AppStrings.personName(lang, liveBooking.technicianName)} (${liveBooking.technicianPhone})',
                        ),
                        const SizedBox(height: 6),
                        _SummaryInfoRow(
                          label: AppStrings.tr(
                            lang,
                            lo: 'ວັນທີ & ເວລານັດ:',
                            th: 'วันที่ & เวลานัด:',
                            en: 'Scheduled Date & Time:',
                          ),
                          value: '$dateStr • ${liveBooking.scheduledTimeSlot}',
                        ),
                        const SizedBox(height: 6),
                        _SummaryInfoRow(
                          label: AppStrings.tr(
                            lang,
                            lo: 'ສະຖານທີ່:',
                            th: 'สถานที่:',
                            en: 'Service Location:',
                          ),
                          value: AppStrings.locationName(
                              lang, liveBooking.serviceAddress),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isAlreadyPaid
                                  ? [
                                      const Color(0xFF1B5E20),
                                      const Color(0xFF2E7D32)
                                    ]
                                  : [
                                      AppTheme.primaryColor,
                                      AppTheme.primaryLight
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isAlreadyPaid
                                        ? AppStrings.tr(
                                            lang,
                                            lo: 'ສະຖານະ: ຊຳລະເງິນແລ້ວ',
                                            th: 'สถานะ: ชำระเงินแล้ว',
                                            en: 'Status: Paid',
                                          )
                                        : AppStrings.tr(
                                            lang,
                                            lo: 'ຍອດຄ່າບໍລິການທີ່ຕ້ອງຊຳລະ',
                                            th: 'ยอดค่าบริการที่ต้องชำระ',
                                            en: 'Total Amount Due',
                                          ),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    AppStrings.formatKip(
                                        lang, liveBooking.estimatedPriceKip),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isAlreadyPaid
                                          ? Icons.verified_rounded
                                          : Icons.pending_actions_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      AppStrings.paymentStatusLabel(
                                          lang,
                                          liveBooking
                                              .paymentStatus.apiValue),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // If already paid, show digital receipt card
                if (isAlreadyPaid) ...[
                  _PaidReceiptCard(booking: liveBooking, lang: lang),
                ] else ...[
                  // 2. Payment Method Selector Tabs (allows switching between QR, Wallet, Cash)
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ເລືອກຊ່ອງທາງການຊຳລະເງິນ:',
                      th: 'เลือกช่องทางการชำระเงิน:',
                      en: 'Select Payment Method:',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: PaymentMethod.values.map((method) {
                      final isSelected = _selectedMethod == method;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () =>
                                setState(() => _selectedMethod = method),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : Colors.grey.shade300,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    method.icon,
                                    size: 20,
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.primaryColor,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppStrings.paymentMethodShortLabel(
                                        lang, method.apiValue),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? Colors.white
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
                  const SizedBox(height: 16),

                  // 3. Method-Specific Simulated Payment Box
                  if (_selectedMethod == PaymentMethod.bankQr)
                    _buildBankQrSimulationCard(
                        lang, liveBooking, bookingProvider)
                  else if (_selectedMethod == PaymentMethod.wallet)
                    _buildWalletSimulationCard(
                        lang, liveBooking, bookingProvider)
                  else
                    _buildCashSimulationCard(
                        lang, liveBooking, bookingProvider),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // Option A: Simulated Bank Transfer / LAO QR (BCEL One / LDB)
  // ===========================================================================
  Widget _buildBankQrSimulationCard(
    AppLanguage lang,
    BookingModel liveBooking,
    BookingProvider bookingProvider,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFC62828).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.qr_code_2_rounded,
                    color: Color(0xFFC62828),
                    size: 18,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'LAO QR • BCEL One / LDB Trust',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFC62828),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.tr(
                lang,
                lo: 'ສະແກນ QR Code ເພື່ອໂອນຊຳລະຄ່າບໍລິການ',
                th: 'สแกน QR Code เพื่อโอนชำระค่าบริการ',
                en: 'Scan QR Code to Transfer Service Payment',
              ),
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
            ),
            const SizedBox(height: 14),

            // Simulated LAO QR Code Box
            Container(
              width: 215,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.primaryColor, width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'PROFIXLAOS OFFICIAL QR',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Icon(
                    Icons.qr_code_2_rounded,
                    size: 148,
                    color: Color(0xFF0F172A),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.formatKip(lang, liveBooking.estimatedPriceKip),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppTheme.accentColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Reference Code & Bank Account Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _SummaryInfoRow(
                    label: AppStrings.tr(
                      lang,
                      lo: 'ຊື່ບັນຊີປາຍທາງ:',
                      th: 'ชื่อบัญชีปลายทาง:',
                      en: 'Recipient Account:',
                    ),
                    value: 'PROFIXLAOS SERVICE CO., LTD',
                  ),
                  const SizedBox(height: 4),
                  _SummaryInfoRow(
                    label: AppStrings.tr(
                      lang,
                      lo: 'ເລກອ້າງອີງ (Reference):',
                      th: 'เลขอ้างอิง (Reference):',
                      en: 'Reference Code:',
                    ),
                    value: _referenceCode,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Real Transfer Slip Photo Upload (Phone Gallery / Camera / PC)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _uploadedSlipDataUrl != null
                    ? AppTheme.successColor.withValues(alpha: 0.08)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _uploadedSlipDataUrl != null
                      ? AppTheme.successColor
                      : Colors.grey.shade300,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _uploadedSlipDataUrl != null
                            ? Icons.check_circle_rounded
                            : Icons.receipt_long_rounded,
                        color: _uploadedSlipDataUrl != null
                            ? AppTheme.successColor
                            : AppTheme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _uploadedSlipDataUrl != null
                              ? 'ແນບຮູບສະລິບໂອນເງິນແລ້ວ (${_uploadedSlipFileName ?? _referenceCode})'
                              : AppStrings.tr(
                                  lang,
                                  lo: 'ແນບຮູບສະລິບໂອນເງິນຈິງ (Gallery / ຖ່າຍຮູບ)',
                                  th: 'แนบรูปสลิปโอนเงินจริง (Gallery / ถ่ายรูป)',
                                  en: 'Attach Real Transfer Slip (Gallery / Camera)',
                                ),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _uploadedSlipDataUrl != null
                                ? AppTheme.successColor
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      if (_uploadedSlipDataUrl != null)
                        IconButton(
                          tooltip: 'ລຶບຮູບສະລິບ',
                          onPressed: () => setState(() {
                            _uploadedSlipDataUrl = null;
                            _uploadedSlipFileName = null;
                          }),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppTheme.dangerColor,
                          ),
                        ),
                    ],
                  ),
                  if (_uploadedSlipDataUrl != null &&
                      _uploadedSlipDataUrl!.startsWith('data:image')) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        base64Decode(_uploadedSlipDataUrl!.split(',').last),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked =
                                await pickDevicePhoto(preferCamera: false);
                            if (picked != null && mounted) {
                              setState(() {
                                _uploadedSlipDataUrl = picked.dataUrl;
                                _uploadedSlipFileName = picked.fileName;
                              });
                            }
                          },
                          icon: const Icon(Icons.photo_library_rounded, size: 16),
                          label: const Text(
                            'ເລືອກຮູບສະລິບ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked =
                                await pickDevicePhoto(preferCamera: true);
                            if (picked != null && mounted) {
                              setState(() {
                                _uploadedSlipDataUrl = picked.dataUrl;
                                _uploadedSlipFileName = picked.fileName;
                              });
                            }
                          },
                          icon: const Icon(Icons.camera_alt_rounded, size: 16),
                          label: const Text(
                            'ຖ່າຍຮູບສະລິບ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Primary Action: Confirm & Sync Payment Live to Firebase Cloud
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: bookingProvider.isLoading
                    ? null
                    : () => _confirmSimulatedPayment(liveBooking),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                icon: const Icon(Icons.cloud_done_rounded),
                label: Text(
                  bookingProvider.isLoading
                      ? AppStrings.tr(
                          lang,
                          lo: 'ກຳລັງບັນທຶກ & ຊິງຂໍ້ມູນການຊຳລະ...',
                          th: 'กำลังบันทึก & ซิงค์ข้อมูลการชำระ...',
                          en: 'Saving & syncing payment...',
                        )
                      : AppStrings.tr(
                          lang,
                          lo: 'ຢືນຢັນການໂອນເງິນ (ຊິງຂໍ້ມູນທັນທີ)',
                          th: 'ยืนยันการโอนเงิน (ซิงค์ข้อมูลทันที)',
                          en: 'Confirm QR Payment (Sync Live)',
                        ),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            if (widget.isFromBookingCreation) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ຊຳລະພາຍຫຼັງໃນໜ້າ "ການຈອງຂອງຂ້ອຍ"',
                    th: 'ชำระภายหลังในหน้า "การจองของฉัน"',
                    en: 'Pay Later in "My Bookings"',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // Option B: Simulated E-Wallet Payment (M-Money / U-Money / OnePay Wallet)
  // ===========================================================================
  Widget _buildWalletSimulationCard(
    AppLanguage lang,
    BookingModel liveBooking,
    BookingProvider bookingProvider,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      AppTheme.primaryColor.withValues(alpha: 0.12),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: AppTheme.primaryColor,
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
                          lo: 'ຊຳລະຜ່ານກະເປົາເງິນອີເລັກໂທຣນິກ (E-Wallet)',
                          th: 'ชำระผ่านกระเป๋าเงินอิเล็กทรอนิกส์ (E-Wallet)',
                          en: 'Pay via Digital Wallet (E-Wallet)',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ເລືອກຜູ້ໃຫ້ບໍລິການ Wallet ທີ່ຕ້ອງການຕັດຍອດເງິນ',
                          th: 'เลือกผู้ให้บริการ Wallet ที่ต้องการตัดยอดเงิน',
                          en: 'Choose your preferred wallet provider',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            ..._walletProviders.map((w) {
              final name = w['name'] as String;
              final account = w['account'] as String;
              final balanceKip = w['balanceKip'] as int;
              final isSelected = _selectedWalletProvider == name;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : Colors.grey.shade300,
                    width: isSelected ? 1.8 : 1,
                  ),
                ),
                child: ListTile(
                  onTap: () =>
                      setState(() => _selectedWalletProvider = name),
                  leading: const Icon(
                    Icons.wallet_rounded,
                    color: AppTheme.primaryColor,
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: Text(
                    '${AppStrings.tr(lang, lo: 'ເບີກະເປົາ', th: 'เบอร์กระเป๋า', en: 'Account')}: $account • ${AppStrings.tr(lang, lo: 'ຍອດເງິນຄົງເຫຼືອ', th: 'ยอดคงเหลือ', en: 'Balance')}: ${AppStrings.formatKip(lang, balanceKip)}',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  trailing: Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color:
                        isSelected ? AppTheme.primaryColor : Colors.grey,
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _SummaryInfoRow(
                    label: AppStrings.tr(
                      lang,
                      lo: 'ກະເປົາເງິນທີ່ເລືອກ:',
                      th: 'กระเป๋าเงินที่เลือก:',
                      en: 'Selected Wallet:',
                    ),
                    value: _selectedWalletProvider,
                  ),
                  const SizedBox(height: 4),
                  _SummaryInfoRow(
                    label: AppStrings.tr(
                      lang,
                      lo: 'ລະຫັດທຸລະກຳ (Ref):',
                      th: 'รหัสธุรกรรม (Ref):',
                      en: 'Transaction Ref:',
                    ),
                    value: _referenceCode,
                  ),
                  const SizedBox(height: 4),
                  _SummaryInfoRow(
                    label: AppStrings.tr(
                      lang,
                      lo: 'ຍອດຕັດຊຳລະ:',
                      th: 'ยอดตัดชำระ:',
                      en: 'Deduction Amount:',
                    ),
                    value: AppStrings.formatKip(
                        lang, liveBooking.estimatedPriceKip),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: bookingProvider.isLoading
                  ? null
                  : () => _confirmSimulatedPayment(liveBooking),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              icon: const Icon(Icons.check_circle_rounded),
              label: Text(
                bookingProvider.isLoading
                    ? AppStrings.tr(
                        lang,
                        lo: 'ກຳລັງດຳເນີນການ...',
                        th: 'กำลังดำเนินการ...',
                        en: 'Processing...',
                      )
                    : AppStrings.tr(
                        lang,
                        lo: 'ຢືນຢັນການຊຳລະຜ່ານ $_selectedWalletProvider',
                        th: 'ยืนยันการชำระผ่าน $_selectedWalletProvider',
                        en: 'Confirm Payment via $_selectedWalletProvider',
                      ),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (widget.isFromBookingCreation) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ຊຳລະພາຍຫຼັງໃນໜ້າ "ການຈອງຂອງຂ້ອຍ"',
                    th: 'ชำระภายหลังในหน้า "การจองของฉัน"',
                    en: 'Pay Later in "My Bookings"',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // Option C: On-Site Cash Payment Flow (ເງິນສົດ ຈ່າຍໜ້າງານ)
  // ===========================================================================
  Widget _buildCashSimulationCard(
    AppLanguage lang,
    BookingModel liveBooking,
    BookingProvider bookingProvider,
  ) {
    final isServiceCompleted = liveBooking.status == BookingStatus.completed;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.warningColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.warningColor.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.payments_rounded,
                    color: AppTheme.warningColor,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ຊຳລະເງິນສົດທີ່ໜ້າງານ (On-Site Cash Payment)',
                            th: 'ชำระเงินสดที่หน้างาน (On-Site Cash Payment)',
                            en: 'On-Site Cash Payment',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isServiceCompleted
                              ? AppStrings.tr(
                                  lang,
                                  lo: 'ວຽກສ້ອມແປງບ້ານສຳເລັດແລ້ວ (Completed)! ທ່ານສາມາດກົດຢືນຢັນການຈ່າຍເງິນສົດໃຫ້ຊ່າງຂ້າງລຸ່ມນີ້ໄດ້ເລີຍ.',
                                  th: 'งานซ่อมแซมบ้านเสร็จแล้ว (Completed)! ท่านสามารถกดยืนยันการจ่ายเงินสดให้ช่างด้านล่างนี้ได้เลย',
                                  en: 'Home repair service is completed! You can confirm your on-site cash payment below.',
                                )
                              : AppStrings.tr(
                                  lang,
                                  lo: 'ສະຖານະການຊຳລະຈະຍັງເປັນ "ລໍຖ້າຊຳລະເງິນ" ຈົນກວ່າຊ່າງຈະດຳເນີນການສ້ອມແປງບ້ານສຳເລັດ ແລ້ວຈຶ່ງຊຳລະເງິນສົດໂດຍກົງໃຫ້ຊ່າງທີ່ໜ້າງານ.',
                                  th: 'สถานะการชำระจะยังเป็น "รอชำระเงิน" จนกว่าช่างจะดำเนินการซ่อมแซมบ้านสำเร็จ แล้วจึงชำระเงินสดโดยตรงให้ช่างที่หน้างาน',
                                  en: 'Payment status remains "Unpaid" until the technician completes the repair job, after which you pay cash directly on-site.',
                                ),
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (isServiceCompleted)
              ElevatedButton.icon(
                onPressed: bookingProvider.isLoading
                    ? null
                    : () => _confirmSimulatedPayment(liveBooking),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                icon: const Icon(Icons.verified_rounded),
                label: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ຢືນຢັນການຊຳລະເງິນສົດໜ້າງານສຳເລັດ',
                    th: 'ยืนยันการชำระเงินสดหน้างานสำเร็จ',
                    en: 'Confirm On-Site Cash Payment',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              )
            else ...[
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ບັນທຶກການເລືອກ "ຈ່າຍເງິນສົດໜ້າງານ" ແລ້ວ (ຊຳລະເມື່ອຊ່າງເຮັດວຽກສຳເລັດ)',
                          th: 'บันทึกการเลือก "จ่ายเงินสดหน้างาน" แล้ว (ชำระเมื่อช่างทำงานเสร็จ)',
                          en: 'Saved "Pay Cash on Site" (Pay upon service completion)',
                        ),
                      ),
                      backgroundColor: AppTheme.primaryColor,
                    ),
                  );
                  Navigator.of(context).pop(false);
                },
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ຮັບຊາບ (ຈ່າຍເງິນສົດເມື່ອຊ່າງເຮັດວຽກສຳເລັດ)',
                    th: 'รับทราบ (จ่ายเงินสดเมื่อช่างทำงานเสร็จ)',
                    en: 'Got It (Pay Cash After Job Completion)',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  await bookingProvider.updateStatus(
                    bookingId: liveBooking.id,
                    newStatus: BookingStatus.completed,
                    technicianNote:
                        'ດຳເນີນງານສຳເລັດ ແລະ ຮັບຊຳລະເງິນສົດໜ້າງານແລ້ວ',
                  );
                  await _confirmSimulatedPayment(
                    liveBooking.copyWith(status: BookingStatus.completed),
                  );
                },
                icon: const Icon(Icons.fast_forward_rounded, size: 18),
                label: Text(
                  AppStrings.tr(
                    lang,
                    lo: 'ຈຳລອງວ່າຊ່າງເຮັດວຽກສຳເລັດ & ຈ່າຍເງິນສົດແລ້ວ (Demo)',
                    th: 'จำลองว่าช่างทำงานเสร็จ & จ่ายเงินสดแล้ว (Demo)',
                    en: 'Simulate Job Completed & Cash Paid (Demo)',
                  ),
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaidReceiptCard extends StatelessWidget {
  final BookingModel booking;
  final AppLanguage lang;

  const _PaidReceiptCard({
    required this.booking,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final paidTimeStr = DateFormat('dd/MM/yyyy HH:mm')
        .format(booking.paidAt ?? booking.createdAt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Color(0xFFD1FAE5),
              child: Icon(
                Icons.check_circle_rounded,
                color: AppTheme.successColor,
                size: 38,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              AppStrings.tr(
                lang,
                lo: 'ຊຳລະຄ່າບໍລິການສຳເລັດແລ້ວ',
                th: 'ชำระค่าบริการสำเร็จแล้ว',
                en: 'Payment Completed Successfully',
              ),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.successColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${AppStrings.tr(lang, lo: 'ເລກອ້າງອີງ', th: 'เลขอ้างอิง', en: 'Ref')}: ${booking.paymentReference ?? "TXN-${booking.id}"}',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSecondary,
              ),
            ),
            const Divider(height: 24),
            _SummaryInfoRow(
              label: AppStrings.tr(
                lang,
                lo: 'ຊ່ອງທາງການຊຳລະ:',
                th: 'ช่องทางการชำระ:',
                en: 'Payment Method:',
              ),
              value: AppStrings.paymentMethodFullLabel(
                  lang, booking.paymentMethod.apiValue),
            ),
            const SizedBox(height: 8),
            _SummaryInfoRow(
              label: AppStrings.tr(
                lang,
                lo: 'ວັນທີ & ເວລາຊຳລະ:',
                th: 'วันที่ & เวลาชำระ:',
                en: 'Paid Date & Time:',
              ),
              value: paidTimeStr,
            ),
            const SizedBox(height: 8),
            _SummaryInfoRow(
              label: AppStrings.tr(
                lang,
                lo: 'ຍອດຊຳລະທັງໝົດ:',
                th: 'ยอดชำระทั้งหมด:',
                en: 'Total Paid:',
              ),
              value: AppStrings.formatKip(lang, booking.estimatedPriceKip),
            ),
            if (booking.receiptImageUrl != null &&
                booking.receiptImageUrl!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _SummaryInfoRow(
                label: AppStrings.tr(
                  lang,
                  lo: 'ໄຟລ໌ສະລິບແນບ:',
                  th: 'ไฟล์สลิปแนบ:',
                  en: 'Attached Slip:',
                ),
                value: booking.receiptImageUrl!,
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text(
                  AppStrings.tr(lang, lo: 'ກັບຄືນ', th: 'กลับคืน', en: 'Back'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryInfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
