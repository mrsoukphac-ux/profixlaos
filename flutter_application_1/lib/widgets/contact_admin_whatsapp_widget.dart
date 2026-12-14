import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Platform-agnostic URL launcher helper (uses window.open on Web or shell command on Windows/Desktop)
/// We implement a pure-Dart / platform helper so no external plugin is required.
import 'whatsapp_url_opener_stub.dart'
    if (dart.library.html) 'whatsapp_url_opener_web.dart'
    if (dart.library.io) 'whatsapp_url_opener_io.dart';

/// Custom WhatsApp Logo Badge & Contact Admin Modal for ProfixLaos
/// Admin WhatsApp Number: 020 5843 1562 (International format: +856 20 5843 1562)
class ContactAdminWhatsappHelper {
  ContactAdminWhatsappHelper._();

  static const String displayPhone = '020 5843 1562';
  static const String internationalPhone = '8562058431562';
  static const String defaultGreetingLao =
      'ສະບາຍດີ ຜູ້ດູແລລະບົບ ProfixLaos, ຂ້ອຍຕ້ອງການສອບຖາມຂໍ້ມູນການບໍລິການຊ່າງ...';

  static String buildWhatsappUrl([String? customMessage]) {
    final msg = Uri.encodeComponent(customMessage ?? defaultGreetingLao);
    return 'https://wa.me/$internationalPhone?text=$msg';
  }

  static Future<void> openWhatsappDirect(
    BuildContext context, {
    String? customMessage,
  }) async {
    final url = buildWhatsappUrl(customMessage);
    final opened = await openExternalUrl(url);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ກຳລັງເປີດແຊັດ WhatsApp: $displayPhone ($url)'),
          backgroundColor: const Color(0xFF25D366),
        ),
      );
    }
  }
}

/// Custom painted WhatsApp Logo Icon (Green speech bubble + white phone receiver)
class WhatsappLogoBadge extends StatelessWidget {
  final double size;

  const WhatsappLogoBadge({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF25D366), Color(0xFF128C7E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF25D366).withValues(alpha: 0.38),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.chat_bubble_rounded,
            color: Colors.white.withValues(alpha: 0.95),
            size: size * 0.62,
          ),
          Icon(
            Icons.phone_in_talk_rounded,
            color: const Color(0xFF128C7E),
            size: size * 0.36,
          ),
        ],
      ),
    );
  }
}

/// Reusable Blue Admin Support Logo with Green WhatsApp Badge overlay (matching Image 1)
class AdminSupportLogoBadge extends StatelessWidget {
  final double size;

  const AdminSupportLogoBadge({super.key, this.size = 62});

  @override
  Widget build(BuildContext context) {
    final badgeSize = size * 0.42;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(size * 0.31),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0D47A1).withValues(alpha: 0.32),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(
            Icons.support_agent_rounded,
            color: Colors.white,
            size: size * 0.56,
          ),
        ),
        Positioned(
          right: -3,
          bottom: -3,
          child: WhatsappLogoBadge(size: badgeSize),
        ),
      ],
    );
  }
}

/// Opens the "ຕິດຕໍ່ຜູ້ດູແລລະບົບ (Contact Admin via WhatsApp)" Dialog
/// where clicking the WhatsApp button immediately jumps to WhatsApp chat 02058431562
Future<void> showContactAdminWhatsappDialog(BuildContext context) async {
  final msgCtrl = TextEditingController(
    text: ContactAdminWhatsappHelper.defaultGreetingLao,
  );

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top ProfixLaos Admin & WhatsApp Dual Logo Header
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF0D47A1).withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                  const WhatsappLogoBadge(size: 32),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'ຕິດຕໍ່ຜູ້ດູແລລະບົບ ProfixLaos',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'ສອບຖາມຂໍ້ມູນ, ແຈ້ງບັນຫາ ຫຼື ຕິດຕໍ່ແອັດມິນຜ່ານ WhatsApp 24 ຊົ່ວໂມງ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),

              // Highlighted WhatsApp Number Card (020 5843 1562)
              InkWell(
                onTap: () {
                  Navigator.of(ctx).pop();
                  ContactAdminWhatsappHelper.openWhatsappDirect(
                    context,
                    customMessage: msgCtrl.text.trim(),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF25D366).withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      const WhatsappLogoBadge(size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'WhatsApp ຜູ້ດູແລລະບົບ (Admin)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF075E54),
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              '020 5843 1562',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF128C7E),
                              ),
                            ),
                            Text(
                              kIsWeb
                                  ? 'ກົດເພື່ອເດັ້ງເຂົ້າແຊັດ WhatsApp ທັນທີ'
                                  : 'wa.me/8562058431562',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.open_in_new_rounded,
                        color: Color(0xFF128C7E),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Quick Message Input before jumping to WhatsApp
              TextField(
                controller: msgCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'ຂໍ້ຄວາມທີ່ຕ້ອງການສົ່ງຫາແອັດມິນ',
                  prefixIcon: const Icon(
                    Icons.message_outlined,
                    color: Color(0xFF128C7E),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Big Green WhatsApp Action Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final msg = msgCtrl.text.trim();
                    Navigator.of(ctx).pop();
                    ContactAdminWhatsappHelper.openWhatsappDirect(
                      context,
                      customMessage: msg.isEmpty ? null : msg,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                  icon: const WhatsappLogoBadge(size: 26),
                  label: const Text(
                    'ແຊັດ WhatsApp ຫາແອັດມິນ (020 5843 1562)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('ປິດໜ້າຕ່າງ'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
