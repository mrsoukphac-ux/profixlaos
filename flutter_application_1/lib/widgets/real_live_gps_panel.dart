import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/technician_provider.dart';
import '../services/live_gps_service.dart';

/// Real-Time Live GPS Map & Broadcaster powered by:
/// - Device GPS (`geolocator`)
/// - Firebase Realtime Database (`profixlaos-default-rtdb.asia-southeast1.firebasedatabase.app`)
/// - Free OpenStreetMap + Esri Satellite tiles (`flutter_map`)
class RealLiveGpsPanel extends StatefulWidget {
  const RealLiveGpsPanel({super.key});

  @override
  State<RealLiveGpsPanel> createState() => _RealLiveGpsPanelState();
}

class _RealLiveGpsPanelState extends State<RealLiveGpsPanel> {
  final MapController _mapController = MapController();
  final TextEditingController _sharePhoneCtrl = TextEditingController();
  final TextEditingController _trackPhoneCtrl = TextEditingController();

  Timer? _pollTimer;
  List<LiveGpsUserRecord> _liveUsers = [];
  LiveGpsUserRecord? _trackedRecord;
  String? _trackedPhoneQuery;
  bool _isSatellite = false;
  bool _isLoadingUsers = true;
  String? _trackFeedback;
  double? _viewerLat;
  double? _viewerLng;
  double _currentZoom = 13.5;

  // Default map center: Vientiane Capital, Laos (Patuxay)
  static const LatLng _vientianeCenter = LatLng(17.9707, 102.6186);

  @override
  void initState() {
    super.initState();
    final gps = LiveGpsService.instance;
    gps.addListener(_onGpsStateChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthProvider>().currentUser;
      _sharePhoneCtrl.text =
          gps.sharingPhone ?? user?.phone ?? '020 5555 1234';
      _refreshLiveLocations(centerOnFirst: false);
    });

