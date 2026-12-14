// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;

/// Result returned when picking an image file from the user's phone or computer.
class PickedDevicePhoto {
  final String dataUrl;
  final String fileName;

  const PickedDevicePhoto({
    required this.dataUrl,
    required this.fileName,
  });
}

/// Opens LIVE Webcam/Camera capture modal when `preferCamera == true` (works on Desktop Chrome & Mobile Web!),
/// or opens the native Gallery / File Explorer when `preferCamera == false`.
Future<PickedDevicePhoto?> pickDevicePhoto({
  bool preferCamera = false,
}) async {
  if (preferCamera) {
    final camPhoto = await _captureFromLiveWebCamera();
    if (camPhoto != null) {
      return camPhoto;
    }
    // If user explicitly cancelled the webcam modal, do not open file picker.
    if (_lastCameraCancelled) {
      return null;
    }
    // Only fall back to file picker if webcam API is unavailable/blocked.
  }

  return _pickFromFileInput(preferCamera: preferCamera);
}

bool _lastCameraCancelled = false;

/// Opens a clean full-screen live camera preview modal using WebRTC `getUserMedia`.
Future<PickedDevicePhoto?> _captureFromLiveWebCamera() async {
  _lastCameraCancelled = false;
  final mediaDevices = html.window.navigator.mediaDevices;
  if (mediaDevices == null) return null;

  String facingMode = 'user';
  html.MediaStream? activeStream;

  Future<html.MediaStream?> openStream(String mode) async {
    try {
      return await mediaDevices.getUserMedia({
        'video': {
          'facingMode': mode,
          'width': {'ideal': 1280},
          'height': {'ideal': 720},
        },
        'audio': false,
      });
    } catch (_) {
      try {
        return await mediaDevices.getUserMedia({'video': true, 'audio': false});
      } catch (_) {
        return null;
      }
    }
  }

  activeStream = await openStream(facingMode);
  if (activeStream == null) {
    return null;
  }

  final completer = Completer<PickedDevicePhoto?>();

  // Build crisp native HTML overlay modal above Flutter canvas
  final overlay = html.DivElement()
    ..style.position = 'fixed'
    ..style.top = '0'
    ..style.left = '0'
    ..style.width = '100vw'
    ..style.height = '100vh'
    ..style.backgroundColor = 'rgba(15, 23, 42, 0.84)'
    ..style.zIndex = '999999'
    ..style.display = 'flex'
    ..style.alignItems = 'center'
    ..style.justifyContent = 'center'
    ..style.padding = '16px'
    ..style.boxSizing = 'border-box';

  final card = html.DivElement()
    ..style.backgroundColor = '#ffffff'
    ..style.borderRadius = '18px'
    ..style.maxWidth = '540px'
    ..style.width = '100%'
    ..style.overflow = 'hidden'
    ..style.boxShadow = '0 24px 48px rgba(0,0,0,0.35)'
    ..style.fontFamily = "'Phetsarath OT', 'Noto Sans Lao', sans-serif";

  final header = html.DivElement()
    ..style.background = 'linear-gradient(135deg, #06385B, #0D47A1)'
    ..style.color = '#ffffff'
    ..style.padding = '14px 18px'
    ..style.display = 'flex'
    ..style.alignItems = 'center'
    ..style.justifyContent = 'space-between';

  final title = html.SpanElement()
    ..text = '📷 ຖ່າຍຮູບຈາກກ້ອງ (Live Camera)'
    ..style.fontWeight = '700'
    ..style.fontSize = '15px';

  final closeBtn = html.ButtonElement()
    ..text = '✕'
    ..style.background = 'rgba(255,255,255,0.2)'
    ..style.color = '#ffffff'
    ..style.border = 'none'
    ..style.borderRadius = '50%'
    ..style.width = '30px'
    ..style.height = '30px'
    ..style.cursor = 'pointer'
    ..style.fontSize = '14px'
    ..style.fontWeight = '700';

  header.children.addAll([title, closeBtn]);

  final videoWrap = html.DivElement()
    ..style.backgroundColor = '#000000'
    ..style.width = '100%'
    ..style.aspectRatio = '4 / 3'
    ..style.display = 'flex'
    ..style.alignItems = 'center'
    ..style.justifyContent = 'center'
    ..style.overflow = 'hidden';

  final video = html.VideoElement()
    ..autoplay = true
    ..muted = true
    ..setAttribute('playsinline', 'true')
    ..srcObject = activeStream
    ..style.width = '100%'
    ..style.height = '100%'
    ..style.objectFit = 'cover'
    ..style.transform = 'scaleX(-1)';

  videoWrap.children.add(video);

  final footer = html.DivElement()
    ..style.padding = '14px 18px'
    ..style.display = 'flex'
    ..style.gap = '10px'
    ..style.justifyContent = 'center'
    ..style.flexWrap = 'wrap'
    ..style.backgroundColor = '#F8FAFC';

  final switchBtn = html.ButtonElement()
    ..text = '🔄 ສະຫຼັບກ້ອງ'
    ..style.padding = '10px 16px'
    ..style.borderRadius = '10px'
    ..style.border = '1px solid #CBD5E1'
    ..style.backgroundColor = '#ffffff'
    ..style.color = '#0F172A'
    ..style.fontWeight = '700'
    ..style.fontSize = '13px'
    ..style.cursor = 'pointer';

  final captureBtn = html.ButtonElement()
    ..text = '📸 ກົດຖ່າຍຮູບ'
    ..style.padding = '10px 24px'
    ..style.borderRadius = '10px'
    ..style.border = 'none'
    ..style.backgroundColor = '#059669'
    ..style.color = '#ffffff'
    ..style.fontWeight = '800'
    ..style.fontSize = '14px'
    ..style.cursor = 'pointer';

  final cancelBtn = html.ButtonElement()
    ..text = 'ຍົກເລີກ'
    ..style.padding = '10px 16px'
    ..style.borderRadius = '10px'
    ..style.border = '1px solid #FECACA'
    ..style.backgroundColor = '#FEF2F2'
    ..style.color = '#DC2626'
    ..style.fontWeight = '700'
    ..style.fontSize = '13px'
    ..style.cursor = 'pointer';

  footer.children.addAll([switchBtn, captureBtn, cancelBtn]);
  card.children.addAll([header, videoWrap, footer]);
  overlay.children.add(card);
  html.document.body?.append(overlay);

  void stopTracks() {
    final tracks = activeStream?.getTracks() ?? [];
    for (final t in tracks) {
      t.stop();
    }
    activeStream = null;
  }

  void closeModal(PickedDevicePhoto? result, {bool cancelled = false}) {
    _lastCameraCancelled = cancelled;
    stopTracks();
    overlay.remove();
    if (!completer.isCompleted) {
      completer.complete(result);
    }
  }

  closeBtn.onClick.listen((_) => closeModal(null, cancelled: true));
  cancelBtn.onClick.listen((_) => closeModal(null, cancelled: true));

  switchBtn.onClick.listen((_) async {
    facingMode = facingMode == 'user' ? 'environment' : 'user';
    stopTracks();
    activeStream = await openStream(facingMode);
    if (activeStream != null) {
      video.srcObject = activeStream;
      video.style.transform = facingMode == 'user' ? 'scaleX(-1)' : 'none';
    }
  });

  captureBtn.onClick.listen((_) {
    final vw = video.videoWidth > 0 ? video.videoWidth : 960;
    final vh = video.videoHeight > 0 ? video.videoHeight : 720;
    const maxDim = 1024;
    double targetW = vw.toDouble();
    double targetH = vh.toDouble();
    if (vw > maxDim || vh > maxDim) {
      if (vw >= vh) {
        targetW = maxDim.toDouble();
        targetH = vh * (maxDim / vw);
      } else {
        targetH = maxDim.toDouble();
        targetW = vw * (maxDim / vh);
      }
    }

    final canvas = html.CanvasElement(
      width: targetW.round(),
      height: targetH.round(),
    );
    final ctx = canvas.context2D;
    if (facingMode == 'user') {
      ctx.translate(targetW, 0);
      ctx.scale(-1, 1);
    }
    ctx.drawImageScaled(video, 0, 0, targetW, targetH);
    final dataUrl = canvas.toDataUrl('image/jpeg', 0.85);
    final ts = DateTime.now().millisecondsSinceEpoch;
    closeModal(
      PickedDevicePhoto(
        dataUrl: dataUrl,
        fileName: 'camera_$ts.jpg',
      ),
    );
  });

  return completer.future;
}

