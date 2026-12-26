import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_user_guide_dialog.dart';
import 'register_screen.dart';
import 'technician_approval_code_screen.dart';

/// Login Screen:
/// - Customer role uses Phone Number ONLY (`ເບີໂທລະສັບ`, no email) + Password,
///   with "ລືມລະຫັດຜ່ານ / ເຂົ້າສູ່ລະບົບດ້ວຍເລກ OTP" (Forgot Password / SMS OTP Login).
/// - Technician role supports phone or email.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController(text: '123456');
  UserRole _selectedRole = UserRole.customer;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final savedId = context.read<AuthProvider>().lastLoginIdentifier;
    if (savedId != null && savedId.trim().isNotEmpty) {
      _identifierController.text = savedId.trim();
      _passwordController.clear();
    } else {
      _identifierController.text = '020 5555 1234';
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRoleChanged(UserRole role) {
    final savedId = context.read<AuthProvider>().lastLoginIdentifier;
    setState(() {
      _selectedRole = role;
      if (role == UserRole.technician) {
        _identifierController.text = '020 9988 7766';
      } else if (role == UserRole.admin) {
        _identifierController.text = 'admin@profixlaos.la';
      } else {
        _identifierController.text =
            (savedId != null && savedId.trim().isNotEmpty)
                ? savedId.trim()
                : '020 5555 1234';
      }
    });
  }

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      identifier: _identifierController.text.trim(),
      password: _passwordController.text.trim(),
      preferredRole: _selectedRole,
    );

    if (!success && mounted && auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    }
  }

  /// Opens the SMS OTP Verification & Instant Login / Password Reset Modal
  Future<void> _showOtpRecoveryDialog() async {
    final phoneCtrl = TextEditingController(
      text: _identifierController.text.trim().isNotEmpty
          ? _identifierController.text.trim()
          : '020 5555 1234',
    );
    final otpCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    bool otpSent = false;
    String generatedOtp = '';

    String generate6DigitOtp() {
      final rnd = Random();
      return (100000 + rnd.nextInt(900000)).toString();
    }

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.sms_outlined,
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
                      'ລືມລະຫັດຜ່ານ / ຮັບລະຫັດ OTP',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'ສົ່ງເລກ OTP 6 ຕົວເລກ ເຂົ້າເບີໂທລະສັບເພື່ອເຂົ້າສູ່ລະບົບໃໝ່',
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
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Step 1: Phone Number + Send OTP Button
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'ເບີໂທລະສັບຂອງທ່ານ',
                      hintText: '020 5555 1234',
                      prefixIcon: const Icon(
                        Icons.phone_iphone_rounded,
                        color: AppTheme.primaryColor,
                      ),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: TextButton.icon(
                          onPressed: () {
                            if (phoneCtrl.text.trim().length < 6) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('ກະລຸນາປ້ອນເບີໂທລະສັບໃຫ້ຖືກຕ້ອງ'),
                                  backgroundColor: AppTheme.dangerColor,
                                ),
                              );
                              return;
                            }
                            final code = generate6DigitOtp();
                            setModalState(() {
                              otpSent = true;
                              generatedOtp = code;
                              otpCtrl.text = code; // Auto-fill for easy demo testing
                            });
                          },
                          style: TextButton.styleFrom(
                            backgroundColor:
                                AppTheme.primaryColor.withValues(alpha: 0.12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.send_to_mobile_rounded, size: 16),
                          label: Text(
                            otpSent ? 'ສົ່ງ OTP ອີກຄັ້ງ' : 'ກົດສົ່ງເລກ OTP',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (otpSent) ...[
                    const SizedBox(height: 14),
                    // Simulated SMS Notification Banner showing the 6-digit OTP
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.successColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.mark_chat_read_rounded,
                            color: AppTheme.successColor,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ສົ່ງ SMS OTP ໄປຫາເບີ ${phoneCtrl.text.trim()} ແລ້ວ!',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.successColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'ລະຫັດ OTP ຂອງທ່ານແມ່ນ: $generatedOtp',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Step 2: Enter 6-digit OTP Code
                    TextField(
                      controller: otpCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 6,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'ປ້ອນເລກລະຫັດ OTP (6 ຕົວເລກ)',
                        counterText: '',
                        prefixIcon: Icon(
                          Icons.pin_outlined,
                          color: AppTheme.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Optional New Password
                    TextField(
                      controller: newPassCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'ຕັ້ງລະຫັດຜ່ານໃໝ່ (ຫຼື ປະວ່າງໄວ້ເພື່ອເຂົ້າລະບົບທັນທີ)',
                        prefixIcon: Icon(Icons.lock_reset_rounded),
                      ),
                    ),
                  ],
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
              onPressed: !otpSent
                  ? () {
                      final code = generate6DigitOtp();
                      setModalState(() {
                        otpSent = true;
                        generatedOtp = code;
                        otpCtrl.text = code;
                      });
                    }
                  : () async {
                      if (otpCtrl.text.trim() != generatedOtp &&
                          otpCtrl.text.trim().length < 4) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('ເລກລະຫັດ OTP ບໍ່ຖືກຕ້ອງ'),
                            backgroundColor: AppTheme.dangerColor,
                          ),
                        );
                        return;
                      }
                      final auth = context.read<AuthProvider>();
                      final ok = await auth.loginWithPhoneOtp(
                        phone: phoneCtrl.text.trim(),
                        otpCode: otpCtrl.text.trim(),
                        newPassword: newPassCtrl.text.trim(),
                        role: _selectedRole,
                      );
                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                      if (ok && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'ຢືນຢັນ OTP ສຳເລັດ! ເຂົ້າສູ່ລະບົບດ້ວຍເບີ ${phoneCtrl.text.trim()} ແລ້ວ',
                            ),
                            backgroundColor: AppTheme.successColor,
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    otpSent ? AppTheme.successColor : AppTheme.primaryColor,
              ),
              icon: Icon(
                otpSent ? Icons.verified_rounded : Icons.sms_rounded,
                size: 18,
              ),
              label: Text(
                otpSent
                    ? 'ຢືນຢັນ OTP & ເຂົ້າສູ່ລະບົບໃໝ່'
                    : 'ກົດສົ່ງເລກ OTP ເຂົ້າເບີໂທ',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isCustomer = _selectedRole == UserRole.customer;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Bar: Left User Guide Button + Right Language Switcher (Lao / Thai / Eng)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppUserGuideCornerButton(
                        initialRoleTab: isCustomer ? 0 : 1,
                      ),
                      LanguageSelectorButton(
                        currentLanguage: auth.language,
                        onLanguageChanged: (newLang) =>
                            auth.setLanguage(newLang),
                        darkBackground: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Logo & App Title
                  Center(
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primaryColor, AppTheme.primaryLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.handyman_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'ProfixLaos',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.tr(
                      auth.language,
                      lo: 'ແອັບພີເຄຊັ້ນ ProfixLaos ສຳລັບຄົ້ນຫາຊ່າງ, ຈອງການບໍລິການຊ່າງສ້ອມແປງບ້ານ',
                      th: 'แอปพลิเคชัน ProfixLaos สำหรับค้นหาช่าง, จองบริการช่างซ่อมแซมบ้าน',
                      en: 'ProfixLaos App for Finding & Booking Home Repair Technicians',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Role Selector Tabs
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _RoleChoiceButton(
                            icon: Icons.person_search_rounded,
                            label: AppStrings.tr(
                              auth.language,
                              lo: 'ຜູ້ຄົ້ນຫາຊ່າງ (ລູກຄ້າ)',
                              th: 'ผู้ค้นหาช่าง (ลูกค้า)',
                              en: 'Customer',
                            ),
                            isSelected: _selectedRole == UserRole.customer,
                            onTap: () => _onRoleChanged(UserRole.customer),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _RoleChoiceButton(
                            icon: Icons.engineering_rounded,
                            label: AppStrings.tr(
                              auth.language,
                              lo: 'ຊ່າງສ້ອມແປງ (ຊ່າງ)',
                              th: 'ช่างซ่อมแซม (ช่าง)',
                              en: 'Technician',
                            ),
                            isSelected: _selectedRole == UserRole.technician,
                            onTap: () => _onRoleChanged(UserRole.technician),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Login Card Form
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              isCustomer
                                  ? AppStrings.tr(
                                      auth.language,
                                      lo: 'ເຂົ້າສູ່ລະບົບສຳລັບລູກຄ້າ (ໃຊ້ເບີໂທລະສັບ)',
                                      th: 'เข้าสู่ระบบสำหรับลูกค้า (ใช้เบอร์โทรศัพท์)',
                                      en: 'Customer Login (Phone Number)',
                                    )
                                  : AppStrings.tr(
                                      auth.language,
                                      lo: 'ເຂົ້າສູ່ລະບົບສຳລັບຊ່າງ / ຜູ້ໃຫ້ບໍລິການ',
                                      th: 'เข้าสู่ระบบสำหรับช่าง / ผู้ให้บริการ',
                                      en: 'Technician / Provider Login',
                                    ),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _identifierController,
                              keyboardType: isCustomer
                                  ? TextInputType.phone
                                  : TextInputType.text,
                              decoration: InputDecoration(
                                labelText: isCustomer
                                    ? AppStrings.tr(
                                        auth.language,
                                        lo: 'ເບີໂທລະສັບ (ເຊັ່ນ: 020 5555 1234)',
                                        th: 'เบอร์โทรศัพท์ (เช่น: 020 5555 1234)',
                                        en: 'Phone Number (e.g., 020 5555 1234)',
                                      )
                                    : AppStrings.tr(
                                        auth.language,
                                        lo: 'ເບີໂທລະສັບ ຫຼື ອີເມວຊ່າງ',
                                        th: 'เบอร์โทรศัพท์ หรือ อีเมลช่าง',
                                        en: 'Technician Phone or Email',
                                      ),
                                hintText: isCustomer
                                    ? '020 xxxx xxxx'
                                    : '020 9988 7766',
                                prefixIcon: Icon(
                                  isCustomer
                                      ? Icons.phone_iphone_rounded
                                      : Icons.person_outline_rounded,
                                ),
                              ),
                              validator: (val) => (val == null ||
                                      val.trim().isEmpty)
                                  ? (isCustomer
                                      ? 'ກະລຸນາປ້ອນເບີໂທລະສັບຂອງທ່ານ'
                                      : 'ກະລຸນາປ້ອນເບີໂທລະສັບ ຫຼື ອີເມວ')
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: AppStrings.tr(
                                  auth.language,
                                  lo: 'ລະຫັດຜ່ານ',
                                  th: 'รหัสผ่าน',
                                  en: 'Password',
                                ),
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                              validator: (val) =>
                                  (val == null || val.trim().length < 4)
                                      ? 'ລະຫັດຜ່ານຕ້ອງມີຢ່າງໜ້ອຍ 4 ຕົວອັກສອນ'
                                      : null,
                            ),

                            // Forgot Password / Send SMS OTP Button
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: _showOtpRecoveryDialog,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppTheme.accentColor,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.sms_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  AppStrings.tr(
                                    auth.language,
                                    lo: 'ລືມລະຫັດຜ່ານ? ກົດສົ່ງເລກ OTP ເຂົ້າເບີໂທ',
                                    th: 'ลืมรหัสผ่าน? กดส่งรหัส OTP เข้าเบอร์โทร',
                                    en: 'Forgot Password? Send SMS OTP',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            if (_selectedRole == UserRole.technician)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            TechnicianApprovalCodeScreen(
                                          initialIdentifier:
                                              _identifierController.text.trim(),
                                        ),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppTheme.primaryColor,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 4,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.key_rounded,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'ສະໝັກຊ່າງແລ້ວ? ປ້ອນລະຫັດອະນຸມັດຊ່າງ',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),

                            ElevatedButton(
                              onPressed: auth.isLoading ? null : _submitLogin,
                              child: auth.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      AppStrings.tr(
                                        auth.language,
                                        lo: 'ເຂົ້າສູ່ລະບົບ',
                                        th: 'เข้าสู่ระบบ',
                                        en: 'Sign In',
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Register navigation link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          AppStrings.tr(
                            auth.language,
                            lo: 'ຍັງບໍ່ມີບັນຊີຜູ້ໃຊ້ບໍ?',
                            th: 'ยังไม่มีบัญชีผู้ใช้หรือยัง?',
                            en: "Don't have an account?",
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Flexible(
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => RegisterScreen(
                                  initialRole: _selectedRole == UserRole.admin
                                      ? UserRole.customer
                                      : _selectedRole,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            AppStrings.tr(
                              auth.language,
                              lo: 'ລົງທະບຽນໃໝ່',
                              th: 'ลงทะเบียนใหม่',
                              en: 'Register Now',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleChoiceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleChoiceButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