    // Poll Firebase Realtime Database every 4 seconds for real-time movement
    _pollTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _refreshLiveLocations(centerOnFirst: false),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    LiveGpsService.instance.removeListener(_onGpsStateChanged);
    _sharePhoneCtrl.dispose();
    _trackPhoneCtrl.dispose();
    super.dispose();
  }

  void _onGpsStateChanged() {
    if (!mounted) return;
    final gps = LiveGpsService.instance;
    if (gps.myLat != null && gps.myLng != null) {
      _viewerLat = gps.myLat;
      _viewerLng = gps.myLng;
    }
    setState(() {});
  }

  Future<void> _refreshLiveLocations({bool centerOnFirst = false}) async {
    final all = await LiveGpsService.instance.fetchAllLiveLocations();
    if (!mounted) return;

    LiveGpsUserRecord? matched;
    if (_trackedPhoneQuery != null && _trackedPhoneQuery!.isNotEmpty) {
      final norm = LiveGpsService.normalizePhone(_trackedPhoneQuery!);
      for (final u in all) {
        if (u.normalizedPhone == norm) {
          matched = u;
          break;
        }
      }
    }

    setState(() {
      _liveUsers = all;
      _isLoadingUsers = false;
      if (_trackedPhoneQuery != null && _trackedPhoneQuery!.isNotEmpty) {
        _trackedRecord = matched;
        if (matched != null) {
          _trackFeedback = null;
        }
      }
    });

    if (matched != null && centerOnFirst) {
      _moveMap(LatLng(matched.lat, matched.lng), zoom: 16.0);
    }
  }

  void _moveMap(LatLng target, {double? zoom}) {
    final z = zoom ?? _currentZoom;
    _currentZoom = z;
    try {
      _mapController.move(target, z);
    } catch (_) {}
  }

  Future<void> _locateMyDevice() async {
    try {
      final pos = await LiveGpsService.instance.getCurrentDevicePosition();
      if (!mounted) return;
      setState(() {
        _viewerLat = pos.latitude;
        _viewerLng = pos.longitude;
      });
      _moveMap(LatLng(pos.latitude, pos.longitude), zoom: 16.0);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _toggleShareMyGps() async {
    final gps = LiveGpsService.instance;
    if (gps.isSharing) {
      await gps.stopSharing();
      await _refreshLiveLocations();
      return;
    }

    final auth = context.read<AuthProvider>();
    final techProvider = context.read<TechnicianProvider>();
    final user = auth.currentUser;
    String category = '';
    if (user?.role == UserRole.technician && user?.technicianId != null) {
      category = techProvider
              .getTechnicianById(user!.technicianId!)
              ?.categoryNameLao ??
          'ຊ່າງສ້ອມແປງ';
    }

    final ok = await gps.startSharing(
      phone: _sharePhoneCtrl.text.trim(),
      name: user?.name ?? 'ຜູ້ໃຊ້ ProfixLaos',
      role: user?.role.value ?? 'technician',
      category: category,
    );

    if (!mounted) return;
    if (ok && gps.myLat != null && gps.myLng != null) {
      _viewerLat = gps.myLat;
      _viewerLng = gps.myLng;
      _moveMap(LatLng(gps.myLat!, gps.myLng!), zoom: 16.0);
      await _refreshLiveLocations();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '📡 ເປີດແຊຣ໌ GPS ແທ້ແລ້ວ (${gps.sharingPhone}) — ອີກເຄື່ອງສາມາດພິມເບີນີ້ຕິດຕາມສົດໆໄດ້ເລີຍ!',
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } else if (gps.lastError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(gps.lastError!),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _trackByPhone(String phoneInput) async {
    final norm = LiveGpsService.normalizePhone(phoneInput);
    if (norm.length < 6) {
      setState(() {
        _trackFeedback = 'ກະລຸນາພິມເບີໂທຊ່າງ ຫຼື ຜູ້ໃຊ້ໃຫ້ຄົບ (ເຊັ່ນ: 020 5555 1234)';
      });
      return;
    }

    setState(() {
      _trackedPhoneQuery = phoneInput.trim();
      _trackFeedback = 'ກຳລັງຄົ້ນຫາສັນຍານ GPS ແທ້ຈາກ Firebase...';
    });

    final record = await LiveGpsService.instance.fetchByPhone(phoneInput);
    if (!mounted) return;

    if (record != null) {
      setState(() {
        _trackedRecord = record;
        _trackFeedback = null;
      });
      _moveMap(LatLng(record.lat, record.lng), zoom: 16.0);
    } else {
      setState(() {
        _trackedRecord = null;
        _trackFeedback =
            'ຍັງບໍ່ພົບສັນຍານ GPS ແທ້ຂອງເບີ "${phoneInput.trim()}" — ໃຫ້ເຄື່ອງຊ່າງເປີດແອັບ ProfixLaos ແລ້ວກົດ "ເປີດແຊຣ໌ GPS ແທ້" ດ້ວຍເບີນີ້ກ່ອນ!';
      });
    }
  }

  String _timeAgoLao(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 10) return 'ຫາກໍອັບເດດ';
    if (diff.inSeconds < 60) return '${diff.inSeconds} ວິນາທີກ່ອນ';
    if (diff.inMinutes < 60) return '${diff.inMinutes} ນາທີກ່ອນ';
    return '${diff.inHours} ຊົ່ວໂມງກ່ອນ';
  }

  @override
  Widget build(BuildContext context) {
    final gps = LiveGpsService.instance;
    final onlineUsers = _liveUsers.where((u) => u.isFreshLive).toList();
    final tracked = _trackedRecord;

    final double? viewerLat = gps.myLat ?? _viewerLat;
    final double? viewerLng = gps.myLng ?? _viewerLng;
    final double? distKm =
        (tracked != null && viewerLat != null && viewerLng != null)
            ? LiveGpsService.distanceKm(
                viewerLat,
                viewerLng,
                tracked.lat,
                tracked.lng,
              )
            : null;

    // Build real OpenStreetMap markers
    final markers = <Marker>[];

    // 1. All live Firebase users
    for (final rec in _liveUsers) {
      final isSelected =
          tracked != null && rec.normalizedPhone == tracked.normalizedPhone;
      final isMe = gps.sharingPhone != null &&
          rec.normalizedPhone ==
              LiveGpsService.normalizePhone(gps.sharingPhone!);
      final pinColor = isSelected
          ? const Color(0xFFDC2626)
          : rec.isFreshLive
              ? const Color(0xFF059669)
              : Colors.grey.shade600;

      markers.add(
        Marker(
          point: LatLng(rec.lat, rec.lng),
          width: 155,
          height: 68,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: () {
              _trackPhoneCtrl.text = rec.phone;
              setState(() {
                _trackedPhoneQuery = rec.phone;
                _trackedRecord = rec;
                _trackFeedback = null;
              });
              _moveMap(LatLng(rec.lat, rec.lng), zoom: 16.0);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pinColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${rec.isFreshLive ? "🟢 " : "⚪ "}${isMe ? "${rec.name} (ຂ້ອຍ)" : rec.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        rec.phone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFE2E8F0),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.location_on_rounded, color: pinColor, size: 22),
              ],
            ),
          ),
        ),
      );
    }

    // 2. Viewer's own blue dot if located & not already listed as self
    if (viewerLat != null && viewerLng != null && !gps.isSharing) {
      markers.add(
        Marker(
          point: LatLng(viewerLat, viewerLng),
          width: 36,
          height: 36,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.45),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const Icon(
              Icons.my_location_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Live Broadcaster Control Card (Share THIS phone's real GPS!)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gps.isSharing
                  ? const [Color(0xFF065F46), Color(0xFF047857)]
                  : const [Color(0xFF0F172A), Color(0xFF1E3A8A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: gps.isSharing
                          ? const Color(0xFF34D399)
                          : Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      gps.isSharing
                          ? Icons.sensors_rounded
                          : Icons.gps_fixed_rounded,
                      color: gps.isSharing
                          ? const Color(0xFF064E3B)
                          : Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gps.isSharing
                              ? '🟢 ກຳລັງແຊຣ໌ GPS ແທ້ສົດໆ (Firebase LIVE)'
                              : '📡 ແຊຣ໌ຕຳແໜ່ງ GPS ແທ້ຈາກເຄື່ອງນີ້ (ຟຣີ 100%)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          gps.isSharing
                              ? 'ພິກັດ: ${gps.myLat?.toStringAsFixed(5)}, ${gps.myLng?.toStringAsFixed(5)} • ອັບເດດທຸກ 5 ວິນາທີ'
                              : 'ໃຫ້ເຄື່ອງຊ່າງໃສ່ເບີໂທແລ້ວກົດເປີດ ➔ ອີກເຄື່ອງຕິດຕາມໄດ້ແທ້ທັນທີ!',
                          style: const TextStyle(
                            color: Color(0xFFD1FAE5),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _sharePhoneCtrl,
                      enabled: !gps.isSharing && !gps.isBusy,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.14),
                        prefixIcon: const Icon(
                          Icons.phone_android_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                        hintText: 'ເບີໂທຂອງເຄື່ອງນີ້ (ເຊັ່ນ: 020 5843 1562)',
                        hintStyle: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: gps.isBusy ? null : _toggleShareMyGps,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gps.isSharing
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: gps.isBusy
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            gps.isSharing
                                ? Icons.stop_circle_rounded
                                : Icons.radar_rounded,
                            size: 18,
                          ),
                    label: Text(
                      gps.isSharing ? 'ຢຸດແຊຣ໌' : 'ເປີດແຊຣ໌ GPS',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Track ANY Real Phone Number Input Bar
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDBEAFE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _trackPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      onSubmitted: _trackByPhone,
                      decoration: InputDecoration(
                        isDense: true,
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppTheme.primaryColor,
                        ),
                        hintText:
                            'ພິມເບີໂທຊ່າງແທ້ທີ່ກຳລັງແຊຣ໌ GPS (ເຊັ່ນ: 020...)',
                        hintStyle: const TextStyle(fontSize: 12.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _trackByPhone(_trackPhoneCtrl.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.my_location_rounded, size: 17),
                    label: const Text(
                      'ຕິດຕາມ GPS ແທ້',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),

              // Active online users quick-select chips
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.wifi_tethering_rounded,
                    size: 15,
                    color: AppTheme.successColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isLoadingUsers
                        ? 'ກຳລັງໂຫຼດສັນຍານ GPS ຈາກ Firebase...'
                        : 'ກຳລັງອອນລາຍ GPS ແທ້ (${onlineUsers.length} ເຄື່ອງ):',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              if (onlineUsers.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: onlineUsers.map((u) {
                    final selected = tracked != null &&
                        tracked.normalizedPhone == u.normalizedPhone;
                    return ActionChip(
                      avatar: const Icon(
                        Icons.circle,
                        size: 10,
                        color: Color(0xFF10B981),
                      ),
                      backgroundColor: selected
                          ? const Color(0xFFDBEAFE)
                          : const Color(0xFFECFDF5),
                      side: BorderSide(
                        color: selected
                            ? AppTheme.primaryColor
                            : const Color(0xFF6EE7B7),
                      ),
                      label: Text(
                        '${u.name} (${u.phone})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () {
                        _trackPhoneCtrl.text = u.phone;
                        _trackByPhone(u.phone);
                      },
                    );
                  }).toList(),
                ),
              ],

              if (_trackFeedback != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFDBA74)),
                  ),
                  child: Text(
                    _trackFeedback!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9A3412),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],

              // Live Tracked User Telemetry Card
              if (tracked != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFF059669),
                        child: Icon(
                          Icons.navigation_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${tracked.isFreshLive ? "🟢 LIVE" : "⚪ ອອບລາຍ"} • ${tracked.name} (${tracked.phone})',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF065F46),
                              ),
                            ),
                            Text(
                              'ພິກັດແທ້: ${tracked.lat.toStringAsFixed(5)}, ${tracked.lng.toStringAsFixed(5)}'
                              '${distKm != null ? ' • ຫ່າງ ${distKm.toStringAsFixed(2)} ກມ' : ''}'
                              ' • ${_timeAgoLao(tracked.updatedAt)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF047857),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'ຊູມໄປຫາຕຳແໜ່ງນີ້',
                        onPressed: () => _moveMap(
                          LatLng(tracked.lat, tracked.lng),
                          zoom: 16.5,
                        ),
                        icon: const Icon(
                          Icons.center_focus_strong_rounded,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Real OpenStreetMap / Satellite Interactive Map
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 360,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: tracked != null
                        ? LatLng(tracked.lat, tracked.lng)
                        : (viewerLat != null && viewerLng != null)
                            ? LatLng(viewerLat, viewerLng)
                            : _vientianeCenter,
                    initialZoom: _currentZoom,
                    onPositionChanged: (pos, _) {
                      _currentZoom = pos.zoom;
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: _isSatellite
                          ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                          : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.profixlaos.app',
                    ),
                    if (tracked != null &&
                        viewerLat != null &&
                        viewerLng != null)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [
                              LatLng(viewerLat, viewerLng),
                              LatLng(tracked.lat, tracked.lng),
                            ],
                            color: const Color(0xFF0D47A1),
                            strokeWidth: 3.5,
                          ),
                        ],
                      ),
                    MarkerLayer(markers: markers),
                  ],
                ),

                // Top-left Street / Satellite toggle
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _mapTypeBtn(
                          label: 'ແຜນທີ່ຖະໜົນ',
                          selected: !_isSatellite,
                          onTap: () => setState(() => _isSatellite = false),
                        ),
                        _mapTypeBtn(
                          label: 'ດາວທຽມ',
                          selected: _isSatellite,
                          onTap: () => setState(() => _isSatellite = true),
                        ),
                      ],
                    ),
                  ),
                ),

                // Right-side Zoom & Locate Me buttons
                Positioned(
                  right: 10,
                  bottom: 12,
                  child: Column(
                    children: [
                      _mapCircleBtn(
                        icon: Icons.my_location_rounded,
                        tooltip: 'ຕຳແໜ່ງ GPS ຂອງຂ້ອຍ',
                        color: AppTheme.primaryColor,
                        onTap: _locateMyDevice,
                      ),
                      const SizedBox(height: 6),
                      _mapCircleBtn(
                        icon: Icons.add_rounded,
                        tooltip: 'ຊູມເຂົ້າ',
                        onTap: () => _moveMap(
                          _mapController.camera.center,
                          zoom: (_currentZoom + 1).clamp(5.0, 18.0),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _mapCircleBtn(
                        icon: Icons.remove_rounded,
                        tooltip: 'ຊູມອອກ',
                        onTap: () => _moveMap(
                          _mapController.camera.center,
                          zoom: (_currentZoom - 1).clamp(5.0, 18.0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _mapTypeBtn({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _mapCircleBtn({
    required IconData icon,
    required String tooltip,
    Color? color,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 20, color: color ?? AppTheme.textPrimary),
          ),
        ),
      ),
    );
  }
}
