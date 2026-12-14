import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

/// Result returned when picking an image file from the user's phone or computer.
class PickedDevicePhoto {
  final String dataUrl;
  final String fileName;

  const PickedDevicePhoto({
    required this.dataUrl,
    required this.fileName,
  });
}

/// Native Camera / Gallery Picker on Android & iOS (via image_picker)
/// and Windows OpenFileDialog fallback on Desktop.
Future<PickedDevicePhoto?> pickDevicePhoto({
  bool preferCamera = false,
}) async {
  // 1. Android & iOS: Real native Phone Camera or Photo Gallery
  if (Platform.isAndroid || Platform.isIOS) {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: preferCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (picked == null) return null;

      final bytes = await picked.readAsBytes();
      final lower = picked.name.toLowerCase();
      final mime = lower.endsWith('.png')
          ? 'image/png'
          : lower.endsWith('.webp')
              ? 'image/webp'
              : 'image/jpeg';

      final dataUrl = 'data:$mime;base64,${base64Encode(bytes)}';
      return PickedDevicePhoto(
        dataUrl: dataUrl,
        fileName: picked.name.isEmpty ? 'camera_photo.jpg' : picked.name,
      );
    } catch (_) {
      return null;
    }
  }

  // 2. Windows Desktop fallback
  if (!Platform.isWindows) return null;

  try {
    const psScript = r'''
Add-Type -AssemblyName System.Windows.Forms
$dlg = New-Object System.Windows.Forms.OpenFileDialog
$dlg.Title = "Select Photo"
$dlg.Filter = "Image Files (*.jpg;*.jpeg;*.png;*.webp;*.gif)|*.jpg;*.jpeg;*.png;*.webp;*.gif"
if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
  Write-Output $dlg.FileName
}
''';
    final result = await Process.run(
      'powershell',
      ['-NoProfile', '-STA', '-Command', psScript],
    );

    final path = (result.stdout as String).trim();
    if (path.isEmpty) return null;

    final file = File(path);
    if (!await file.exists()) return null;

    final bytes = await file.readAsBytes();
    final lower = path.toLowerCase();
    final mime = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
            ? 'image/webp'
            : lower.endsWith('.gif')
                ? 'image/gif'
                : 'image/jpeg';

    final dataUrl = 'data:$mime;base64,${base64Encode(bytes)}';
    final fileName = path.split(Platform.pathSeparator).last;
    return PickedDevicePhoto(dataUrl: dataUrl, fileName: fileName);
  } catch (_) {
    return null;
  }
}
