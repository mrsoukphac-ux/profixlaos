import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/lao_address_picker.dart';
import '../../widgets/technician_partner_registration_dialog.dart';

/// Registration Screen allowing new users to register as Customer (Phone-Only, no email required) or Technician
class RegisterScreen extends StatefulWidget {
  final UserRole initialRole;

  const RegisterScreen({
    super.key,
    this.initialRole = UserRole.customer,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController =
      TextEditingController(text: 'ນະຄອນຫຼວງວຽງຈັນ');
  final _passwordController = TextEditingController();

  late UserRole _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final cleanPhone = _phoneController.text.trim();
    // For customer role, email is omitted from UI and auto-derived internally from phone
    final effectiveEmail = _selectedRole == UserRole.customer
        ? '${cleanPhone.replaceAll(RegExp(r'\s+'), '')}@phone.profixlaos.la'
        : _emailController.text.trim();

    final success = await auth.register(
      name: _nameController.text.trim(),
      email: effectiveEmail,
      phone: cleanPhone,
      password: _passwordController.text.trim(),
      role: _selectedRole,
      address: _addressController.text.trim(),
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ລົງທະບຽນ ແລະ ບັນທຶກຂໍ້ມູນສຳເລັດແລ້ວ!'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'ບໍ່ສາມາດລົງທະບຽນໄດ້ ກະລຸນາລອງໃໝ່',
          ),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isCustomer = _selectedRole == UserRole.customer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ລົງທະບຽນບັນຊີໃໝ່'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'ເລືອກປະເພດບັນຊີຜູ້ໃຊ້',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        showCheckmark: true,
                        selected: _selectedRole == UserRole.customer,
                        selectedColor:
                            AppTheme.primaryColor.withValues(alpha: 0.15),
                        label: const SizedBox(
                          width: double.infinity,
                          child: Text(
                            'ລູກຄ້າ (ຫາຊ່າງ)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        onSelected: (_) {
                          setState(() => _selectedRole = UserRole.customer);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ChoiceChip(
                        showCheckmark: true,
                        selected: _selectedRole == UserRole.technician,
                        selectedColor:
                            AppTheme.primaryColor.withValues(alpha: 0.15),
                        label: const SizedBox(
                          width: double.infinity,
                          child: Text(
                            'ຊ່າງສ້ອມແປງ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        onSelected: (_) {
                          showTechnicianPartnerRegistrationDialog(
                            context,
                            autoLoginAsTechnicianOnSubmit: true,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'ຊື່ ແລະ ນາມສະກຸນ',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'ກະລຸນາປ້ອນຊື່ ແລະ ນາມສະກຸນ'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'ເບີໂທລະສັບ (ໃຊ້ສຳລັບເຂົ້າສູ່ລະບົບ & ຮັບ OTP)',
                    hintText: '020 5555 1234',
                    prefixIcon: Icon(Icons.phone_iphone_rounded),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'ກະລຸນາປ້ອນເບີໂທລະສັບ'
                      : null,
                ),
                if (!isCustomer) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'ອີເມວຊ່າງ',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'ກະລຸນາປ້ອນອີເມວ'
                        : null,
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressController,
                  onTap: () async {
                    final picked = await showLaoAddressPickerDialog(
                      context: context,
                      currentAddress: _addressController.text,
                    );
                    if (picked != null && picked.isNotEmpty) {
                      setState(() => _addressController.text = picked);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'ທີ່ຢູ່ປັດຈຸບັນ (ບ້ານ, ເມືອງ, ແຂວງ)',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    suffixIcon: IconButton(
                      tooltip: 'ເລືອກ ແຂວງ • ເມືອງ • ບ້ານ',
                      onPressed: () async {
                        final picked = await showLaoAddressPickerDialog(
                          context: context,
                          currentAddress: _addressController.text,
                        );
                        if (picked != null && picked.isNotEmpty) {
                          setState(() => _addressController.text = picked);
                        }
                      },
                      icon: const Icon(
                        Icons.map_rounded,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'ກະລຸນາປ້ອນທີ່ຢູ່'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'ຕັ້ງລະຫັດຜ່ານ',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (val) => (val == null || val.length < 4)
                      ? 'ລະຫັດຜ່ານຕ້ອງມີຢ່າງໜ້ອຍ 4 ຕົວອັກສອນ'
                      : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: auth.isLoading ? null : _submitRegister,
                  icon: const Icon(Icons.how_to_reg_rounded),
                  label: Text(
                    auth.isLoading ? 'ກຳລັງລົງທະບຽນ...' : 'ຢືນຢັນການລົງທະບຽນ',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
