import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'device_photo_picker_stub.dart'
    if (dart.library.html) 'device_photo_picker_web.dart'
    if (dart.library.io) 'device_photo_picker_io.dart';

/// Preset avatar gallery URLs (28 curated high-contrast avatar illustrations for Technicians, Customers & Admins)
class AvatarPresets {
  AvatarPresets._();

  static const List<Map<String, String>> presets = [
    {
      'label': 'ຊ່າງໄຟຟ້າ 1',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Khamphaeng&backgroundColor=b6e3f4',
    },
    {
      'label': 'ຊ່າງແອ 2',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Vilaisack&backgroundColor=c0aede',
    },
    {
      'label': 'ຊ່າງປະປາ 3',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Bounthavy&backgroundColor=d1d4f9',
    },
    {
      'label': 'ອະນາໄມບ້ານ 4',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Chansouk&backgroundColor=ffd5dc',
    },
    {
      'label': 'ລູກຄ້າຊາຍ 5',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Somphone&backgroundColor=ffdfbf',
    },
    {
      'label': 'ລູກຄ້າຍິງ 6',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Dalavan&backgroundColor=c0aede',
    },
    {
      'label': 'ຊ່າງທົ່ວໄປ 7',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Phouvieng&backgroundColor=b6e3f4',
    },
    {
      'label': 'ຜູ້ດູແລ 8',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=ProfixAdmin&backgroundColor=d1d4f9',
    },
    {
      'label': 'ຊ່າງເຄື່ອງໃຊ້ໄຟຟ້າ 9',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Thanousin&backgroundColor=ffdfbf',
    },
    {
      'label': 'ຊ່າງໄມ້ 10',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Souliya&backgroundColor=b6e3f4',
    },
    {
      'label': 'ຊ່າງທາສີ 11',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Somsack&backgroundColor=c0aede',
    },
    {
      'label': 'ຊ່າງກ້ອງວົງຈອນ 12',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Anousone&backgroundColor=d1d4f9',
    },
    {
      'label': 'ຊ່າງຫຼັງຄາ 13',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Bounmy&backgroundColor=ffdfbf',
    },
    {
      'label': 'ຊ່າງຝ້າເພດານ 14',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Keomany&backgroundColor=b6e3f4',
    },
    {
      'label': 'ອະນາໄມຫ້ອງການ 15',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Phonethip&backgroundColor=ffd5dc',
    },
    {
      'label': 'ອະນາໄມໂຊຟາ 16',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Manivanh&backgroundColor=c0aede',
    },
    {
      'label': 'ຊ່າງຕິດຕັ້ງປັ໊ມນ້ຳ 17',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Soudalath&backgroundColor=d1d4f9',
    },
    {
      'label': 'ຊ່າງໄຟຟ້າອາວຸໂສ 18',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Thongchanh&backgroundColor=b6e3f4',
    },
    {
      'label': 'ຊ່າງແອມືອາຊີບ 19',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Sengphet&backgroundColor=ffdfbf',
    },
    {
      'label': 'ຊ່າງປະຕູ-ກະແຈ 20',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Vannasith&backgroundColor=c0aede',
    },
    {
      'label': 'ທີມອະນາໄມຍິງ 21',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=NoyCleaning&backgroundColor=ffd5dc',
    },
    {
      'label': 'ທີມອະນາໄມຊາຍ 22',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=TuiCleaning&backgroundColor=b6e3f4',
    },
    {
      'label': 'ລູກຄ້າ 23',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Latsamy&backgroundColor=ffd5dc',
    },
    {
      'label': 'ລູກຄ້າ 24',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Xaysana&backgroundColor=d1d4f9',
    },
    {
      'label': 'ລູກຄ້າ 25',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Phetmany&backgroundColor=ffdfbf',
    },
    {
      'label': 'ລູກຄ້າ 26',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=Chanthala&backgroundColor=c0aede',
    },
    {
      'label': 'ຫົວໜ້າຊ່າງ 27',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=MasterTech&backgroundColor=b6e3f4',
    },
    {
      'label': 'ຜູ້ຈັດການລະບົບ 28',
      'url': 'https://api.dicebear.com/7.x/avataaars/png?seed=SystemManager&backgroundColor=d1d4f9',
    },
  ];
}