Future<PickedDevicePhoto?> _pickFromFileInput({
  bool preferCamera = false,
}) async {
  final completer = Completer<PickedDevicePhoto?>();

  final input = html.FileUploadInputElement()
    ..accept = 'image/*'
    ..multiple = false;

  if (preferCamera) {
    input.setAttribute('capture', 'environment');
  }

  StreamSubscription<html.Event>? focusSub;

  void finish(PickedDevicePhoto? result) {
    focusSub?.cancel();
    focusSub = null;
    if (!completer.isCompleted) {
      completer.complete(result);
    }
  }

  input.addEventListener('cancel', (_) => finish(null));

  focusSub = html.window.onFocus.listen((_) {
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!completer.isCompleted &&
          (input.files == null || input.files!.isEmpty)) {
        finish(null);
      }
    });
  });

  input.onChange.listen((_) async {
    final files = input.files;
    if (files == null || files.isEmpty) {
      finish(null);
      return;
    }

    final file = files.first;
    final reader = html.FileReader();

    reader.onLoadEnd.listen((_) async {
      final rawResult = reader.result?.toString();
      if (rawResult == null || rawResult.isEmpty) {
        finish(null);
        return;
      }

      final optimized = await _compressDataUrlIfNeeded(rawResult);
      finish(PickedDevicePhoto(
        dataUrl: optimized,
        fileName: file.name,
      ));
    });

    reader.onError.listen((_) => finish(null));
    reader.readAsDataUrl(file);
  });

  input.click();

  return completer.future;
}

