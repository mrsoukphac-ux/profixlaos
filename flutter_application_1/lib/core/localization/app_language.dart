import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Supported Application Languages: Lao (ລາວ), Thai (ໄທ), English (ອັງກິດ)
enum AppLanguage {
  lo,
  th,
  en;

  String get code => name;

  String get shortLabel {
    switch (this) {
      case AppLanguage.lo:
        return 'Lao';
      case AppLanguage.th:
        return 'Thai';
      case AppLanguage.en:
        return 'Eng';
    }
  }

  String get fullLabel {
    switch (this) {
      case AppLanguage.lo:
        return 'ພາສາລາວ (Lao)';
      case AppLanguage.th:
        return 'ภาษาไทย (Thai)';
      case AppLanguage.en:
        return 'English (Eng)';
    }
  }

  static AppLanguage fromCode(String? code) {
    switch (code?.toLowerCase().trim()) {
      case 'th':
      case 'thai':
        return AppLanguage.th;
      case 'en':
      case 'eng':
        return AppLanguage.en;
      default:
        return AppLanguage.lo;
    }
  }
}

/// Crisp custom-drawn Flag Icon for Laos 🇱🇦, Thailand 🇹🇭, and English (USA/UK) 🇺🇸
class CountryFlagIcon extends StatelessWidget {
  final AppLanguage language;
  final double width;
  final double height;