/// Reusable Avatar widget supporting Network URL, Base64 Data URI, or Initials/Icon fallback,
/// plus an optional camera edit button overlay.
class UserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String fallbackText;
  final IconData? fallbackIcon;
  final double radius;
  final VoidCallback? onEditTap;

  const UserAvatar({
    super.key,
    required this.avatarUrl,
    required this.fallbackText,
    this.fallbackIcon,
    this.radius = 36,
    this.onEditTap,
  });

  ImageProvider? _resolveImageProvider(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final clean = raw.trim();
    if (clean.startsWith('data:image')) {
      try {
        final commaIdx = clean.indexOf(',');
        if (commaIdx != -1) {
          final bytes = base64Decode(clean.substring(commaIdx + 1));
          return MemoryImage(bytes);
        }
      } catch (_) {
        return null;
      }
    }
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return NetworkImage(clean);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = _resolveImageProvider(avatarUrl);
    final initial = fallbackText.trim().isNotEmpty
        ? fallbackText.trim().characters.first
        : 'ຊ';

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.12),
      backgroundImage: provider,
      onBackgroundImageError: provider != null ? (_, _) {} : null,
      child: provider == null
          ? (fallbackIcon != null
              ? Icon(
                  fallbackIcon,
                  size: radius * 1.05,
                  color: AppTheme.primaryColor,
                )
              : Text(
                  initial,
                  style: TextStyle(
                    fontSize: radius * 0.78,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ))
          : null,
    );

    if (onEditTap == null) {
      return avatar;
    }

    return GestureDetector(
      onTap: onEditTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 15,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog allowing user or technician to pick from 28 preset avatars, enter an image URL, or reset photo
Future<void> showAvatarPickerDialog({
  required BuildContext context,
  required String currentName,
  required String? currentAvatarUrl,
  required ValueChanged<String?> onAvatarSelected,
}) async {
  final urlController = TextEditingController(text: currentAvatarUrl ?? '');
  String? previewUrl = currentAvatarUrl;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: const Text('ປ່ຽນຮູບໂປຣໄຟລ໌'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Live Avatar Preview
                Center(
                  child: Column(
                    children: [
                      UserAvatar(
                        avatarUrl: previewUrl,
                        fallbackText: currentName,
                        radius: 42,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 0. Upload real photo from Phone Gallery / Camera or Computer
                const Text(
                  '1. ເພີ່ມຮູບຈາກເຄື່ອງ / ກ້ອງຖ່າຍຮູບ:',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await pickDevicePhoto(
                            preferCamera: false,
                          );
                          if (picked != null) {
                            setDialogState(() {
                              previewUrl = picked.dataUrl;
                              urlController.clear();
                            });
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryColor,
                          side: BorderSide(
                            color: AppTheme.primaryColor.withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: const Icon(Icons.photo_library_rounded, size: 18),
                        label: const Text(
                          'ເລືອກຮູບຈາກເຄື່ອງ',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await pickDevicePhoto(
                            preferCamera: true,
                          );
                          if (picked != null) {
                            setDialogState(() {
                              previewUrl = picked.dataUrl;
                              urlController.clear();
                            });
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF047857),
                          side: const BorderSide(color: Color(0xFF6EE7B7)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: const Icon(Icons.camera_alt_rounded, size: 18),
                        label: const Text(
                          'ຖ່າຍຮູບໃໝ່',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  '2. ຫຼື ເລືອກຮູບໂປຣໄຟລ໌ສຳເລັດຮູບ (${AvatarPresets.presets.length} ແບບ):',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 270),
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: AvatarPresets.presets.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.85,
                    ),
                    itemBuilder: (context, index) {
                      final item = AvatarPresets.presets[index];
                      final url = item['url']!;
                      final label = item['label']!;
                      final isSelected = previewUrl == url;

                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setDialogState(() {
                            previewUrl = url;
                            urlController.text = url;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primaryColor.withValues(alpha: 0.12)
                                : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              UserAvatar(
                                avatarUrl: url,
                                fallbackText: label,
                                radius: 20,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  '3. ຫຼື ວາງລິ້ງຮູບພາບ (Image URL):',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: urlController,
                  onChanged: (val) {
                    setDialogState(() {
                      previewUrl = val.trim().isEmpty ? null : val.trim();
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'ລິ້ງຮູບພາບ (https://...)',
                    hintText: 'https://example.com/photo.jpg',
                    prefixIcon: const Icon(Icons.link_rounded),
                    suffixIcon: urlController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              setDialogState(() {
                                urlController.clear();
                                previewUrl = null;
                              });
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (previewUrl != null && previewUrl!.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                onAvatarSelected('');
                Navigator.of(ctx).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.dangerColor,
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('ລຶບຮູບ'),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ຍົກເລີກ'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              onAvatarSelected(previewUrl);
              Navigator.of(ctx).pop();
            },
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('ບັນທຶກຮູບໂປຣໄຟລ໌'),
          ),
        ],
      ),
    ),
  );
}

/// Curated gradient background themes for User Profile Cover
class CoverThemePresets {
  CoverThemePresets._();

  static const List<Map<String, dynamic>> themes = [
    {
      'id': 'theme:ocean',
      'label': 'ຟ້າ ProFix',
      'colors': [Color(0xFF06385B), Color(0xFF0D47A1), Color(0xFF1E88E5)],
    },
    {
      'id': 'theme:sunset',
      'label': 'ຕາເວັນຕົກ',
      'colors': [Color(0xFFEA580C), Color(0xFFF59E0B), Color(0xFFFBBF24)],
    },
    {
      'id': 'theme:emerald',
      'label': 'ຂຽວທຳມະຊາດ',
      'colors': [Color(0xFF065F46), Color(0xFF059669), Color(0xFF34D399)],
    },
    {
      'id': 'theme:royal',
      'label': 'ມ່ວງ VIP',
      'colors': [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFA78BFA)],
    },
    {
      'id': 'theme:rose',
      'label': 'ບົວອົບອຸ່ນ',
      'colors': [Color(0xFF9F1239), Color(0xFFE11D48), Color(0xFFFB7185)],
    },
    {
      'id': 'theme:night',
      'label': 'ດຳຫຼູຫຼາ',
      'colors': [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF475569)],
    },
  ];

  static List<Color> colorsFor(String? coverValue) {
    for (final t in themes) {
      if (t['id'] == coverValue) {
        return List<Color>.from(t['colors'] as List);
      }
    }
    return const [Color(0xFF06385B), Color(0xFF0D47A1), Color(0xFF1E88E5)];
  }
}

/// Renders a User Profile Cover/Background Banner (Base64 Photo, Network URL, or Gradient Theme)
class ProfileCoverBackground extends StatelessWidget {
  final String? coverImageUrl;
  final double height;
  final BorderRadius? borderRadius;

  const ProfileCoverBackground({
    super.key,
    required this.coverImageUrl,
    this.height = 148,
    this.borderRadius,
  });

  ImageProvider? _resolveCoverProvider(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final clean = raw.trim();
    if (clean.startsWith('theme:')) return null;
    if (clean.startsWith('data:image')) {
      try {
        final idx = clean.indexOf(',');
        if (idx != -1) {
          return MemoryImage(base64Decode(clean.substring(idx + 1)));
        }
      } catch (_) {
        return null;
      }
    }
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return NetworkImage(clean);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = _resolveCoverProvider(coverImageUrl);
    final colors = CoverThemePresets.colorsFor(coverImageUrl);

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          image: provider != null
              ? DecorationImage(
                  image: provider,
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: provider != null ? 0.12 : 0.02),
                Colors.black.withValues(alpha: provider != null ? 0.32 : 0.14),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive Cover/Background Picker Dialog:
/// Upload from Phone Gallery/Camera or Computer, Pick Gradient Theme, or Paste Image URL.
Future<void> showCoverBackgroundPickerDialog({
  required BuildContext context,
  required String? currentCoverUrl,
  required ValueChanged<String?> onCoverSelected,
}) async {
  String? previewCover = currentCoverUrl;
  final urlController = TextEditingController(
    text: (currentCoverUrl != null &&
            (currentCoverUrl.startsWith('http://') ||
                currentCoverUrl.startsWith('https://')))
        ? currentCoverUrl
        : '',
  );

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.wallpaper_rounded, color: AppTheme.primaryColor),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'ປ່ຽນຮູບພາບພື້ນຫຼັງໂປຣໄຟລ໌',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Live Cover Preview
                ProfileCoverBackground(
                  coverImageUrl: previewCover,
                  height: 120,
                  borderRadius: BorderRadius.circular(14),
                ),
                const SizedBox(height: 14),

                // 1. Upload from Gallery / Camera / Computer
                const Text(
                  '1. ເພີ່ມຮູບພາບພື້ນຫຼັງຈາກເຄື່ອງ / ກ້ອງ:',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final picked = await pickDevicePhoto(
                            preferCamera: false,
                          );
                          if (picked != null) {
                            setDialogState(() {
                              previewCover = picked.dataUrl;
                              urlController.clear();
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: const Icon(Icons.photo_library_rounded, size: 18),
                        label: const Text(
                          'ເລືອກຮູບຈາກເຄື່ອງ',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await pickDevicePhoto(
                            preferCamera: true,
                          );
                          if (picked != null) {
                            setDialogState(() {
                              previewCover = picked.dataUrl;
                              urlController.clear();
                            });
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: const Icon(Icons.camera_alt_rounded, size: 18),
                        label: const Text(
                          'ຖ່າຍຮູບພື້ນຫຼັງ',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. Preset Gradient Themes
                const Text(
                  '2. ຫຼື ເລືອກສີພື້ນຫຼັງສຳເລັດຮູບ (6 ແບບ):',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CoverThemePresets.themes.map((t) {
                    final id = t['id'] as String;
                    final label = t['label'] as String;
                    final colors = List<Color>.from(t['colors'] as List);
                    final isSelected = previewCover == id;

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setDialogState(() {
                          previewCover = id;
                          urlController.clear();
                        });
                      },
                      child: Container(
                        width: 120,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: colors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? Colors.amberAccent
                                : Colors.transparent,
                            width: isSelected ? 2.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSelected) ...[
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // 3. Optional Image URL
                const Text(
                  '3. ຫຼື ວາງລິ້ງຮູບພາບພື້ນຫຼັງ (Image URL):',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: urlController,
                  onChanged: (val) {
                    setDialogState(() {
                      previewCover = val.trim().isEmpty ? null : val.trim();
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'ລິ້ງຮູບພາບ (https://...)',
                    hintText: 'https://example.com/cover.jpg',
                    prefixIcon: const Icon(Icons.link_rounded),
                    suffixIcon: urlController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              setDialogState(() {
                                urlController.clear();
                                previewCover = null;
                              });
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (previewCover != null && previewCover!.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                onCoverSelected('');
                Navigator.of(ctx).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.dangerColor,
              ),
              icon: const Icon(Icons.restore_rounded, size: 18),
              label: const Text('ຄ່າເລີ່ມຕົ້ນ'),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ຍົກເລີກ'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              onCoverSelected(previewCover);
              Navigator.of(ctx).pop();
            },
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('ບັນທຶກພື້ນຫຼັງ'),
          ),
        ],
      ),
    ),
  );
}
