/// Result returned when picking an image file from the user's phone or computer.
class PickedDevicePhoto {
  final String dataUrl;
  final String fileName;

  const PickedDevicePhoto({
    required this.dataUrl,
    required this.fileName,
  });
}

Future<PickedDevicePhoto?> pickDevicePhoto({
  bool preferCamera = false,
}) async {
  return null;
}