  const CountryFlagIcon({
    super.key,
    required this.language,
    this.width = 22,
    this.height = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: Colors.black26, width: 0.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: _FlagPainter(language),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  final AppLanguage language;

  const _FlagPainter(this.language);

  @override
  void paint(Canvas canvas, Size size) {
    switch (language) {
      case AppLanguage.lo:
        final redPaint = Paint()..color = const Color(0xFFCE1126);
        final bluePaint = Paint()..color = const Color(0xFF002868);
        final whitePaint = Paint()..color = Colors.white;

        canvas.drawRect(
            Rect.fromLTWH(0, 0, size.width, size.height), redPaint);
        canvas.drawRect(
          Rect.fromLTWH(0, size.height * 0.25, size.width, size.height * 0.5),
          bluePaint,
        );
        canvas.drawCircle(
          Offset(size.width * 0.5, size.height * 0.5),
          size.height * 0.2,
          whitePaint,
        );
        break;

      case AppLanguage.th:
        final redPaint = Paint()..color = const Color(0xFFA51931);
        final whitePaint = Paint()..color = const Color(0xFFF4F5F8);
        final bluePaint = Paint()..color = const Color(0xFF2D2A4A);

        canvas.drawRect(
            Rect.fromLTWH(0, 0, size.width, size.height), redPaint);
        canvas.drawRect(
          Rect.fromLTWH(
              0, size.height / 6, size.width, size.height * (4 / 6)),
          whitePaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(
              0, size.height * (2 / 6), size.width, size.height * (2 / 6)),
          bluePaint,
        );
        break;

      case AppLanguage.en:
        final redPaint = Paint()..color = const Color(0xFFB22234);
        final whitePaint = Paint()..color = Colors.white;
        final bluePaint = Paint()..color = const Color(0xFF3C3B6E);

        canvas.drawRect(
            Rect.fromLTWH(0, 0, size.width, size.height), whitePaint);
        const stripes = 7;
        final stripeH = size.height / stripes;
        for (int i = 0; i < stripes; i += 2) {
          canvas.drawRect(
            Rect.fromLTWH(0, i * stripeH, size.width, stripeH),
            redPaint,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width * 0.45, size.height * 0.55),
          bluePaint,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _FlagPainter oldDelegate) =>
      oldDelegate.language != language;
}

/// Reusable Language Dropdown Selector (Flag + Lao / Thai / Eng + Chevron)
class LanguageSelectorButton extends StatelessWidget {
  final AppLanguage currentLanguage;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final bool darkBackground;

  const LanguageSelectorButton({
    super.key,
    required this.currentLanguage,
    required this.onLanguageChanged,
    this.darkBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<AppLanguage>(
      tooltip: 'ປ່ຽນພາສາ / เปลี่ยนภาษา / Change Language',
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: onLanguageChanged,
      itemBuilder: (_) => AppLanguage.values.map((lang) {
        final isSelected = lang == currentLanguage;
        return PopupMenuItem<AppLanguage>(
          value: lang,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.blue.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CountryFlagIcon(language: lang, width: 24, height: 16),
                const SizedBox(width: 10),
                Text(
                  lang.shortLabel,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                        isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  lang == AppLanguage.lo
                      ? '(ລາວ)'
                      : lang == AppLanguage.th
                          ? '(ไทย)'
                          : '(English)',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: darkBackground
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: darkBackground
                ? Colors.white.withValues(alpha: 0.3)
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CountryFlagIcon(language: currentLanguage, width: 20, height: 14),
            const SizedBox(width: 6),
            Text(
              currentLanguage.shortLabel,
              style: TextStyle(
                color: darkBackground ? Colors.white : const Color(0xFF1E293B),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 17,
              color: darkBackground ? Colors.white : const Color(0xFF1E293B),
            ),
          ],
        ),
      ),
    );
  }
}

/// Comprehensive Trilingual Translation Engine (Lao, Thai, English)
/// Translates all UI labels, categories, technician names, skills, districts, provinces, bios, currency, and statuses.
class AppStrings {
  AppStrings._();

  static String tr(
    AppLanguage lang, {
    required String lo,
    required String th,
    required String en,
  }) {
    switch (lang) {
      case AppLanguage.lo:
        return lo;
      case AppLanguage.th:
        return th;
      case AppLanguage.en:
        return en;
    }
  }

  /// Format currency in Kip according to language (`120,000 ກີບ` / `120,000 กีบ` / `120,000 LAK`)
  static String formatKip(AppLanguage lang, num amount) {
    final formatted = NumberFormat('#,###', 'en_US').format(amount);
    switch (lang) {
      case AppLanguage.lo:
        return '$formatted ກີບ';
      case AppLanguage.th:
        return '$formatted กีบ';
      case AppLanguage.en:
        return '$formatted LAK';
    }
  }

  /// Format distance (`1.8 ກມ` / `1.8 กม.` / `1.8 km`)
  static String formatKm(AppLanguage lang, num km) {
    switch (lang) {
      case AppLanguage.lo:
        return '$km ກມ';
      case AppLanguage.th:
        return '$km กม.';
      case AppLanguage.en:
        return '$km km';
    }
  }

  /// Format review count (`48 ຣີວິວ` / `48 รีวิว` / `48 reviews`)
  static String formatReviews(AppLanguage lang, int count) {
    switch (lang) {
      case AppLanguage.lo:
        return '$count ຣີວິວ';
      case AppLanguage.th:
        return '$count รีวิว';
      case AppLanguage.en:
        return '$count reviews';
    }
  }

  /// Format cumulative star count (`0 ດາວ`, `5 ດາວ` / `5 ดาว` / `5 Stars`)
  static String formatStars(AppLanguage lang, int stars) {
    switch (lang) {
      case AppLanguage.lo:
        return '$stars ດາວ';
      case AppLanguage.th:
        return '$stars ดาว';
      case AppLanguage.en:
        return stars == 1 ? '1 Star' : '$stars Stars';
    }
  }

  /// Translate User / Customer / Technician / Admin Names
  static String personName(AppLanguage lang, String rawLaoName) {
    if (lang == AppLanguage.lo) return rawLaoName;

    const Map<String, Map<String, String>> nameMap = {
      'ທ້າວ ສົມພອນ ວົງສາ': {
        'th': 'คุณ สมพร วงสา',
        'en': 'Mr. Somphone Vongsa',
      },
      'ນາງ ດາລາວັນ ສີສຸວັນ': {
        'th': 'คุณ ดาราวัน สีสุวัน',
        'en': 'Ms. Dalavan Sisouvanh',
      },
      'ຜູ້ດູແລລະບົບ ProfixLaos': {
        'th': 'ผู้ดูแลระบบ ProfixLaos',
        'en': 'ProfixLaos System Admin',
      },
      'ຊ່າງ ຄຳແພງ ໄຊຍະວົງ': {
        'th': 'ช่าง คำแพง ไซยะวง',
        'en': 'Tech Khamphaeng Xayavong',
      },
      'ຊ່າງ ວິໄລສັກ ພົມມະຈັນ': {
        'th': 'ช่าง วิไลสัก พมมะจัน',
        'en': 'Tech Vilaisack Phommachanh',
      },
      'ຊ່າງ ບຸນທະວີ ສີຫາລາດ': {
        'th': 'ช่าง บุญทวี สีหาลาด',
        'en': 'Tech Bounthavy Sihalath',
      },
      'ຊ່າງ ພູວຽງ ແກ້ວມະນີ': {
        'th': 'ช่าง พูเวียง แก้วมะนี',
        'en': 'Tech Phouvieng Keomany',
      },
      'ຊ່າງ ມະນີວັນ (ຊ່າງອະນາໄມ & ລ້າງຖັງນ້ຳ)': {
        'th': 'ช่าง มะนีวัน (ซ่อม & ล้างถังน้ำ)',
        'en': 'Tech Manivanh (Water Tank & Pipe)',
      },
      'ທີມງານ ນາງ ຈັນສຸກ ອະນາໄມບ້ານ': {
        'th': 'ทีมงาน คุณจันสุก บริการบ้าน',
        'en': 'Team Chansouk Home Service',
      },
      'ຊ່າງ ທະນູສິນ ວົງພະຈັນ': {
        'th': 'ช่าง ทะนูสิน วงพะจัน',
        'en': 'Tech Thanousin Vongphachanh',
      },
      'ຊ່າງ ແຈັກ aluminum': {
        'th': 'ช่าง แจ็ค อลูมิเนียม',
        'en': 'Tech Jack Aluminum & Glass',
      },
      'ຊ່າງ ບຸນມີ (ຊ່າງຫຼັງຄາ & ກັນຊຶມ)': {
        'th': 'ช่าง บุญมี (ช่างหลังคา & กันซึม)',
        'en': 'Tech Bounmy (Roofing & Waterproofing)',
      },
      'ຊ່າງ ທອງພັນ (ຊ່າງປູກະໂລ້ & ຫີນອ່ອນ)': {
        'th': 'ช่าง ทองพัน (ช่างปูกระเบื้อง & หินอ่อน)',
        'en': 'Tech Thongphanh (Tile & Marble)',
      },
      'ຊ່າງ ໄຊຊະນະ (ຊ່າງກ້ອງ CCTV & ໄອທີ)': {
        'th': 'ช่าง ไซชะนะ (ช่างกล้อง CCTV & ไอที)',
        'en': 'Tech Xaysana (CCTV & IT Security)',
      },
      'ຊ່າງ ສຸບິນ (ຊ່າງເຫຼັກດັດ & ຈອດເຫຼັກ)': {
        'th': 'ช่าง สุบิน (ช่างเหล็กดัด & เชื่อมเหล็ก)',
        'en': 'Tech Soubin (Welding & Steelwork)',
      },
      'ຊ່າງ ສົມຈິດ (ຊ່າງໄມ້ & ບິວອິນ)': {
        'th': 'ช่าง สมจิต (ช่างไม้ & บิวท์อิน)',
        'en': 'Tech Somchit (Carpentry & Built-in)',
      },
      'ຊ່າງ ພອນທິບ (ຊັກໂຊຟາ & ຜ້າກັ້ງ)': {
        'th': 'ช่าง พอนทิบ (ซ่อมเบาะ & โซฟา)',
        'en': 'Tech Phonethip (Sofa & Upholstery)',
      },
      'ຊ່າງ ບຸນລ້ຽງ (ຕັດຫຍ້າ & ຈັດສວນ)': {
        'th': 'ช่าง บุญเลี้ยง (ระบบน้ำสวน & รั้วบ้าน)',
        'en': 'Tech Bounliang (Garden System & Fence)',
      },
      'ຊ່າງ ວັນນະສິດ (ຊ່າງກະແຈ & Digital Lock)': {
        'th': 'ช่าง วันนะสิด (ช่างกุญแจ & Digital Lock)',
        'en': 'Tech Vannasith (Locksmith & Smart Lock)',
      },
      'ແຈັກຊ່າງຈອດໂຄງສ້າງ ແລະ ອາຄານ': {
        'th': 'แจ็คช่างเชื่อมโครงสร้าง และ อาคาร',
        'en': 'Jack Structural Welding & Building',
      },
    };

    final entry = nameMap[rawLaoName.trim()];
    if (entry != null) {
      return lang == AppLanguage.th ? entry['th']! : entry['en']!;
    }
    return rawLaoName;
  }

  /// Translate Repair Category Name by categoryId or Lao name
  static String categoryName(
    AppLanguage lang,
    String categoryIdOrLao, [
    String fallbackLao = '',
    String fallbackEn = '',
  ]) {
    if (lang == AppLanguage.lo) {
      return fallbackLao.isNotEmpty ? fallbackLao : categoryIdOrLao;
    }

    const Map<String, Map<String, String>> catMap = {
      'cat_elec': {'th': 'ช่างไฟฟ้า', 'en': 'Electrical'},
      'ຊ່າງໄຟຟ້າ': {'th': 'ช่างไฟฟ้า', 'en': 'Electrical'},
      'cat_plumb': {'th': 'ช่างประปา', 'en': 'Plumbing'},
      'ຊ່າງປະປາ': {'th': 'ช่างประปา', 'en': 'Plumbing'},
      'cat_ac': {'th': 'ช่างแอร์', 'en': 'Air Conditioning'},
      'ຊ່າງແອ': {'th': 'ช่างแอร์', 'en': 'Air Conditioning'},
      'cat_general': {'th': 'ซ่อมแซมทั่วไป', 'en': 'General Home Repair'},
      'ສ້ອມແປງທົ່ວໄປ': {'th': 'ซ่อมแซมทั่วไป', 'en': 'General Home Repair'},
      'cat_clean': {'th': 'ซ่อม & ล้างถังน้ำ', 'en': 'Water Tank & Pipe'},
      'ສ້ອມແປງ & ລ້າງຖັງນ້ຳ': {
        'th': 'ซ่อม & ล้างถังน้ำ',
        'en': 'Water Tank & Pipe'
      },
      'ອະນາໄມບ້ານ': {'th': 'บริการดูแลบ้าน', 'en': 'Home Maintenance'},
      'cat_appl': {'th': 'เครื่องใช้ไฟฟ้า', 'en': 'Home Appliances'},
      'ເຄື່ອງໃຊ້ໄຟຟ້າ': {'th': 'เครื่องใช้ไฟฟ้า', 'en': 'Home Appliances'},
      'cat_alu': {'th': 'ช่างอลูมิเนียม & กระจก', 'en': 'Aluminum & Glass'},
      'ຊ່າງອະລູມີນຽມ & ແກ້ວ': {
        'th': 'ช่างอลูมิเนียม & กระจก',
        'en': 'Aluminum & Glass'
      },
      'cat_paint': {'th': 'ช่างทาสี & ฝ้าเพดาน', 'en': 'Painting & Ceiling'},
      'ຊ່າງທາສີ & ຝ້າ': {
        'th': 'ช่างทาสี & ฝ้าเพดาน',
        'en': 'Painting & Ceiling'
      },
      'cat_carp': {
        'th': 'ช่างไม้ & เฟอร์นิเจอร์',
        'en': 'Carpentry & Furniture'
      },
      'ຊ່າງໄມ້ & ເຟີນິເຈີ': {
        'th': 'ช่างไม้ & เฟอร์นิเจอร์',
        'en': 'Carpentry & Furniture'
      },
      'cat_cctv': {'th': 'กล้องวงจรปิด CCTV', 'en': 'CCTV & Security'},
      'ກ້ອງວົງຈອນປິດ CCTV': {
        'th': 'กล้องวงจรปิด CCTV',
        'en': 'CCTV & Security'
      },
      'cat_roof': {'th': 'ช่างหลังคา & กันซึม', 'en': 'Roofing & Waterproof'},
      'ຊ່າງຫຼັງຄາ & ກັນຊຶມ': {
        'th': 'ช่างหลังคา & กันซึม',
        'en': 'Roofing & Waterproof'
      },
      'cat_weld': {
        'th': 'ช่างเชื่อมเหล็ก & สแตนเลส',
        'en': 'Welding & Metalwork'
      },
      'ຊ່າງຈອດເຫຼັກ & ສະແຕນເລດ': {
        'th': 'ช่างเชื่อมเหล็ก & สแตนเลส',
        'en': 'Welding & Metalwork'
      },
      'cat_sofa': {
        'th': 'ช่างหุ้มเบาะ & โซฟา',
        'en': 'Sofa & Upholstery Repair'
      },
      'ຊ່າງຫຸ້ມເບາະ & ໂຊຟາ': {
        'th': 'ช่างหุ้มเบาะ & โซຟา',
        'en': 'Sofa & Upholstery Repair'
      },
      'ຊັກໂຊຟາ & ຜ້າກັ້ງ': {
        'th': 'ช่างหุ้มเบาะ & โซฟา',
        'en': 'Sofa & Upholstery'
      },
      'cat_garden': {
        'th': 'ช่างระบบน้ำสวน & รั้วบ้าน',
        'en': 'Garden System & Fence'
      },
      'ຊ່າງລະບົບນ້ຳສວນ & ຮົ້ວບ້ານ': {
        'th': 'ช่างระบบน้ำสวน & รั้วบ้าน',
        'en': 'Garden System & Fence'
      },
      'ຕັດຫຍ້າ & ດູແລສວນ': {
        'th': 'ช่างระบบน้ำสวน & รั้วบ้าน',
        'en': 'Garden System & Fence'
      },
      'cat_lock': {
        'th': 'ช่างกุญแจ & ประตูล็อก',
        'en': 'Locksmith & Smart Lock'
      },
      'ຊ່າງກະແຈ & ປະຕູລ໊ອກ': {
        'th': 'ช่างกุญแจ & ประตูล็อก',
        'en': 'Locksmith & Smart Lock'
      },
    };

    final byId = catMap[categoryIdOrLao.trim()];
    if (byId != null) {
      return lang == AppLanguage.th ? byId['th']! : byId['en']!;
    }
    final byFallback = catMap[fallbackLao.trim()];
    if (byFallback != null) {
      return lang == AppLanguage.th ? byFallback['th']! : byFallback['en']!;
    }
    if (lang == AppLanguage.en && fallbackEn.isNotEmpty) return fallbackEn;
    return fallbackLao.isNotEmpty ? fallbackLao : categoryIdOrLao;
  }

  /// Translate District & Province Names
  static String locationName(AppLanguage lang, String rawLaoLocation) {
    if (lang == AppLanguage.lo) return rawLaoLocation;

    const Map<String, Map<String, String>> locMap = {
      'ທຸກແຂວງທົ່ວປະເທດ': {'th': 'ทุกแขวงทั่วประเทศ', 'en': 'All Provinces'},
      'ນະຄອນຫຼວງວຽງຈັນ': {'th': 'นครหลวงเวียงจันทน์', 'en': 'Vientiane Capital'},
      'ແຂວງວຽງຈັນ': {'th': 'แขวงเวียงจันทน์', 'en': 'Vientiane Province'},
      'ແຂວງຫຼວງພະບາງ': {'th': 'แขวงหลวงพระบาง', 'en': 'Luang Prabang'},
      'ແຂວງຈຳປາສັກ': {'th': 'แขวงจำปาสัก', 'en': 'Champasak'},
      'ແຂວງສະຫວັນນະເຂດ': {'th': 'แขวงสะหวันนะเขต', 'en': 'Savannakhet'},
      'ແຂວງຄຳມ່ວນ': {'th': 'แขวงคำม่วน', 'en': 'Khammouane'},
      'ແຂວງບໍລິຄຳໄຊ': {'th': 'แขวงบอลิคำไซ', 'en': 'Bolikhamxai'},
      'ແຂວງອຸດົມໄຊ': {'th': 'แขวงอุดมไซ', 'en': 'Oudomxay'},
      'ແຂວງຊຽງຂວາງ': {'th': 'แขวงเซียงขวาง', 'en': 'Xiangkhouang'},
      'ແຂວງໄຊຍະບູລີ': {'th': 'แขวงไซยะบูลี', 'en': 'Xayaboury'},
      'ແຂວງຫົວພັນ': {'th': 'แขวงหัวพัน', 'en': 'Houaphanh'},
      'ແຂວງຜົ້ງສາລີ': {'th': 'แขวงพงสาลี', 'en': 'Phongsaly'},
      'ແຂວງຫຼວງນ້ຳທາ': {'th': 'แขวงหลวงน้ำทา', 'en': 'Luang Namtha'},
      'ແຂວງບໍ່ແກ້ວ': {'th': 'แขวงบ่อแก้ว', 'en': 'Bokeo'},
      'ແຂວງໄຊສົມບູນ': {'th': 'แขวงไซสมบูน', 'en': 'Xaisomboun'},
      'ແຂວງສາລະວັນ': {'th': 'แขวงสาละวัน', 'en': 'Salavan'},
      'ແຂວງເຊກອງ': {'th': 'แขวงเซกอง', 'en': 'Sekong'},
      'ແຂວງອັດຕະປື': {'th': 'แขวงอัดตะปือ', 'en': 'Attapeu'},
      'ເມືອງໄຊທານີ': {'th': 'เมืองไซทานี', 'en': 'Xaythany District'},
      'ເມືອງສີສັດຕະນາກ': {
        'th': 'เมืองสีสัตตะนาก',
        'en': 'Sisattanak District'
      },
      'ເມືອງໄຊເສດຖາ': {'th': 'เมืองไซเสดถา', 'en': 'Xaysetha District'},
      'ເມືອງຈັນທະບູລີ': {'th': 'เมืองจันทะบูลี', 'en': 'Chanthabuly District'},
      'ເມືອງສີໂຄດຕະບອງ': {
        'th': 'เมืองสีโคดตะบอง',
        'en': 'Sikhottabong District'
      },
      'ເມືອງຫາດຊາຍຟອງ': {
        'th': 'เมืองหาดทรายฟอง',
        'en': 'Hadxayfong District'
      },
      'ເມືອງນາຊາຍທອງ': {'th': 'เมืองนาทรายทอง', 'en': 'Naxaythong District'},
      'ເມືອງສັງທອງ': {'th': 'เมืองสังทอง', 'en': 'Sangthong District'},
      'ເມືອງປາກງື່ມ': {'th': 'เมืองปากงึ่ม', 'en': 'Mayparkngum District'},
      'ນະຄອນປາກເຊ': {'th': 'นครปากเซ', 'en': 'Pakse City'},
      'ນະຄອນໄກສອນ ພົມວິຫານ': {
        'th': 'นครไกสอน พมวิหาน',
        'en': 'Kaysone Phomvihane City'
      },
      'ນະຄອນຫຼວງພະບາງ': {'th': 'นครหลวงพระบาง', 'en': 'Luang Prabang City'},
      'ເມືອງວັງວຽງ': {'th': 'เมืองวังเวียง', 'en': 'Vang Vieng District'},
      'ເມືອງໂພນໂຮງ': {'th': 'เมืองโพนโฮง', 'en': 'Phonhong District'},
      'ເມືອງທ່າແຂກ': {'th': 'เมืองท่าแขก', 'en': 'Thakhek District'},
      'ເມືອງປາກຊັນ': {'th': 'เมืองปากซัน', 'en': 'Pakxan District'},
      'ບ້ານໂພນສະອາດ': {'th': 'บ้านโพนสะอาด', 'en': 'Phonesa-at Village'},
      'ບ້ານດົງໂດກ': {'th': 'บ้านดงโดก', 'en': 'Dongdok Village'},
      'ບ້ານສີໄຄ': {'th': 'บ้านสีไค', 'en': 'Sikhai Village'},
      'ບ້ານໂພນທັນ': {'th': 'บ้านโพนทัน', 'en': 'Phonthan Village'},
      'ບ້ານທາດຫຼວງກາງ': {'th': 'บ้านธาตุหลวงกลาง', 'en': 'Thatluang Kang Village'},
      'ບ້ານຫັດສະດີ': {'th': 'บ้านหัดสะดี', 'en': 'Hatsady Village'},
      'ບ້ານສີຫອມ': {'th': 'บ้านสีหอม', 'en': 'Sihom Village'},
      'ບ້ານໜອງບອນ': {'th': 'บ้านหนองบอน', 'en': 'Nongbone Village'},
      'ບ້ານໂພນເຄັງ': {'th': 'บ้านโพนเค็ง', 'en': 'Phonekheng Village'},
      'ບ້ານດອນກອຍ': {'th': 'บ้านดอนกอย', 'en': 'Donkoy Village'},
      'ບ້ານສວນມອນ': {'th': 'บ้านสวนมอน', 'en': 'Suanmone Village'},
      'ບ້ານຕານມີໄຊ': {'th': 'บ้านตานมีไซ', 'en': 'Tanmixay Village'},
      'ບ້ານຄຳຮຸ່ງ': {'th': 'บ้านคำรุ่ง', 'en': 'Khamhoung Village'},
    };

    final direct = locMap[rawLaoLocation.trim()];
    if (direct != null) {
      return lang == AppLanguage.th ? direct['th']! : direct['en']!;
    }

    // Replace any matching substrings for composite addresses
    String out = rawLaoLocation;
    locMap.forEach((k, v) {
      if (out.contains(k)) {
        out = out.replaceAll(k, lang == AppLanguage.th ? v['th']! : v['en']!);
      }
    });
    if (lang == AppLanguage.th) {
      out = out.replaceAll('ບ້ານ', 'บ้าน').replaceAll('ເມືອງ', 'เมือง').replaceAll('ແຂວງ', 'แขวง');
    } else if (lang == AppLanguage.en) {
      out = out.replaceAll('ບ້ານ', 'Ban ').replaceAll('ເມືອງ', 'Muang ').replaceAll('ແຂວງ', 'Province ');
    }
    return out;
  }

  /// Translate Technician Skills
  static String skillName(AppLanguage lang, String rawLaoSkill) {
    if (lang == AppLanguage.lo) return rawLaoSkill;

    const Map<String, Map<String, String>> skillMap = {
      'ເດີນສາຍໄຟພາຍໃນບ້ານ': {
        'th': 'เดินสายไฟภายในบ้าน',
        'en': 'Home Electrical Wiring'
      },
      'ແກ້ໄຟຊ໊ອດ/ໄຟດັບ': {
        'th': 'แก้ไฟช็อต/ไฟดับ',
        'en': 'Short Circuit & Power Fix'
      },
      'ຕິດຕັ້ງຕູ້ເບຣກເກີ': {
        'th': 'ติดตั้งตู้เบรกเกอร์',
        'en': 'Breaker Panel Installation'
      },
      'ຕິດຕັ້ງພັດລົມເພດານ & ໂຄມໄຟ': {
        'th': 'ติดตั้งพัดลมเพดาน & โคมไฟ',
        'en': 'Ceiling Fan & Lighting'
      },
      'ລ້າງແອຕິດຝາ & ແອຕັ້ງພື້ນ': {
        'th': 'ล้างแอร์ติดผนัง & แอร์ตั้งพื้น',
        'en': 'Wall & Floor AC Cleaning'
      },
      'ເຕີມນ້ຳຢາແອ R32/R410': {
        'th': 'เติมน้ำยาแอร์ R32/R410',
        'en': 'R32/R410 Refrigerant Refill'
      },
      'ສ້ອມແປງແອບໍ່ເຢັນ/ນ້ຳຍ້ອຍ': {
        'th': 'ซ่อมแอร์ไม่เย็น/น้ำหยด',
        'en': 'AC Not Cooling / Leak Fix'
      },
      'ຍ້າຍ ແລະ ຕິດຕັ້ງແອໃໝ່': {
        'th': 'ย้าย และ ติดตั้งแอร์ใหม่',
        'en': 'AC Relocation & Install'
      },
      'ສ້ອມແປງທໍ່ນ້ຳປະປາແຕກ/ຮົ່ວ': {
        'th': 'ซ่อมท่อน้ำประปาแตก/รั่ว',
        'en': 'Pipe Leak & Burst Repair'
      },
      'ແກ້ທໍ່ນ້ຳຕັນ & ຊັກໂຄກຕັນ': {
        'th': 'แก้ท่อน้ำตัน & ชักโครกตัน',
        'en': 'Drain & Toilet Unclogging'
      },
      'ຕິດຕັ້ງປັ໊ມນ້ຳອັດຕະໂນມັດ': {
        'th': 'ติดตั้งปั๊มน้ำอัตโนมัติ',
        'en': 'Water Pump Installation'
      },
      'ປ່ຽນກ໊ອກນ້ຳ ແລະ ອ່າງລ້າງໜ້າ': {
        'th': 'เปลี่ยนก๊อกน้ำ & อ่างล้างหน้า',
        'en': 'Faucet & Sink Replacement'
      },
      'ທາສີພາຍໃນ ແລະ ພາຍນອກ': {
        'th': 'ทาสีภายใน และ ภายนอก',
        'en': 'Interior & Exterior Painting'
      },
      'ສ້ອມແປງຝາແຕກ & ຝ້າເພດານ': {
        'th': 'ซ่อมผนังร้าว & ฝ้าเพดาน',
        'en': 'Wall Crack & Ceiling Repair'
      },
      'ສ້ອມແປງປະຕູ, ປ່ອງຢ້ຽມ & ກະແຈ': {
        'th': 'ซ่อมประตู, หน้าต่าง & กุญแจ',
        'en': 'Door, Window & Lock Fix'
      },
      'ແກ້ໄຂຫຼັງຄາຮົ່ວຊຶມ': {
        'th': 'แก้ไขหลังคารั่วซึม',
        'en': 'Roof Leak Repair'
      },
      'ອະນາໄມບ້ານ ແລະ ຫ້ອງແຖວຄົບວົງຈອນ': {
        'th': 'ซ่อมบำรุงบ้านครบวงจร',
        'en': 'Full Home Maintenance'
      },
      'ທຳຄວາມສະອາດຫ້ອງນ້ຳ & ລ້າງຖັງນ້ຳ': {
        'th': 'ซ่อมระบบห้องน้ำ & ล้างถังน้ำ',
        'en': 'Bathroom & Water Tank Maintenance'
      },
      'ອະນາໄມບ້ານໃໝ່ຫຼັງກໍ່ສ້າງ/ຕໍ່ເຕີມ': {
        'th': 'เก็บงานบ้านใหม่หลังก่อสร้าง/ต่อเติม',
        'en': 'Post-Construction Finishing'
      },
      'ຊັກຜ້າກັ້ງ, ໂຊຟາ ແລະ ເຊັດແກ້ວ': {
        'th': 'ซ่อมรางผ้าม่าน, โซฟา & กระจก',
        'en': 'Curtain Track, Sofa & Glass'
      },
      'ສ້ອມແປງຕູ້ເຢັນບໍ່ເຢັນ': {
        'th': 'ซ่อมตู้เย็นไม่เย็น',
        'en': 'Refrigerator Repair'
      },
      'ສ້ອມແປງເຄື່ອງຊັກຜ້າ': {
        'th': 'ซ่อมเครื่องซักผ้า',
        'en': 'Washing Machine Repair'
      },
      'ຕິດຕັ້ງເຄື່ອງທຳນ້ຳອຸ່ນ': {
        'th': 'ติดตั้งเครื่องทำน้ำอุ่น',
        'en': 'Water Heater Installation'
      },
      'ກວດເຊັກແຜງວົງຈອນເຄື່ອງໃຊ້ໄຟຟ້າ': {
        'th': 'ตรวจเช็คแผงวงจรเครื่องใช้ไฟฟ้า',
        'en': 'Appliance Circuit Board Check'
      },
      'ຕິດຕັ້ງໄດນ້ຳແລ່ນທໍ່': {
        'th': 'ติดตั้งปั๊มน้ำและเดินท่อ',
        'en': 'Water Pump & Piping'
      },
      'ປະຕູ-ປ່ອງຢ້ຽມອະລູມີນຽມ': {
        'th': 'ประตู-หน้าต่างอลูมิเนียม',
        'en': 'Aluminum Doors & Windows'
      },
      'ກັ້ນຫ້ອງແກ້ວ Tempered': {
        'th': 'กั้นห้องกระจก Tempered',
        'en': 'Tempered Glass Partition'
      },
      'ສ້ອມແປງລໍ້ປະຕູເລື່ອນ': {
        'th': 'ซ่อมล้อประตูเลื่อน',
        'en': 'Sliding Door Roller Repair'
      },
      'ສ້ອມແປງຫຼັງຄາຮົ່ວຊຶມ': {
        'th': 'ซ่อมหลังคารั่วซึม',
        'en': 'Roof Leak Waterproofing'
      },
      'ທາສີກັນຊຶມດາດຟ້າ': {
        'th': 'ทาสีกันซึมดาดฟ้า',
        'en': 'Rooftop Waterproof Coating'
      },
      'ຕິດຕັ້ງຮາງນ້ຳຝົນສະແຕນເລດ': {
        'th': 'ติดตั้งรางน้ำฝนสแตนเลส',
        'en': 'Stainless Rain Gutter Install'
      },
      'ມຸງກະເບື້ອງ ແລະ ສັງກະສີ': {
        'th': 'มุงกระเบื้อง และ สังกะสี',
        'en': 'Tile & Metal Sheet Roofing'
      },
      'ປູກະໂລ້ພື້ນ ແລະ ຝາຫ້ອງນ້ຳ': {
        'th': 'ปูกระเบื้องพื้น และ ผนังห้องน้ำ',
        'en': 'Floor & Bathroom Wall Tiling'
      },
      'ປູຫີນອ່ອນ ແລະ ແກຣນິດ': {
        'th': 'ปูหินอ่อน และ แกรนิต',
        'en': 'Marble & Granite Installation'
      },
      'ທາສີບ້ານ ແລະ ອາຄານ': {
        'th': 'ทาสีบ้าน และ อาคาร',
        'en': 'House & Building Painting'
      },
      'ຕິດຕັ້ງຝ້າເພດານຍິບຊັມ': {
        'th': 'ติดตั้งฝ้าเพดานยิปซั่ม',
        'en': 'Gypsum Ceiling Installation'
      },
      'ຕິດຕັ້ງກ້ອງວົງຈອນປິດ IP/WiFi': {
        'th': 'ติดตั้งกล้องวงจรปิด IP/WiFi',
        'en': 'IP/WiFi CCTV Installation'
      },
      'ເຊັດລະບົບເບິ່ງກ້ອງຜ່ານມືຖື': {
        'th': 'เซ็ตระบบดูกล้องผ่านมือถือ',
        'en': 'Mobile Remote CCTV Setup'
      },
      'ເດີນສາຍ LAN ແລະ ຕິດຕັ້ງ WiFi Mesh': {
        'th': 'เดินสาย LAN & ติดตั้ง WiFi Mesh',
        'en': 'LAN Cabling & WiFi Mesh'
      },
      'ຕິດຕັ້ງສັນຍານກັນຂະໂມຍ': {
        'th': 'ติดตั้งสัญญาณกันขโมย',
        'en': 'Burglar Alarm Installation'
      },
      'ຈອດປະຕູຮົ້ວເຫຼັກ & ສະແຕນເລດ': {
        'th': 'เชื่อมประตูรั้วเหล็ก & สแตนเลส',
        'en': 'Steel & Stainless Gate Welding'
      },
      'ເຮັດເຫຼັກດັດປ່ອງຢ້ຽມ': {
        'th': 'ทำเหล็กดัดหน้าต่าง',
        'en': 'Window Security Grille'
      },
      'ຕໍ່ເຕີມໂຄງຫຼັງຄາເຫຼັກ': {
        'th': 'ต่อเติมโครงหลังคาเหล็ก',
        'en': 'Steel Roof Structure Extension'
      },
      'ສ້ອມແປງບານພັບປະຕູຮົ້ວ': {
        'th': 'ซ่อมบานพับประตูรั้ว',
        'en': 'Gate Hinge Repair'
      },
      'ປະກອບຕູ້ເສື້ອຜ້າ & ໂຕະເຮັດວຽກ': {
        'th': 'ประกอบตู้เสื้อผ้า & โต๊ะทำงาน',
        'en': 'Wardrobe & Desk Assembly'
      },
      'ສ້ອມແປງປະຕູໄມ້ຕິດຂັດ': {
        'th': 'ซ่อมประตูไม้ติดขัด',
        'en': 'Wooden Door Alignment Fix'
      },
      'ຕິດຕັ້ງພື້ນໄມ້ລາມິເນດ': {
        'th': 'ติดตั้งพื้นไม้ลามิเนต',
        'en': 'Laminate Flooring Install'
      },
      'ງານເຟີນິເຈີບິວອິນ': {
        'th': 'งานเฟอร์นิเจอร์บิวท์อิน',
        'en': 'Custom Built-in Furniture'
      },
      'ຊັກໂຊຟາຜ້າ ແລະ ໂຊຟາໜັງ': {
        'th': 'ซ่อมหุ้มโซฟาผ้า และ โซฟาหนัง',
        'en': 'Fabric & Leather Sofa Repair'
      },
      'ຊັກທີ່ນອນກຳຈັດໄຮຝຸ່ນ': {
        'th': 'ซ่อมสปริงที่นอน & เบาะ',
        'en': 'Mattress & Cushion Repair'
      },
      'ຊັກຜ້າກັ້ງ ແລະ ຜ້າພົມ': {
        'th': 'ติดตั้งรางผ้าม่าน & มู่ลี่',
        'en': 'Curtain Rod & Blind Install'
      },
      'ອົບໂອໂຊນຂ້າເຊື້ອໃນຫ້ອງ': {
        'th': 'ซ่อมโครงไม้โซฟาชำรุด',
        'en': 'Sofa Wooden Frame Repair'
      },
      'ຕັດຫຍ້າເດີ່ນບ້ານ & ຫ້ອງການ': {
        'th': 'ซ่อมรั้วบ้าน & ประตูสวน',
        'en': 'Fence & Garden Gate Repair'
      },
      'ຕັດແຕ່ງກິ່ງໄມ້ໃຫຍ່': {
        'th': 'ติดตั้งไฟสนาม & ไฟโซล่าเซลล์',
        'en': 'Garden & Solar Light Install'
      },
      'ປູກຫຍ້າ ແລະ ຈັດສວນນ້ອຍ': {
        'th': 'ปูตัวหนอนทางเดินในสวน',
        'en': 'Garden Walkway Paving'
      },
      'ຕິດຕັ້ງລະບົບສະປຣິງເກີຫົດນ້ຳ': {
        'th': 'ติดตั้งระบบสปริงเกอร์รดน้ำ',
        'en': 'Garden Sprinkler System'
      },
      'ເປີດປະຕູລ໊ອກສຸກເສີນ 24 ຊມ': {
        'th': 'เปิดประตูล็อกฉุกเฉิน 24 ชม.',
        'en': '24/7 Emergency Lockout Service'
      },
      'ຕິດຕັ້ງ Digital Door Lock': {
        'th': 'ติดตั้ง Digital Door Lock',
        'en': 'Digital Door Lock Installation'
      },
      'ປ່ຽນລູກບິດ ແລະ ກະແຈບ້ານ': {
        'th': 'เปลี่ยนลูกบิด และ กุญแจบ้าน',
        'en': 'Doorknob & Deadbolt Replacement'
      },
      'ສ້ອມແປງໂຊກປະຕູແກ້ວ': {
        'th': 'ซ่อมโช้คประตูกระจก',
        'en': 'Glass Door Closer Repair'
      },
    };

    final found = skillMap[rawLaoSkill.trim()];
    if (found != null) {
      return lang == AppLanguage.th ? found['th']! : found['en']!;
    }
    return rawLaoSkill;
  }

  /// Translate Technician Bio
  static String technicianBio(
    AppLanguage lang,
    String techId,
    String fallbackLaoBio,
  ) {
    if (lang == AppLanguage.lo) return fallbackLaoBio;

    if (lang == AppLanguage.th) {
      return 'ช่างซ่อมบ้านมืออาชีพ ผ่านการยืนยันตัวตน (KYC) เครื่องมือทันสมัย รับประกันคุณภาพงานซ่อมแซมและบริการถึงบ้านคุณ';
    }
    return 'Verified professional home repair technician (KYC certified). Equipped with modern tools and a 30-day workmanship warranty.';
  }

  /// Translate Booking Status Label
  static String bookingStatusLabel(AppLanguage lang, String statusApiValue) {
    switch (statusApiValue) {
      case 'pending':
        return tr(lang,
            lo: 'ລໍຖ້າຕອບຮັບ', th: 'รอช่างตอบรับ', en: 'Pending Approval');
      case 'accepted':
        return tr(lang,
            lo: 'ຮັບງານແລ້ວ', th: 'ช่างรับงานแล้ว', en: 'Accepted');
      case 'on_the_way':
        return tr(lang,
            lo: 'ກຳລັງເດີນທາງ', th: 'กำลังเดินทาง', en: 'On the Way');
      case 'in_progress':
        return tr(lang,
            lo: 'ກຳລັງດຳເນີນການ', th: 'กำลังดำเนินการซ่อม', en: 'In Progress');
      case 'completed':
        return tr(lang,
            lo: 'ສຳເລັດແລ້ວ', th: 'ซ่อมเสร็จสิ้นแล้ว', en: 'Completed');
      case 'rejected':
        return tr(lang,
            lo: 'ປະຕິເສດງານ', th: 'ปฏิเสธงาน', en: 'Rejected');
      case 'cancelled':
        return tr(lang,
            lo: 'ຍົກເລີກແລ້ວ', th: 'ยกเลิกแล้ว', en: 'Cancelled');
      default:
        return statusApiValue;
    }
  }

  /// Translate Payment Status Label
  static String paymentStatusLabel(AppLanguage lang, String paymentStatusValue) {
    if (paymentStatusValue == 'paid') {
      return tr(lang,
          lo: 'ຊຳລະເງິນແລ້ວ', th: 'ชำระเงินแล้ว', en: 'Paid');
    }
    return tr(lang,
        lo: 'ລໍຖ້າຊຳລະເງິນ', th: 'รอชำระเงิน', en: 'Unpaid');
  }

  /// Translate Payment Method Full Label
  static String paymentMethodFullLabel(AppLanguage lang, String methodValue) {
    switch (methodValue) {
      case 'bank_qr':
        return tr(
          lang,
          lo: 'ໂອນຜ່ານທະນາຄານ / LAO QR (BCEL One / LDB)',
          th: 'โอนผ่านธนาคาร / LAO QR (BCEL One / LDB)',
          en: 'Bank Transfer / LAO QR (BCEL One / LDB)',
        );
      case 'wallet':
        return tr(
          lang,
          lo: 'ກະເປົາເງິນອີເລັກໂທຣນິກ (E-Wallet / M-Money / U-Money)',
          th: 'กระเป๋าเงินอิเล็กทรอนิกส์ (E-Wallet / M-Money / U-Money)',
          en: 'Digital Wallet (E-Wallet / M-Money / U-Money)',
        );
      default:
        return tr(
          lang,
          lo: 'ເງິນສົດ (ຈ່າຍໜ້າງານຫຼັງສ້ອມແປງສຳເລັດ)',
          th: 'เงินสด (จ่ายหน้างานหลังซ่อมเสร็จ)',
          en: 'Cash on Site (Pay after service completion)',
        );
    }
  }

  /// Translate Payment Method Short Label
  static String paymentMethodShortLabel(AppLanguage lang, String methodValue) {
    switch (methodValue) {
      case 'bank_qr':
        return tr(lang,
            lo: 'ໂອນທະນາຄານ / QR', th: 'โอนธนาคาร / QR', en: 'Bank QR');
      case 'wallet':
        return tr(lang, lo: 'E-Wallet', th: 'E-Wallet', en: 'E-Wallet');
      default:
        return tr(lang, lo: 'ເງິນສົດ', th: 'เงินสด', en: 'Cash');
    }
  }

  static String roleShortLabel(AppLanguage lang, String roleValue) {
    switch (roleValue) {
      case 'technician':
        return tr(lang, lo: 'ຊ່າງ / ບໍລິການ', th: 'ช่างซ่อม', en: 'Technician');
      case 'admin':
        return tr(lang, lo: 'ຜູ້ດູແລລະບົບ', th: 'ผู้ดูแลระบบ', en: 'Admin');
      default:
        return tr(lang, lo: 'ລູກຄ້າ', th: 'ลูกค้า', en: 'Customer');
    }
  }
}
