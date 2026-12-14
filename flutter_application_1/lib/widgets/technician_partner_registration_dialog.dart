import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/app_theme.dart';
import '../models/service_category_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/technician_provider.dart';
import 'lao_address_picker.dart';
import 'user_avatar.dart';

/// Opens the 4-Step "ສະໝັກເປັນຊ່າງຮ່ວມງານກັບ ProFix Laos (Technician Partner)" Modal Dialog
/// matching the exact navy/amber visual design and 4-step standardized customer-focused fields.
Future<void> showTechnicianPartnerRegistrationDialog(
  BuildContext context, {
  bool autoLoginAsTechnicianOnSubmit = false,
}) async {
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => TechnicianPartnerRegistrationDialog(
      autoLoginAsTechnicianOnSubmit: autoLoginAsTechnicianOnSubmit,
    ),
  );
}

class TechnicianPartnerRegistrationDialog extends StatefulWidget {
  final bool autoLoginAsTechnicianOnSubmit;

  const TechnicianPartnerRegistrationDialog({
    super.key,
    this.autoLoginAsTechnicianOnSubmit = false,
  });

  @override
  State<TechnicianPartnerRegistrationDialog> createState() =>
      _TechnicianPartnerRegistrationDialogState();
}

class _TechnicianPartnerRegistrationDialogState
    extends State<TechnicianPartnerRegistrationDialog> {
  static const String _draftPrefsKey = 'profix_tech_partner_draft_v1';

  int _currentStep = 0; // 0..3
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _isSubmittedSuccess = false;
  String? _validationError;

  // Step 1: ຂໍ້ມູນສ່ວນຕົວ ແລະ ບັນຊີເຂົ້າສູ່ລະບົບ
  final _nameCtrl =
      TextEditingController(text: 'ແຈັກຊ່າງຈອດໂຄງສ້າງ ແລະ ອາຄານ');
  final _phoneCtrl = TextEditingController(text: '020 58431562');
  final _emailCtrl = TextEditingController(text: 'mrsoukphac@gmail.com');
  final _passwordCtrl = TextEditingController(text: '123456');
  String? _avatarUrl = AvatarPresets.presets.first['url'];

  // Step 2: ຄວາມຊຳນານ ແລະ ປະສົບການ
  String _selectedCategoryId = 'cat_weld';
  final _expYearsCtrl = TextEditingController(text: '6');
  final _specialtiesCtrl = TextEditingController(
    text:
        'ຈອດໂຄງສ້າງເຫຼັກ-ອາຄານ, ຕິດຕັ້ງຫຼັງຄາ, ເຈາະ-ປັກສະກູ, ສ້ອມແປງປະຕູຮົ້ວ ແລະ ຕໍ່ເຕີມບ້ານຄົບວົງຈອນ',
  );
  final List<String> _selectedSkills = [
    'ຈອດໂຄງສ້າງເຫຼັກ & ອາຄານ',
    'ສ້ອມແປງບ້ານ / ເຈາະ-ປັກສະກູ',
    'ຕິດຕັ້ງອຸປະກອນພາຍໃນບ້ານ',
    'ປະເມີນໜ້າວຽກມາດຕະຖານ',
  ];
  final _newSkillCtrl = TextEditingController();
  bool _hasPortfolioPhotos = true;
  bool _hasSkillCertificate = true;

  // Step 3: ພື້ນທີ່, ເວລາ & ລາຄາ
  String _selectedProvince = 'ນະຄອນຫຼວງວຽງຈັນ';
  String _selectedDistrict = 'ເມືອງໄຊເສດຖາ';
  final _villagesAreaCtrl = TextEditingController(
    text: 'ບ້ານໂພນສະອາດ, ບ້ານທາດຫຼວງ, ບ້ານໂພນທັນ ແລະ ເຂດໃກ້ຄຽງ (ລັດສະໝີ 15 ກມ)',
  );
  String _selectedVehicle = 'ລົດກະບະ (ບັນທຸກເຄື່ອງມືຄົບຊຸດ)';
  String _selectedSchedule = 'ທຸກມື້ (ຈັນ - ອາທິດ | 08:00 - 18:00)';
  bool _acceptEmergencyJobs = true;
  final _startingPriceCtrl = TextEditingController(text: '150000');
  final List<String> _acceptedPayments = [
    'ເງິນສົດ (ຈ່າຍໜ້າງານ)',
    'ໂອນທະນາຄານ / LAO QR (BCEL One)',
  ];
  final _sparePartsPolicyCtrl = TextEditingController(
    text:
        'ຄ່າອາໄຫຼ່ຄິດໄລ່ຕາມບິນຈິງ ແຈ້ງລາຄາລູກຄ້າກ່ອນລົງມືສ້ອມແປງທຸກຄັ້ງ ພ້ອມຮັບປະກັນວຽກ 30 ວັນ',
  );

  // Step 4: ຢືນຢັນຕົວຕົນ & ກວດສອບຂໍ້ມູນ
  String _idDocType = 'ບັດປະຈຳຕົວ (National ID Card)';
  final _idNumberCtrl = TextEditingController(text: '01-2026-889912');
  bool _hasUploadedIdDoc = true;
  bool _agreedToTerms = true;

  static const List<String> _vehicleOptions = [
    'ລົດຈັກ (ຄ່ອງຕົວ ເຂົ້າຮ່ອມສະດວກ)',
    'ລົດກະບະ (ບັນທຸກເຄື່ອງມືຄົບຊຸດ)',
    'ລົດຕູ້ບໍລິການ (ທີມງານ & ອຸປະກອນໃຫຍ່)',
  ];

  static const List<String> _scheduleOptions = [
    'ທຸກມື້ (ຈັນ - ອາທິດ | 08:00 - 18:00)',
    'ຈັນ - ເສົາ (08:30 - 17:30)',
    'ສະເພາະວັນເສົາ - ອາທິດ & ນອກໂມງລັດຖະການ',
    'ຮັບງານຕະຫຼອດ 24 ຊົ່ວໂມງ (ສຸກເສີນ)',
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedDraft();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _expYearsCtrl.dispose();
    _specialtiesCtrl.dispose();
    _newSkillCtrl.dispose();
    _villagesAreaCtrl.dispose();
    _startingPriceCtrl.dispose();
    _sparePartsPolicyCtrl.dispose();
    _idNumberCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSavedDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_draftPrefsKey);
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _nameCtrl.text = (map['name'] ?? _nameCtrl.text).toString();
        _phoneCtrl.text = (map['phone'] ?? _phoneCtrl.text).toString();
        _emailCtrl.text = (map['email'] ?? _emailCtrl.text).toString();
        _selectedCategoryId =
            (map['category_id'] ?? _selectedCategoryId).toString();
        _expYearsCtrl.text =
            (map['exp_years'] ?? _expYearsCtrl.text).toString();
        _specialtiesCtrl.text =
            (map['specialties'] ?? _specialtiesCtrl.text).toString();
        _selectedProvince =
            (map['province'] ?? _selectedProvince).toString();
        _selectedDistrict =
            (map['district'] ?? _selectedDistrict).toString();
        _villagesAreaCtrl.text =
            (map['villages_area'] ?? _villagesAreaCtrl.text).toString();
        _startingPriceCtrl.text =
            (map['starting_price'] ?? _startingPriceCtrl.text).toString();
      });
    } catch (_) {}
  }

  Future<void> _saveDraft({bool showMessage = true}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'category_id': _selectedCategoryId,
        'exp_years': _expYearsCtrl.text.trim(),
        'specialties': _specialtiesCtrl.text.trim(),
        'province': _selectedProvince,
        'district': _selectedDistrict,
        'villages_area': _villagesAreaCtrl.text.trim(),
        'starting_price': _startingPriceCtrl.text.trim(),
      };
      await prefs.setString(_draftPrefsKey, jsonEncode(payload));
      if (showMessage && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ບັນທຶກແບບຮ່າງ (Save Draft) ສຳເລັດແລ້ວ!'),
            backgroundColor: AppTheme.primaryColor,
          ),
        );
      }
    } catch (_) {}
  }

  bool _validateCurrentStep() {
    setState(() => _validationError = null);

    if (_currentStep == 0) {
      if (_nameCtrl.text.trim().isEmpty) {
        setState(() =>
            _validationError = 'ກະລຸນາປ້ອນ ຊື່ ແລະ ນາມສະກຸນ (ຫຼື ຊື່ຮ້ານ / ຊື່ຊ່າງ) *');
        return false;
      }
      if (_phoneCtrl.text.trim().length < 6) {
        setState(
            () => _validationError = 'ກະລຸນາປ້ອນ ເບີໂທລະສັບ ໃຫ້ຖືກຕ້ອງ *');
        return false;
      }
      if (_emailCtrl.text.trim().isEmpty ||
          !_emailCtrl.text.contains('@')) {
        setState(() =>
            _validationError = 'ກະລຸນາປ້ອນ ອີເມວ ສຳລັບເຂົ້າລະບົບ ໃຫ້ຖືກຕ້ອງ *');
        return false;
      }
    } else if (_currentStep == 1) {
      if (_specialtiesCtrl.text.trim().isEmpty) {
        setState(() => _validationError =
            'ກະລຸນາລະບຸລາຍລະອຽດຄວາມຊຳນານພິເສດ ເພື່ອໃຫ້ລູກຄ້າຕັດສິນໃຈຈອງງ່າຍຂຶ້ນ');
        return false;
      }
    } else if (_currentStep == 2) {
      final price = int.tryParse(
              _startingPriceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0;
      if (price <= 0) {
        setState(() => _validationError =
            'ກະລຸນາລະບຸຄ່າກວດເຊັກເບື້ອງຕົ້ນ / ລາຄາເລີ່ມຕົ້ນ (ກີບ)');
        return false;
      }
    } else if (_currentStep == 3) {
      if (!_agreedToTerms) {
        setState(() => _validationError =
            'ກະລຸນາຕິກຍອມຮັບເງື່ອນໄຂການໃຫ້ບໍລິການ ແລະ ມາດຕະຖານຄວາມປອດໄພກ່ອນສົ່ງໃບສະໝັກ');
        return false;
      }
    }

    return true;
  }

  void _nextStep() {
    if (!_validateCurrentStep()) return;
    _saveDraft(showMessage: false);
    if (_currentStep < 3) {
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    setState(() {
      _validationError = null;
      if (_currentStep > 0) _currentStep--;
    });
  }

  Future<void> _submitApplication() async {
    if (!_validateCurrentStep()) return;

    setState(() => _isSubmitting = true);
    final techProvider = context.read<TechnicianProvider>();
    final authProvider = context.read<AuthProvider>();

    final category = techProvider.categories.firstWhere(
      (c) => c.id == _selectedCategoryId,
      orElse: () => techProvider.categories.first,
    );

    final fullBio = [
      _specialtiesCtrl.text.trim(),
      'ພາຫະນະ: $_selectedVehicle',
      'ເວລາຮັບງານ: $_selectedSchedule${_acceptEmergencyJobs ? " (ຮັບງານດ່ວນ/ສຸກເສີນ)" : ""}',
      'ເງື່ອນໄຂອາໄຫຼ່: ${_sparePartsPolicyCtrl.text.trim()}',
    ].join(' • ');

    final createdTech = await techProvider.registerTechnician(
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      categoryId: category.id,
      categoryNameLao: category.nameLao,
      skills: _selectedSkills.isEmpty
          ? [category.nameLao, 'ສ້ອມແປງມາດຕະຖານ']
          : _selectedSkills,
      startingPriceKip: int.tryParse(
              _startingPriceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
          150000,
      district: _selectedDistrict,
      province: _selectedProvince,
      bioLao: fullBio,
      experienceYears: int.tryParse(_expYearsCtrl.text.trim()) ?? 5,
    );

    if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      await techProvider.updateTechnicianAvatar(
        technicianId: createdTech.id,
        avatarUrl: _avatarUrl,
      );
    }

    // Clear saved draft after successful submission
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_draftPrefsKey);
    } catch (_) {}

    if (widget.autoLoginAsTechnicianOnSubmit) {
      final effectivePassword = _passwordCtrl.text.trim().isEmpty
          ? 'Profix@2026'
          : _passwordCtrl.text.trim();
      await authProvider.register(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        password: effectivePassword,
        role: UserRole.technician,
        address: '$_selectedDistrict, $_selectedProvince',
      );
    }

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _isSubmittedSuccess = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final techProvider = context.watch<TechnicianProvider>();

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740, maxHeight: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // =================================================================
            // 1. DARK NAVY HEADER BANNER + 4-STEP HORIZONTAL STEPPER
            // =================================================================
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF053B62),
                    Color(0xFF072A47),
                    Color(0xFF061E33),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 20, 20, 18),
              child: Column(
                children: [
                  // Top Row: Amber Wrench Square + Title Block + Close Button
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Bright Amber/Yellow Rounded Square Wrench Badge (#FFB800)
                      Container(
                        width: 56,
                        height: 56,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB800),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFB800)
                                  .withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.build_outlined,
                          color: Color(0xFF0F172A),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Pill Badge + Title + Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0284C7)
                                    .withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF38BDF8)
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    color: Color(0xFFFFD166),
                                    size: 13,
                                  ),
                                  SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      'ລົງທະບຽນຊ່າງມືອາຊີບ (Technician Partner)',
                                      style: TextStyle(
                                        color: Color(0xFFBAE6FD),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'ສະໝັກເປັນຊ່າງຮ່ວມງານກັບ ProFix Laos',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              '“ຜົນງານຂຶ້ນກັບຄວາມສະຫຍັນ ແລະ ຄວາມປະທັບໃຈຂອງລູກຄ້າ” • ລົງທະບຽນຟຣີ 100%',
                              style: TextStyle(
                                color: Color(0xFFFFD166),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(
                    color: Colors.white.withValues(alpha: 0.12),
                    height: 1,
                  ),
                  const SizedBox(height: 14),

                  // 4-Step Horizontal Stepper
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StepperCircleItem(
                        stepNumber: 1,
                        label: '1. ຂໍ້ມູນສ່ວນຕົວ',
                        isActive: _currentStep == 0,
                        isCompleted: _currentStep > 0 || _isSubmittedSuccess,
                        onTap: () => setState(() => _currentStep = 0),
                      ),
                      _StepperCircleItem(
                        stepNumber: 2,
                        label: '2. ຄວາມຊຳນານ',
                        isActive: _currentStep == 1,
                        isCompleted: _currentStep > 1 || _isSubmittedSuccess,
                        onTap: () {
                          if (_currentStep > 1 || _validateCurrentStep()) {
                            setState(() => _currentStep = 1);
                          }
                        },
                      ),
                      _StepperCircleItem(
                        stepNumber: 3,
                        label: '3. ພື້ນທີ່ & ລາຄາ',
                        isActive: _currentStep == 2,
                        isCompleted: _currentStep > 2 || _isSubmittedSuccess,
                        onTap: () {
                          if (_currentStep > 2 || _validateCurrentStep()) {
                            setState(() => _currentStep = 2);
                          }
                        },
                      ),
                      _StepperCircleItem(
                        stepNumber: 4,
                        label: '4. ຢືນຢັນຕົວຕົນ',
                        isActive: _currentStep == 3,
                        isCompleted: _isSubmittedSuccess,
                        onTap: () {
                          if (_validateCurrentStep()) {
                            setState(() => _currentStep = 3);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // =================================================================
            // 2. STEP CONTENT BODY
            // =================================================================
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(26, 22, 26, 16),
                child: _isSubmittedSuccess
                    ? _buildSubmittedSuccessView()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_validationError != null) ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFFECACA),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: Color(0xFFDC2626),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _validationError!,
                                      style: const TextStyle(
                                        color: Color(0xFFDC2626),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_currentStep == 0) _buildStep1PersonalAccount(),
                          if (_currentStep == 1)
                            _buildStep2SkillsExperience(techProvider),
                          if (_currentStep == 2) _buildStep3AreaSchedulePrice(),
                          if (_currentStep == 3)
                            _buildStep4VerificationReview(techProvider),
                        ],
                      ),
              ),
            ),

            // =================================================================
            // 3. BOTTOM ACTION BAR (Save Draft, Back, Next / Submit)
            // =================================================================
            if (!_isSubmittedSuccess)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left side: Save Draft + Back Button
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_currentStep > 0) ...[
                          OutlinedButton.icon(
                            onPressed: _prevStep,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF334155),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.chevron_left_rounded,
                              size: 18,
                            ),
                            label: const Text('ກັບຄືນ'),
                          ),
                          const SizedBox(width: 8),
                        ],
                        TextButton.icon(
                          onPressed: () => _saveDraft(showMessage: true),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                          ),
                          icon: const Icon(Icons.bookmark_border_rounded,
                              size: 17),
                          label: const Text(
                            'ບັນທຶກແບບຮ່າງ',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Right side: Bright Blue "ຂັ້ນຕອນຖັດໄປ >" or "ສົ່ງໃບສະໝັກ"
                    ElevatedButton(
                      onPressed: _isSubmitting
                          ? null
                          : (_currentStep < 3 ? _nextStep : _submitApplication),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _currentStep < 3
                            ? const Color(0xFF0077C8)
                            : AppTheme.successColor,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _currentStep < 3
                                ? 'ຂັ້ນຕອນຖັດໄປ'
                                : (_isSubmitting
                                    ? 'ກຳລັງສົ່ງໃບສະໝັກ...'
                                    : 'ສົ່ງໃບສະໝັກຊ່າງ'),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            _currentStep < 3
                                ? Icons.chevron_right_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 20,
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
    );
  }

  // ===========================================================================
  // STEP 1: ຂໍ້ມູນສ່ວນຕົວ ແລະ ບັນຊີເຂົ້າສູ່ລະບົບ (Matches Reference Screenshot)
  // ===========================================================================
  Widget _buildStep1PersonalAccount() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.person_outline_rounded,
              color: Color(0xFF0077C8),
              size: 22,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'ຂັ້ນຕອນທີ 1: ຂໍ້ມູນສ່ວນຕົວ ແລະ ບັນຊີເຂົ້າສູ່ລະບົບ',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text(
          'ໃສ່ຂໍ້ມູນຕົວຈິງເພື່ອໃຫ້ລູກຄ້າ ແລະ ຜູ້ດູແລລະບົບຕິດຕໍ່ຫາທ່ານໄດ້ສະດວກ',
          style: TextStyle(
            fontSize: 12.5,
            color: Color(0xFF94A3B8),
          ),
        ),
        const Divider(height: 22),

        // Full Name / Shop Name *
        const _RequiredFieldLabel(
          label: 'ຊື່ ແລະ ນາມສະກຸນ (ຫຼື ຊື່ຮ້ານ / ຊື່ຊ່າງ)',
          isRequired: true,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _nameCtrl,
          decoration: _stepInputDecoration(
            hintText: 'ເຊັ່ນ: ແຈັກຊ່າງຈອດໂຄງສ້າງ ແລະ ອາຄານ',
          ),
        ),
        const SizedBox(height: 16),

        // Phone * & Email * Side-by-Side
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ເບີໂທລະສັບ',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: _stepInputDecoration(
                      hintText: '020 58431562',
                      prefixIcon: Icons.phone_outlined,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ອີເມວ ສຳລັບເຂົ້າລະບົບ',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _stepInputDecoration(
                      hintText: 'mrsoukphac@gmail.com',
                      prefixIcon: Icons.email_outlined,
                      fillColor: const Color(0xFFF1F5F9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Password Field with helper text
        const _RequiredFieldLabel(
          label: 'ລະຫັດຜ່ານ (Password) ສຳລັບເຂົ້າສູ່ລະບົບ',
          isRequired: false,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _passwordCtrl,
          obscureText: _obscurePassword,
          decoration: _stepInputDecoration(
            hintText: '••••••',
            suffixIcon: IconButton(
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          '* ຖ້າປະວ່າງ ລະບົບຈະສ້າງລະຫັດເລີ່ມຕົ້ນໃຫ້ທ່ານອັດຕະໂນມັດ',
          style: TextStyle(
            fontSize: 11.5,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 16),

        // Optional Profile Photo Picker so customers recognize the technician
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              UserAvatar(
                avatarUrl: _avatarUrl,
                fallbackText: _nameCtrl.text,
                radius: 26,
                onEditTap: () {
                  showAvatarPickerDialog(
                    context: context,
                    currentName: _nameCtrl.text,
                    currentAvatarUrl: _avatarUrl,
                    onAvatarSelected: (url) {
                      setState(() => _avatarUrl = url);
                    },
                  );
                },
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ຮູບໂປຣໄຟລ໌ / ຮູບໃບໜ້າຊ່າງ (ແນະນຳ)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'ຊ່ວຍໃຫ້ລູກຄ້າໝັ້ນໃຈ ແລະ ຈື່ໜ້າຊ່າງໄດ້ກ່ອນເຂົ້າເຮັດວຽກໃນບ້ານ',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  showAvatarPickerDialog(
                    context: context,
                    currentName: _nameCtrl.text,
                    currentAvatarUrl: _avatarUrl,
                    onAvatarSelected: (url) {
                      setState(() => _avatarUrl = url);
                    },
                  );
                },
                icon: const Icon(Icons.camera_alt_outlined, size: 16),
                label: const Text(
                  'ເລືອກຮູບ',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // STEP 2: ຄວາມຊຳນານ ແລະ ປະສົບການ (Skills, Categories, Experience & Portfolio)
  // ===========================================================================
  Widget _buildStep2SkillsExperience(TechnicianProvider techProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.handyman_outlined,
              color: Color(0xFF0077C8),
              size: 22,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'ຂັ້ນຕອນທີ 2: ຄວາມຊຳນານ ແລະ ປະສົບການ',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text(
          'ເລືອກສາຂາວຽກຫຼັກ ແລະ ລະບຸທັກສະ ເພື່ອໃຫ້ລູກຄ້າຄົ້ນຫາທ່ານພົບຕາມບັນຫາທີ່ຕ້ອງການສ້ອມແປງ',
          style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
        ),
        const Divider(height: 22),

        const _RequiredFieldLabel(
          label: 'ເລືອກໝວດໝູ່ສາຂາວຽກຫຼັກ (15 ສາຂາບໍລິການ)',
          isRequired: true,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: techProvider.categories.map((ServiceCategoryModel cat) {
            final isSelected = _selectedCategoryId == cat.id;
            return ChoiceChip(
              avatar: Icon(
                cat.iconData,
                size: 16,
                color: isSelected ? Colors.white : cat.color,
              ),
              label: Text(
                cat.nameLao,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                ),
              ),
              selected: isSelected,
              selectedColor: const Color(0xFF0077C8),
              showCheckmark: false,
              onSelected: (_) {
                setState(() => _selectedCategoryId = cat.id);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Years of experience & Specialties
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ຈຳນວນປີປະສົບການ (ປີ)',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _expYearsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _stepInputDecoration(
                      hintText: '6',
                      prefixIcon: Icons.workspace_premium_outlined,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ເພີ່ມທັກສະຍ່ອຍ (Skills)',
                    isRequired: false,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _newSkillCtrl,
                          decoration: _stepInputDecoration(
                            hintText: 'ເຊັ່ນ: ຕິດຕັ້ງເຄື່ອງເຮັດນ້ຳອຸ່ນ...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final val = _newSkillCtrl.text.trim();
                          if (val.isNotEmpty &&
                              !_selectedSkills.contains(val)) {
                            setState(() {
                              _selectedSkills.add(val);
                              _newSkillCtrl.clear();
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0077C8),
                        ),
                        child: const Text('ເພີ່ມ'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _selectedSkills.map((s) {
            return InputChip(
              label: Text(s, style: const TextStyle(fontSize: 12)),
              onDeleted: () => setState(() => _selectedSkills.remove(s)),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        const _RequiredFieldLabel(
          label: 'ລາຍລະອຽດຄວາມຊຳນານພິເສດ & ການຮັບປະກັນຜົນງານ',
          isRequired: true,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _specialtiesCtrl,
          maxLines: 3,
          decoration: _stepInputDecoration(
            hintText:
                'ອະທິບາຍປະສົບການ, ເຄື່ອງມືທີ່ມີ ແລະ ມາດຕະຖານຄວາມປອດໄພ...',
          ),
        ),
        const SizedBox(height: 14),

        // Portfolio / Before-After & Certificate Attachments
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => setState(
                    () => _hasPortfolioPhotos = !_hasPortfolioPhotos),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _hasPortfolioPhotos
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _hasPortfolioPhotos
                          ? AppTheme.successColor
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _hasPortfolioPhotos
                            ? Icons.check_circle_rounded
                            : Icons.photo_library_outlined,
                        color: _hasPortfolioPhotos
                            ? AppTheme.successColor
                            : const Color(0xFF0077C8),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'ຮູບຜົນງານທີ່ຜ່ານມາ (Before / After)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => setState(
                    () => _hasSkillCertificate = !_hasSkillCertificate),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _hasSkillCertificate
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _hasSkillCertificate
                          ? AppTheme.successColor
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _hasSkillCertificate
                            ? Icons.verified_rounded
                            : Icons.school_outlined,
                        color: _hasSkillCertificate
                            ? AppTheme.successColor
                            : const Color(0xFF0077C8),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'ໃບຢັ້ງຢືນສີມືແຮງງານ / ວຸດທິບັດ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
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
      ],
    );
  }

  // ===========================================================================
  // STEP 3: ພື້ນທີ່, ເວລາ & ລາຄາ (Service Area, Vehicle, Schedule & Pricing)
  // ===========================================================================
  Widget _buildStep3AreaSchedulePrice() {
    final districts = LaoLocationData.districtsFor(_selectedProvince);
    if (!districts.contains(_selectedDistrict) && districts.isNotEmpty) {
      _selectedDistrict = districts.first;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.map_outlined,
              color: Color(0xFF0077C8),
              size: 22,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'ຂັ້ນຕອນທີ 3: ພື້ນທີ່, ເວລາ & ລາຄາບໍລິການ',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text(
          'ກຳນົດເຂດເມືອງ/ບ້ານທີ່ຮັບງານ, ພາຫະນະເດີນທາງ ແລະ ລາຄາເລີ່ມຕົ້ນທີ່ໂປ່ງໃສສຳລັບລູກຄ້າ',
          style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
        ),
        const Divider(height: 22),

        // Province & District Row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ແຂວງທີ່ໃຫ້ບໍລິການ',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedProvince,
                    decoration: _stepInputDecoration(),
                    items: LaoLocationData.provinces.map((p) {
                      return DropdownMenuItem(value: p, child: Text(p));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedProvince = val;
                          final d = LaoLocationData.districtsFor(val);
                          if (d.isNotEmpty) _selectedDistrict = d.first;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ເມືອງຫຼັກທີ່ປະຈຳການ',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDistrict,
                    decoration: _stepInputDecoration(),
                    items: districts.map((d) {
                      return DropdownMenuItem(value: d, child: Text(d));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedDistrict = val);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        const _RequiredFieldLabel(
          label: 'ບ້ານ ແລະ ເຂດລັດສະໝີທີ່ຮັບເດີນທາງໄປບໍລິການ',
          isRequired: false,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _villagesAreaCtrl,
          decoration: _stepInputDecoration(
            hintText: 'ເຊັ່ນ: ທຸກບ້ານໃນເມືອງໄຊເສດຖາ ແລະ ໄຊທານີ (ລັດສະໝີ 15 ກມ)',
            prefixIcon: Icons.place_outlined,
          ),
        ),
        const SizedBox(height: 14),

        // Vehicle & Available Schedule
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ພາຫະນະເດີນທາງໄປໜ້າງານ',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedVehicle,
                    isExpanded: true,
                    decoration: _stepInputDecoration(),
                    items: _vehicleOptions.map((v) {
                      return DropdownMenuItem(
                        value: v,
                        child: Text(v, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedVehicle = val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ມື້ ແລະ ຊ່ວງເວລາສະດວກຮັບງານ',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSchedule,
                    isExpanded: true,
                    decoration: _stepInputDecoration(),
                    items: _scheduleOptions.map((s) {
                      return DropdownMenuItem(
                        value: s,
                        child: Text(s, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedSchedule = val);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Base Inspection / Starting Price & Emergency Toggle
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RequiredFieldLabel(
                    label: 'ຄ່າກວດເຊັກ / ລາຄາເລີ່ມຕົ້ນ (ກີບ)',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _startingPriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _stepInputDecoration(
                      hintText: '150000',
                      prefixIcon: Icons.payments_outlined,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'ຮັບງານດ່ວນ / ສຸກເສີນ 24 ຊມ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'ໄຟດັບ, ທໍ່ນ້ຳແຕກ, ກະແຈລ໊ອກ',
                  style: TextStyle(fontSize: 11.5),
                ),
                value: _acceptEmergencyJobs,
                onChanged: (val) =>
                    setState(() => _acceptEmergencyJobs = val),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        const _RequiredFieldLabel(
          label: 'ໝາຍເຫດເງື່ອນໄຂຄ່າອາໄຫຼ່ / ການຮັບປະກັນຫຼັງສ້ອມແປງ',
          isRequired: false,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _sparePartsPolicyCtrl,
          maxLines: 2,
          decoration: _stepInputDecoration(),
        ),
      ],
    );
  }

  // ===========================================================================
  // STEP 4: ຢືນຢັນຕົວຕົນ & ກວດສອບຂໍ້ມູນ (Identity Verification & Summary Review)
  // ===========================================================================
  Widget _buildStep4VerificationReview(TechnicianProvider techProvider) {
    final category = techProvider.categories.firstWhere(
      (c) => c.id == _selectedCategoryId,
      orElse: () => techProvider.categories.first,
    );
    final priceNum = int.tryParse(
            _startingPriceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
        150000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.verified_user_outlined,
              color: Color(0xFF0077C8),
              size: 22,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'ຂັ້ນຕອນທີ 4: ຢືນຢັນຕົວຕົນ (KYC) & ກວດສອບຂໍ້ມູນ',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text(
          'ຢືນຢັນເອກະສານຕົວຕົນເພື່ອສ້າງຄວາມໝັ້ນໃຈໃຫ້ລູກຄ້າ ແລະ ກວດສອບຂໍ້ມູນກ່ອນສົ່ງໃບສະໝັກ',
          style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
        ),
        const Divider(height: 20),

        // KYC Document Type & Number
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _idDocType,
                decoration: _stepInputDecoration(),
                items: const [
                  DropdownMenuItem(
                    value: 'ບັດປະຈຳຕົວ (National ID Card)',
                    child: Text('ບັດປະຈຳຕົວ (ID Card)'),
                  ),
                  DropdownMenuItem(
                    value: 'ປຶ້ມສຳມະໂນຄົວ (Family Book)',
                    child: Text('ປຶ້ມສຳມະໂນຄົວ'),
                  ),
                  DropdownMenuItem(
                    value: 'ໃບຂັບຂີ່ (Driver License)',
                    child: Text('ໃບຂັບຂີ່'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _idDocType = v);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _idNumberCtrl,
                decoration: _stepInputDecoration(
                  hintText: 'ເລກທີເອກະສານຢືນຢັນຕົວຕົນ',
                  prefixIcon: Icons.badge_outlined,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () =>
              setState(() => _hasUploadedIdDoc = !_hasUploadedIdDoc),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _hasUploadedIdDoc
                  ? const Color(0xFFF0FDF4)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _hasUploadedIdDoc
                    ? AppTheme.successColor
                    : const Color(0xFFCBD5E1),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _hasUploadedIdDoc
                      ? Icons.check_circle_rounded
                      : Icons.upload_file_rounded,
                  color: _hasUploadedIdDoc
                      ? AppTheme.successColor
                      : const Color(0xFF0077C8),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _hasUploadedIdDoc
                        ? 'ແນບຮູບຖ່າຍ $_idDocType ສຳເລັດແລ້ວ (ພ້ອມກວດສອບ KYC)'
                        : 'ກົດເພື່ອແນບຮູບຖ່າຍບັດປະຈຳຕົວ / ສຳມະໂນຄົວ',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Summary Review Box of Steps 1-3 with Quick "ແກ້ໄຂ" buttons
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              _ReviewSectionRow(
                stepTitle: '1. ຂໍ້ມູນສ່ວນຕົວ',
                summary:
                    '${_nameCtrl.text.trim()} • ${_phoneCtrl.text.trim()} • ${_emailCtrl.text.trim()}',
                onEdit: () => setState(() => _currentStep = 0),
              ),
              const Divider(height: 14),
              _ReviewSectionRow(
                stepTitle: '2. ຄວາມຊຳນານ',
                summary:
                    '${category.nameLao} (ປະສົບການ ${_expYearsCtrl.text} ປີ) • ${_selectedSkills.join(", ")}',
                onEdit: () => setState(() => _currentStep = 1),
              ),
              const Divider(height: 14),
              _ReviewSectionRow(
                stepTitle: '3. ພື້ນທີ່ & ລາຄາ',
                summary:
                    '$_selectedDistrict, $_selectedProvince • ເລີ່ມຕົ້ນ ${AppTheme.formatKip(priceNum)} • $_selectedVehicle',
                onEdit: () => setState(() => _currentStep = 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Terms & Safety Agreement Checkbox
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _agreedToTerms,
          activeColor: const Color(0xFF0077C8),
          onChanged: (val) =>
              setState(() => _agreedToTerms = val ?? false),
          title: const Text(
            'ຂ້າພະເຈົ້າຢືນຢັນວ່າຂໍ້ມູນຂ້າງເທິງເປັນຄວາມຈິງ ແລະ ຍອມຮັບມາດຕະຖານການບໍລິການທີ່ໂປ່ງໃສ ປອດໄພຕໍ່ລູກຄ້າ ProFix Laos',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmittedSuccessView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 36,
            backgroundColor: Color(0xFFD1FAE5),
            child: Icon(
              Icons.verified_rounded,
              color: AppTheme.successColor,
              size: 46,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'ສົ່ງໃບສະໝັກເປັນຊ່າງ ProFix Laos ສຳເລັດແລ້ວ!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppTheme.successColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ຍິນດີຕ້ອນຮັບ "${_nameCtrl.text.trim()}" ເຂົ້າສູ່ລະບົບຊ່າງມືອາຊີບ!\nຂໍ້ມູນຂອງທ່ານຖືກເພີ່ມເຂົ້າໃນລາຍຊື່ຊ່າງ ແລະ ແຜນທີ່ GPS ພ້ອມຮັບງານທັນທີ.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF475569),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0077C8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text(
              'ເລີ່ມຕົ້ນໃຊ້ງານລະບົບຊ່າງ',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _stepInputDecoration({
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
    Color? fillColor,
  }) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: fillColor ?? Colors.white,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 19, color: const Color(0xFF94A3B8))
          : null,
      suffixIcon: suffixIcon,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF0077C8), width: 1.8),
      ),
    );
  }
}

class _StepperCircleItem extends StatelessWidget {
  final int stepNumber;
  final String label;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback onTap;

  const _StepperCircleItem({
    required this.stepNumber,
    required this.label,
    required this.isActive,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color circleBg;
    final Color circleTextColor;
    final Color labelColor;

    if (isActive) {
      circleBg = const Color(0xFFFFB800);
      circleTextColor = const Color(0xFF0F172A);
      labelColor = const Color(0xFFFFD166);
    } else if (isCompleted) {
      circleBg = const Color(0xFF10B981);
      circleTextColor = Colors.white;
      labelColor = const Color(0xFFA7F3D0);
    } else {
      circleBg = const Color(0xFF0F3150);
      circleTextColor = const Color(0xFF94A3B8);
      labelColor = const Color(0xFF94A3B8);
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: circleBg,
                shape: BoxShape.circle,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color:
                              const Color(0xFFFFB800).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: isCompleted && !isActive
                  ? const Icon(Icons.check_rounded,
                      size: 18, color: Colors.white)
                  : Text(
                      '$stepNumber',
                      style: TextStyle(
                        color: circleTextColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontSize: 11.5,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequiredFieldLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const _RequiredFieldLabel({
    required this.label,
    required this.isRequired,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: AppTheme.primaryFontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Color(0xFF334155),
        ),
        children: [
          TextSpan(text: label),
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontWeight: FontWeight.w900,
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewSectionRow extends StatelessWidget {
  final String stepTitle;
  final String summary;
  final VoidCallback onEdit;

  const _ReviewSectionRow({
    required this.stepTitle,
    required this.summary,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stepTitle,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0077C8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                summary,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onEdit,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
          ),
          child: const Text(
            'ແກ້ໄຂ',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
