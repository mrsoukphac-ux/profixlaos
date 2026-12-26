import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

/// Screen where a Technician applicant waits for Admin approval and enters
/// the 6-digit Technician Approval Code issued by Admin to enter the Technician Dashboard.
class TechnicianApprovalCodeScreen extends StatefulWidget {
  final String? applicationId;
  final String? initialIdentifier;

  const TechnicianApprovalCodeScreen({
    super.key,
    this.applicationId,
    this.initialIdentifier,
  });

  @override
  State<TechnicianApprovalCodeScreen> createState() =>
      _TechnicianApprovalCodeScreenState();
}

class _TechnicianApprovalCodeScreenState
    extends State<TechnicianApprovalCodeScreen> {
  final _codeCtrl = TextEditingController();
  final _lookupCtrl = TextEditingController();
  String? _activeAppId;
  Timer? _pollTimer;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _activeAppId = widget.applicationId;
    if (widget.initialIdentifier != null) {
      _lookupCtrl.text = widget.initialIdentifier!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshStatus(silent: true);
    });
    _pollTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _refreshStatus(silent: true),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _codeCtrl.dispose();
    _lookupCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshStatus({bool silent = false}) async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    if (!silent) setState(() => _isRefreshing = true);
    try {
      await auth.syncTechnicianApplicationsFromFirebase();
      if (_activeAppId == null && _lookupCtrl.text.trim().isNotEmpty) {
        final found =
            auth.latestApplicationForIdentifier(_lookupCtrl.text.trim());
        if (found != null && mounted) {
          setState(() => _activeAppId = found['id']?.toString());
        }
      }
    } finally {
      if (mounted && !silent) setState(() => _isRefreshing = false);
    }
  }

  Future<void> _submitCode() async {
    final appId = _activeAppId;
    if (appId == null) return;
    final code = _codeCtrl.text.trim();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ກະລຸນາປ້ອນລະຫັດສຳລັບຊ່າງ 6 ຕົວເລກ'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyTechnicianCodeAndEnter(
      appId: appId,
      enteredCode: code,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final app = _activeAppId != null
        ? auth.applicationById(_activeAppId!)
        : (_lookupCtrl.text.trim().isNotEmpty
            ? auth.latestApplicationForIdentifier(_lookupCtrl.text.trim())
            : null);

    final status = (app?['status'] ?? 'pending').toString();
    final isApproved = status == 'approved';
    final isRejected = status == 'rejected';
    final isPending = app != null && !isApproved && !isRejected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ຢືນຢັນລະຫັດເຂົ້າໜ້າຊ່າງ'),
        actions: [
          IconButton(
            tooltip: 'ກວດສອບສະຖານະລ່າສຸດ',
            onPressed: _isRefreshing ? null : () => _refreshStatus(),
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (app == null) ...[
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'ຄົ້ນຫາໃບສະໝັກເປັນຊ່າງຂອງທ່ານ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'ປ້ອນເບີໂທ ຫຼື ອີເມວ ທີ່ທ່ານໃຊ້ສະໝັກເປັນຊ່າງ ເພື່ອກວດສອບການອະນຸມັດຈາກແອັດມິນ',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _lookupCtrl,
                            decoration: const InputDecoration(
                              labelText: 'ເບີໂທ ຫຼື ອີເມວ',
                              hintText: '020 58431562',
                              prefixIcon: Icon(Icons.search_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: () => _refreshStatus(),
                            icon: const Icon(Icons.search_rounded),
                            label: const Text('ຄົ້ນຫາໃບສະໝັກ'),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Status Header Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isApproved
                            ? AppTheme.successColor.withValues(alpha: 0.08)
                            : isRejected
                                ? AppTheme.dangerColor.withValues(alpha: 0.08)
                                : AppTheme.warningColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isApproved
                              ? AppTheme.successColor.withValues(alpha: 0.35)
                              : isRejected
                                  ? AppTheme.dangerColor.withValues(alpha: 0.35)
                                  : AppTheme.warningColor
                                      .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            isApproved
                                ? Icons.verified_rounded
                                : isRejected
                                    ? Icons.cancel_rounded
                                    : Icons.hourglass_top_rounded,
                            size: 46,
                            color: isApproved
                                ? AppTheme.successColor
                                : isRejected
                                    ? AppTheme.dangerColor
                                    : AppTheme.warningColor,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isApproved
                                ? 'ແອັດມິນອະນຸມັດຮັບເປັນຊ່າງແລ້ວ!'
                                : isRejected
                                    ? 'ຄຳຂໍສະໝັກເປັນຊ່າງຖືກປະຕິເສດ'
                                    : 'ລໍຖ້າແອັດມິນກົດຮັບການສະໝັກເປັນຊ່າງ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: isApproved
                                  ? AppTheme.successColor
                                  : isRejected
                                      ? AppTheme.dangerColor
                                      : AppTheme.warningColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isApproved
                                ? 'ກະລຸນາປ້ອນລະຫັດສຳລັບຊ່າງ 6 ຕົວເລກ ທີ່ໄດ້ຮັບຈາກແອັດມິນ ເພື່ອເຂົ້າສູ່ໜ້າຊ່າງ'
                                : isRejected
                                    ? 'ກະລຸນາຕິດຕໍ່ຜູ້ດູແລລະບົບ (Admin) ສຳລັບຂໍ້ມູນເພີ່ມເຕີມ'
                                    : 'ລະບົບກຳລັງຊີ້ງຂໍ້ມູນອັດຕະໂນມັດທຸກໆ 4 ວິນາທີ. ເມື່ອແອັດມິນກົດອະນຸມັດແລ້ວ ທ່ານຈະສາມາດປ້ອນລະຫັດເຂົ້າໜ້າຊ່າງໄດ້ທັນທີ.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Applicant Info Summary
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ຂໍ້ມູນຜູ້ສະໝັກ: ${app['name'] ?? ''}',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'ເບີໂທ: ${app['phone'] ?? ''} • ໝວດໝູ່: ${app['category_name_lao'] ?? ''}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ລະຫັດໃບສະໝັກ: ${app['id'] ?? ''}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Technician Code Entry Card (active once Admin approves)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isApproved
                              ? AppTheme.primaryColor.withValues(alpha: 0.4)
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'ປ້ອນລະຫັດສຳລັບຊ່າງ (6 ຕົວເລກ)',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _codeCtrl,
                            enabled: !isPending && !isRejected,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 8,
                            ),
                            decoration: InputDecoration(
                              hintText: isPending
                                  ? 'ລໍຖ້າ Admin ອະນຸມັດ...'
                                  : '• • • • • •',
                              counterText: '',
                              prefixIcon: const Icon(Icons.key_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: (!isApproved || auth.isLoading)
                                ? null
                                : _submitCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: auth.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.login_rounded),
                            label: const Text(
                              'ຢືນຢັນລະຫັດ ແລະ ເຂົ້າໜ້າຊ່າງ',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
