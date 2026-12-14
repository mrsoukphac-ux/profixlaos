import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_model.dart';
import '../../models/technician_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/lao_address_picker.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/work_site_photo_picker.dart';
import 'payment_simulation_screen.dart';

/// Booking Form Screen where Customers schedule a date & flexible time (24/7 custom clock picker + icon slots),
/// describe the repair/cleaning need, and choose their preferred Payment Method.
class CreateBookingScreen extends StatefulWidget {
  final TechnicianModel technician;

  const CreateBookingScreen({
    super.key,
    required this.technician,
  });

  @override
  State<CreateBookingScreen> createState() => _CreateBookingScreenState();
}

class _CreateBookingScreenState extends State<CreateBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _problemController = TextEditingController();
  late TextEditingController _addressController;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 11, minute: 0);
  String _selectedTimeSlot = '09:00 - 11:00';
  PaymentMethod _selectedPaymentMethod = PaymentMethod.bankQr;
  final List<String> _attachedPhotoUrls = [];

  final List<Map<String, dynamic>> _presetSlots = const [
    {
      'slot': '08:30 - 10:30',
      'labelLo': 'ຕອນເຊົ້າ',
      'labelTh': 'ตอนเช้า',
      'labelEn': 'Morning',
      'icon': Icons.wb_twilight_rounded,
      'startHour': 8,
      'startMin': 30,
      'endHour': 10,
      'endMin': 30,
    },
    {
      'slot': '09:00 - 11:00',
      'labelLo': 'ຊ່ວງເຊົ້າ',
      'labelTh': 'ช่วงสาย',
      'labelEn': 'Late Morning',
      'icon': Icons.wb_sunny_outlined,
      'startHour': 9,
      'startMin': 0,
      'endHour': 11,
      'endMin': 0,
    },
    {
      'slot': '13:00 - 15:00',
      'labelLo': 'ຕອນບ່າຍ',
      'labelTh': 'ตอนบ่าย',
      'labelEn': 'Afternoon',
      'icon': Icons.light_mode_rounded,
      'startHour': 13,
      'startMin': 0,
      'endHour': 15,
      'endMin': 0,
    },
    {
      'slot': '15:30 - 17:30',
      'labelLo': 'ຕອນແລງ',
      'labelTh': 'ช่วงเย็น',
      'labelEn': 'Late Afternoon',
      'icon': Icons.wb_cloudy_outlined,
      'startHour': 15,
      'startMin': 30,
      'endHour': 17,
      'endMin': 30,
    },
    {
      'slot': '18:30 - 20:30',
      'labelLo': 'ຕອນຄ່ຳ / ນອກໂມງ',
      'labelTh': 'ช่วงค่ำ / นอกเวลา',
      'labelEn': 'Evening / After Hours',
      'icon': Icons.nights_stay_outlined,
      'startHour': 18,
      'startMin': 30,
      'endHour': 20,
      'endMin': 30,
    },
  ];

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    _addressController = TextEditingController(
      text: AppStrings.locationName(
        auth.language,
        user?.address ?? 'ນະຄອນຫຼວງວຽງຈັນ',
      ),
    );
  }

  @override
  void dispose() {
    _problemController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _syncSlotFromTimes() {
    setState(() {
      _selectedTimeSlot =
          '${_formatTimeOfDay(_startTime)} - ${_formatTimeOfDay(_endTime)}';
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickCustomStartTime() async {
    final lang = context.read<AuthProvider>().language;
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      helpText: AppStrings.tr(
        lang,
        lo: 'ເລືອກເວລາເລີ່ມຕົ້ນໃຫ້ຊ່າງເຂົ້າບໍລິການ (ປັບໄດ້ 24 ຊົ່ວໂມງ)',
        th: 'เลือกเวลาเริ่มต้นให้ช่างเข้าบริการ (ปรับได้ 24 ชั่วโมง)',
        en: 'Select Service Start Time (24-Hour Flexible)',
      ),
      cancelText: AppStrings.tr(lang, lo: 'ຍົກເລີກ', th: 'ยกเลิก', en: 'Cancel'),
      confirmText: AppStrings.tr(lang, lo: 'ຕົກລົງ', th: 'ตกลง', en: 'OK'),
    );
    if (picked != null) {
      _startTime = picked;
      _endTime = TimeOfDay(
        hour: (picked.hour + 2) % 24,
        minute: picked.minute,
      );
      _syncSlotFromTimes();
    }
  }

  Future<void> _pickCustomEndTime() async {
    final lang = context.read<AuthProvider>().language;
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
      helpText: AppStrings.tr(
        lang,
        lo: 'ເລືອກເວລາສິ້ນສຸດໂດຍປະມານ',
        th: 'เลือกเวลาสิ้นสุดโดยประมาณ',
        en: 'Select Estimated End Time',
      ),
      cancelText: AppStrings.tr(lang, lo: 'ຍົກເລີກ', th: 'ยกเลิก', en: 'Cancel'),
      confirmText: AppStrings.tr(lang, lo: 'ຕົກລົງ', th: 'ตกลง', en: 'OK'),
    );
    if (picked != null) {
      _endTime = picked;
      _syncSlotFromTimes();
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;
    final lang = auth.language;

    final bookingProvider = context.read<BookingProvider>();
    final created = await bookingProvider.createBooking(
      customerId: user.id,
      customerName: user.name,
      customerPhone: user.phone,
      technicianId: widget.technician.id,
      technicianName: widget.technician.name,
      technicianPhone: widget.technician.phone,
      categoryNameLao: widget.technician.categoryNameLao,
      problemDescription: _problemController.text.trim(),
      serviceAddress: _addressController.text.trim(),
      scheduledDate: _selectedDate,
      scheduledTimeSlot: _selectedTimeSlot,
      estimatedPriceKip: widget.technician.startingPriceKip,
      paymentMethod: _selectedPaymentMethod,
      attachmentUrls: List<String>.from(_attachedPhotoUrls),
    );

    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.tr(
              lang,
              lo: 'ສ້າງລາຍການຈອງສຳເລັດ (#${created.id})! ກະລຸນາດຳເນີນການຊຳລະເງິນ',
              th: 'สร้างรายการจองสำเร็จ (#${created.id})! กรุณาดำเนินการชำระเงิน',
              en: 'Booking created (#${created.id})! Please proceed to payment.',
            ),
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentSimulationScreen(
            booking: created,
            isFromBookingCreation: true,
          ),
        ),
      );
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } else if (mounted && bookingProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.errorMessage!),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = auth.language;
    final bookingProvider = context.watch<BookingProvider>();
    final dateText = DateFormat('dd/MM/yyyy').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.tr(
            lang,
            lo: 'ຈອງຊ່າງສ້ອມແປງ',
            th: 'จองช่างซ่อมบ้าน',
            en: 'Book Technician',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: LanguageSelectorButton(
                currentLanguage: lang,
                onLanguageChanged: (newLang) {
                  auth.setLanguage(newLang);
                  _addressController.text = AppStrings.locationName(
                    newLang,
                    auth.currentUser?.address ?? 'ນະຄອນຫຼວງວຽງຈັນ',
                  );
                },
                darkBackground: true,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Selected Technician Summary
              Card(
                child: ListTile(
                  leading: UserAvatar(
                    avatarUrl: widget.technician.avatarUrl,
                    fallbackText: widget.technician.name,
                    radius: 22,
                  ),
                  title: Text(
                    AppStrings.personName(lang, widget.technician.name),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${AppStrings.categoryName(lang, widget.technician.categoryId, widget.technician.categoryNameLao)} • ${AppStrings.tr(lang, lo: 'ເລີ່ມຕົ້ນ', th: 'เริ่มต้น', en: 'Starting at')} ${AppStrings.formatKip(lang, widget.technician.startingPriceKip)}',
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 1. Date & Flexible Time Selection
              Text(
                AppStrings.tr(
                  lang,
                  lo: '1. ວັນທີ & ເວລານັດໝາຍ',
                  th: '1. วันที่ & เวลานัดหมาย',
                  en: '1. Date & Time',
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
              ),
              const SizedBox(height: 10),

              // Date & Custom Clock Picker Row
              Row(
                children: [
                  // Date Picker Box
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: AppStrings.tr(
                            lang,
                            lo: 'ວັນທີນັດໝາຍ',
                            th: 'วันที่นัดหมาย',
                            en: 'Date',
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          prefixIcon: const Icon(
                            Icons.calendar_month_rounded,
                            size: 19,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        child: Text(
                          dateText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Custom Time Picker Box (Clickable Clock Icon)
                  Expanded(
                    child: InkWell(
                      onTap: _pickCustomStartTime,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: AppStrings.tr(
                            lang,
                            lo: 'ເວລານັດໝາຍ',
                            th: 'เวลานัดหมาย',
                            en: 'Time Slot',
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          prefixIcon: const Icon(
                            Icons.access_time_filled_rounded,
                            size: 19,
                            color: AppTheme.accentColor,
                          ),
                        ),
                        child: Text(
                          _selectedTimeSlot,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.accentColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Fine-tune Start & End Time Bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ກຳນົດໂມງເອງໄດ້ຕະຫຼອດ 24 ຊມ:',
                            th: 'กำหนดเวลาเองได้ตลอด 24 ชม.:',
                            en: 'Set custom 24-hour time:',
                          ),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _pickCustomStartTime,
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          icon: const Icon(Icons.more_time_rounded, size: 16),
                          label: Text(
                            '${AppStrings.tr(lang, lo: 'ເລີ່ມ', th: 'เริ่ม', en: 'Start')}: ${_formatTimeOfDay(_startTime)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            AppStrings.tr(lang, lo: 'ຫາ', th: 'ถึง', en: 'to'),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _pickCustomEndTime,
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          icon: const Icon(
                            Icons.av_timer_rounded,
                            size: 16,
                          ),
                          label: Text(
                            '${AppStrings.tr(lang, lo: 'ສິ້ນສຸດ', th: 'สิ้นสุด', en: 'End')}: ${_formatTimeOfDay(_endTime)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Quick Time Slot Chips with Clock/Sun/Moon Icons
              Text(
                AppStrings.tr(
                  lang,
                  lo: 'ຫຼື ເລືອກຊ່ວງເວລາດ່ວນ:',
                  th: 'หรือ เลือกช่วงเวลาด่วน:',
                  en: 'Or pick a quick time slot:',
                ),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presetSlots.map((item) {
                  final slot = item['slot'] as String;
                  final label = AppStrings.tr(
                    lang,
                    lo: item['labelLo'] as String,
                    th: item['labelTh'] as String,
                    en: item['labelEn'] as String,
                  );
                  final icon = item['icon'] as IconData;
                  final isSelected = _selectedTimeSlot == slot;

                  return ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(
                      icon,
                      size: 15,
                      color: isSelected
                          ? AppTheme.primaryColor
                          : AppTheme.textSecondary,
                    ),
                    label: Text(
                      MediaQuery.sizeOf(context).width < 600
                          ? slot
                          : '$slot ($label)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _selectedTimeSlot = slot;
                        _startTime = TimeOfDay(
                          hour: item['startHour'] as int,
                          minute: item['startMin'] as int,
                        );
                        _endTime = TimeOfDay(
                          hour: item['endHour'] as int,
                          minute: item['endMin'] as int,
                        );
                      });
                    },
                    selectedColor:
                        AppTheme.primaryColor.withValues(alpha: 0.16),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // 2. Problem Description & Service Address
              Text(
                AppStrings.tr(
                  lang,
                  lo: '2. ລາຍລະອຽດ & ສະຖານທີ່',
                  th: '2. รายละเอียด & สถานที่',
                  en: '2. Details & Address',
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _problemController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: AppStrings.tr(
                    lang,
                    lo: 'ອະທິບາຍບັນຫາ / ວຽກທີ່ຕ້ອງການສ້ອມ',
                    th: 'อธิบายปัญหา / งานที่ต้องการซ่อม',
                    en: 'Describe the repair needed',
                  ),
                  hintText: AppStrings.tr(
                    lang,
                    lo: 'ເຊັ່ນ: ແອບໍ່ເຢັນ, ທໍ່ນ້ຳຮົ່ວ, ໄຟຊັອດ...',
                    th: 'เช่น แอร์ไม่เย็น, ท่อน้ำรั่ว, ไฟช็อต...',
                    en: 'e.g., AC not cooling, pipe leak, electrical issue...',
                  ),
                  alignLabelWithHint: true,
                ),
                validator: (val) => (val == null || val.trim().length < 5)
                    ? AppStrings.tr(
                        lang,
                        lo: 'ກະລຸນາລະບຸລາຍລະອຽດບັນຫາທີ່ຕ້ອງການສ້ອມແປງໃຫ້ຊັດເຈນ',
                        th: 'กรุณาระบุรายละเอียดปัญหาที่ต้องการซ่อมแซมให้ชัดเจน',
                        en: 'Please describe the repair issue clearly (min 5 chars)',
                      )
                    : null,
              ),
              const SizedBox(height: 12),

              // Attach Work-Site or Design Reference Photos Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.add_photo_alternate_rounded,
                                color: AppTheme.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  AppStrings.tr(
                                    lang,
                                    lo: 'ຮູບໜ້າງານ (${_attachedPhotoUrls.length})',
                                    th: 'รูปหน้างาน (${_attachedPhotoUrls.length})',
                                    en: 'Photos (${_attachedPhotoUrls.length})',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final pickedUrl =
                                await showWorkSitePhotoPickerDialog(context);
                            if (pickedUrl != null &&
                                pickedUrl.isNotEmpty &&
                                !_attachedPhotoUrls.contains(pickedUrl)) {
                              setState(() {
                                _attachedPhotoUrls.add(pickedUrl);
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppTheme.primaryColor.withValues(alpha: 0.1),
                            foregroundColor: AppTheme.primaryColor,
                            elevation: 0,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.add_a_photo_rounded, size: 16),
                          label: Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ເພີ່ມຮູບ',
                              th: 'เพิ่มรูป',
                              en: 'Add Photo',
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
                        lo: 'ເລືອກຮູບຈາກໂທລະສັບ ເພື່ອໃຫ້ຊ່າງກຽມເຄື່ອງມືຖືກຕ້ອງ',
                        th: 'เลือกรูปจากมือถือ เพื่อให้ช่างเตรียมเครื่องมือถูกต้อง',
                        en: 'Pick a photo from your phone so the technician brings the right tools',
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    if (_attachedPhotoUrls.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(
                          _attachedPhotoUrls.length,
                          (idx) => WorkSitePhotoThumbnail(
                            imageUrl: _attachedPhotoUrls[idx],
                            onRemove: () {
                              setState(() {
                                _attachedPhotoUrls.removeAt(idx);
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Interactive Lao Address Field (Province • District • Village Picker)
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                onTap: () async {
                  final pickedAddress = await showLaoAddressPickerDialog(
                    context: context,
                    currentAddress: _addressController.text,
                  );
                  if (pickedAddress != null && pickedAddress.isNotEmpty) {
                    setState(() => _addressController.text =
                        AppStrings.locationName(lang, pickedAddress));
                  }
                },
                decoration: InputDecoration(
                  labelText: AppStrings.tr(
                    lang,
                    lo: 'ທີ່ຢູ່ຮັບບໍລິການ',
                    th: 'ที่อยู่รับบริการ',
                    en: 'Service Address',
                  ),
                  prefixIcon: const Icon(
                    Icons.place_rounded,
                    color: AppTheme.primaryColor,
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: TextButton.icon(
                      onPressed: () async {
                        final pickedAddress = await showLaoAddressPickerDialog(
                          context: context,
                          currentAddress: _addressController.text,
                        );
                        if (pickedAddress != null &&
                            pickedAddress.isNotEmpty) {
                          setState(() => _addressController.text =
                              AppStrings.locationName(lang, pickedAddress));
                        }
                      },
                      style: TextButton.styleFrom(
                        backgroundColor:
                            AppTheme.primaryColor.withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.map_rounded, size: 16),
                      label: Text(
                        AppStrings.tr(
                          lang,
                          lo: 'ເລືອກ ແຂວງ/ເມືອງ/ບ້ານ',
                          th: 'เลือก แขวง/เมือง/บ้าน',
                          en: 'Pick Province/District/Village',
                        ),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? AppStrings.tr(
                        lang,
                        lo: 'ກະລຸນາປ້ອນ ຫຼື ເລືອກສະຖານທີ່ບໍລິການ',
                        th: 'กรุณาป้อน หรือ เลือกสถานที่บริการ',
                        en: 'Please enter or pick a service location',
                      )
                    : null,
              ),
              const SizedBox(height: 20),

              // 3. Payment Method Selection
              Text(
                AppStrings.tr(
                  lang,
                  lo: '3. ເລືອກຊ່ອງທາງການຊຳລະເງິນ',
                  th: '3. เลือกช่องทางการชำระเงิน',
                  en: '3. Select Payment Method',
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 10),
              ...PaymentMethod.values.map((method) {
                final isSelected = _selectedPaymentMethod == method;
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
                        setState(() => _selectedPaymentMethod = method),
                    leading: Icon(
                      method.icon,
                      color: isSelected
                          ? AppTheme.primaryColor
                          : AppTheme.textSecondary,
                    ),
                    title: Text(
                      AppStrings.paymentMethodFullLabel(lang, method.apiValue),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    trailing: Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey.shade400,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: bookingProvider.isLoading ? null : _submitBooking,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(
                  bookingProvider.isLoading
                      ? AppStrings.tr(
                          lang,
                          lo: 'ກຳລັງສົ່ງຄຳຂໍຈອງ...',
                          th: 'กำลังส่งคำขอจอง...',
                          en: 'Submitting booking...',
                        )
                      : AppStrings.tr(
                          lang,
                          lo: 'ຢືນຢັນການຈອງບໍລິການ',
                          th: 'ยืนยันการจองบริการ',
                          en: 'Confirm Service Booking',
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
