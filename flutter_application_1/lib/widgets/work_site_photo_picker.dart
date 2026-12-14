import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

import 'device_photo_picker_stub.dart'
    if (dart.library.html) 'device_photo_picker_web.dart'
    if (dart.library.io) 'device_photo_picker_io.dart';

/// Helper widget to render an attached photo thumbnail (supports Base64 Data URI from phone/device or Network URL)
class WorkSitePhotoThumbnail extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  const WorkSitePhotoThumbnail({
    super.key,
    required this.imageUrl,
    this.width = 96,
    this.height = 84,
    this.onRemove,
    this.onTap,
  });

  ImageProvider? _buildProvider(String raw) {
    final clean = raw.trim();
    if (clean.startsWith('data:image')) {
      try {
        final idx = clean.indexOf(',');
        if (idx != -1) {
          return MemoryImage(base64Decode(clean.substring(idx + 1)));
        }
      } catch (_) {}
    }
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return NetworkImage(clean);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AuthProvider>().language;
    final provider = _buildProvider(imageUrl);

    return GestureDetector(
      onTap: onTap ??
          () {
            showDialog(
              context: context,
              builder: (ctx) => Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: 540, maxHeight: 540),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppBar(
                        title: Text(
                          AppStrings.tr(
                            lang,
                            lo: 'ຮູບໜ້າງານ / ແບບທີ່ລູກຄ້າແນບ',
                            th: 'รูปหน้างาน / แบบที่ลูกค้าแนบ',
                            en: 'Attached Work-Site / Design Photo',
                          ),
                          style: const TextStyle(fontSize: 15),
                        ),
                        automaticallyImplyLeading: false,
                        actions: [
                          IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      Flexible(
                        child: provider != null
                            ? Image(
                                image: provider,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => const Padding(
                                  padding: EdgeInsets.all(32),
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    size: 56,
                                  ),
                                ),
                              )
                            : const Padding(
                                padding: EdgeInsets.all(32),
                                child: Icon(Icons.image_outlined, size: 64),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primaryColor.withValues(alpha: 0.35),
              ),
              image: provider != null
                  ? DecorationImage(
                      image: provider,
                      fit: BoxFit.cover,
                      onError: (_, _) {},
                    )
                  : null,
            ),
            child: provider == null
                ? const Center(
                    child: Icon(
                      Icons.image_outlined,
                      color: AppTheme.primaryColor,
                    ),
                  )
                : null,
          ),
          if (onRemove != null)
            Positioned(
              top: -6,
              right: -6,
              child: InkWell(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: AppTheme.dangerColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Interactive Dialog allowing customers to pick real photos directly from their
/// phone gallery, camera, or computer (no sample presets).
Future<String?> showWorkSitePhotoPickerDialog(BuildContext context) async {
  final lang = context.read<AuthProvider>().language;
  String? selectedDataUrl;
  String? selectedFileName;
  bool isPicking = false;

  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        Future<void> handlePick({required bool fromCamera}) async {
          setModalState(() => isPicking = true);
          final picked = await pickDevicePhoto(preferCamera: fromCamera);
          if (!ctx.mounted) return;
          setModalState(() {
            isPicking = false;
            if (picked != null && picked.dataUrl.isNotEmpty) {
              selectedDataUrl = picked.dataUrl;
              selectedFileName = picked.fileName;
            }
          });
        }

        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.add_a_photo_rounded,
                  color: AppTheme.primaryColor,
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
                        lo: 'ເລືອກຮູບໜ້າງານ ຫຼື ແບບຈາກໂທລະສັບ',
                        th: 'เลือกรูปหน้างาน หรือ แบบจากโทรศัพท์',
                        en: 'Upload Work-Site or Design Photo',
                      ),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ເລືອກຮູບຈິງຈາກຄັງຮູບ ຫຼື ຖ່າຍຮູບໜ້າງານ ເພື່ອໃຫ້ຊ່າງກຽມເຄື່ອງມືຖືກຕ້ອງ',
                        th: 'เลือกรูปจริงจากคลังภาพ หรือ ถ่ายรูปหน้างาน เพื่อให้ช่างเตรียมเครื่องมือถูกต้อง',
                        en: 'Choose a photo from your phone gallery or take a photo of the work site',
                      ),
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
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Preview Box or Tap-to-Select Dropzone
                  InkWell(
                    onTap: isPicking ? null : () => handlePick(fromCamera: false),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      height: 210,
                      decoration: BoxDecoration(
                        color: selectedDataUrl != null
                            ? const Color(0xFFF8FAFC)
                            : const Color(0xFFF0F7FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selectedDataUrl != null
                              ? AppTheme.successColor
                              : AppTheme.primaryColor.withValues(alpha: 0.35),
                          width: 1.6,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: isPicking
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(
                                    color: AppTheme.primaryColor,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    AppStrings.tr(
                                      lang,
                                      lo: 'ກຳລັງໂຫຼດຮູບພາບ...',
                                      th: 'กำลังโหลดรูปภาพ...',
                                      en: 'Loading photo...',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : selectedDataUrl != null
                              ? Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    WorkSitePhotoThumbnail(
                                      imageUrl: selectedDataUrl!,
                                      width: double.infinity,
                                      height: 210,
                                    ),
                                    Positioned(
                                      left: 10,
                                      bottom: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.65),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              color: Color(0xFF4ADE80),
                                              size: 16,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                selectedFileName ??
                                                    AppStrings.tr(
                                                      lang,
                                                      lo: 'ເລືອກຮູບສຳເລັດແລ້ວ',
                                                      th: 'เลือกรูปสำเร็จแล้ว',
                                                      en: 'Photo selected',
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryColor
                                            .withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.photo_library_rounded,
                                        size: 32,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      AppStrings.tr(
                                        lang,
                                        lo: 'ກົດບ່ອນນີ້ເພື່ອເລືອກຮູບຈາກໂທລະສັບ / ຄອມພິວເຕີ',
                                        th: 'กดที่นี่เพื่อเลือกรูปจากโทรศัพท์ / คอมพิวเตอร์',
                                        en: 'Tap here to choose a photo from your device',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppStrings.tr(
                                        lang,
                                        lo: 'ຮອງຮັບໄຟລ໌ JPG, PNG, WEBP ຈາກຄັງຮູບ ຫຼື ກ້ອງຖ່າຍຮູບ',
                                        th: 'รองรับไฟล์ JPG, PNG, WEBP จากคลังภาพ หรือ กล้องถ่ายรูป',
                                        en: 'Supports JPG, PNG, WEBP from Gallery or Camera',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2 Big Action Buttons: Choose from Phone Gallery & Take Photo with Camera
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isPicking
                              ? null
                              : () => handlePick(fromCamera: false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 18,
                          ),
                          label: Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ເລືອກຈາກຄັງຮູບ',
                              th: 'เลือกจากคลังภาพ',
                              en: 'Phone Gallery',
                            ),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isPicking
                              ? null
                              : () => handlePick(fromCamera: true),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryColor,
                            side: const BorderSide(
                              color: AppTheme.primaryColor,
                              width: 1.4,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                            size: 18,
                          ),
                          label: Text(
                            AppStrings.tr(
                              lang,
                              lo: 'ຖ່າຍຮູບໜ້າງານ',
                              th: 'ถ่ายรูปหน้างาน',
                              en: 'Take Photo',
                            ),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                AppStrings.tr(lang, lo: 'ຍົກເລີກ', th: 'ยกเลิก', en: 'Cancel'),
              ),
            ),
            ElevatedButton.icon(
              onPressed: (selectedDataUrl == null || selectedDataUrl!.isEmpty)
                  ? null
                  : () => Navigator.of(ctx).pop(selectedDataUrl),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: Text(
                AppStrings.tr(
                  lang,
                  lo: 'ແນບຮູບນີ້',
                  th: 'แนบรูปนี้',
                  en: 'Attach Photo',
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