Future<String> _compressDataUrlIfNeeded(String dataUrl) async {
  try {
    final completer = Completer<String>();
    final img = html.ImageElement();

    img.onLoad.listen((_) {
      try {
        final origW = img.naturalWidth;
        final origH = img.naturalHeight;
        const maxDim = 1024;

        if (origW <= 0 || origH <= 0) {
          completer.complete(dataUrl);
          return;
        }

        double targetW = origW.toDouble();
        double targetH = origH.toDouble();
        if (origW > maxDim || origH > maxDim) {
          if (origW >= origH) {
            targetW = maxDim.toDouble();
            targetH = origH * (maxDim / origW);
          } else {
            targetH = maxDim.toDouble();
            targetW = origW * (maxDim / origH);
          }
        }

        final canvas = html.CanvasElement(
          width: targetW.round(),
          height: targetH.round(),
        );
        final ctx = canvas.context2D;
        ctx.drawImageScaled(img, 0, 0, targetW, targetH);
        final compressed = canvas.toDataUrl('image/jpeg', 0.82);
        completer.complete(compressed.isNotEmpty ? compressed : dataUrl);
      } catch (_) {
        completer.complete(dataUrl);
      }
    });

    img.onError.listen((_) {
      if (!completer.isCompleted) completer.complete(dataUrl);
    });

    img.src = dataUrl;
    return await completer.future.timeout(
      const Duration(seconds: 4),
      onTimeout: () => dataUrl,
    );
  } catch (_) {
    return dataUrl;
  }
}
