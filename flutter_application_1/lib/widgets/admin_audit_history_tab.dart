import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/booking_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/technician_provider.dart';
import '../services/firebase_sync_service.dart';

/// Admin Tab: Permanent System Audit Trail & Historical Date/Time Inspection
/// Combines real Firebase `/audit_logs` with historical bookings, payments, ratings & vouchers,
/// allowing Admin to filter by exact Date, Date Range, Event Type, or Search keyword,
/// and save a full cloud Snapshot (`/admin_snapshots`) to Firebase anytime.
class AdminAuditHistoryTab extends StatefulWidget {
  const AdminAuditHistoryTab({super.key});

  @override
  State<AdminAuditHistoryTab> createState() => _AdminAuditHistoryTabState();
}

class _AdminAuditHistoryTabState extends State<AdminAuditHistoryTab> {
  String _datePreset = 'all'; // all | today | 7d | 30d | single | range
  DateTime? _selectedSingleDate;
  DateTimeRange? _selectedDateRange;
  String _typeFilter = 'all'; // all | booking | status | payment | rating | voucher | snapshot
  final TextEditingController _searchCtrl = TextEditingController();
  bool _isSavingSnapshot = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Combines permanent Firebase `/audit_logs` + derived historical records from bookings/vouchers
  /// so Admin can inspect both newly logged events AND all existing history by exact date & time.
  List<SystemAuditLogRecord> _buildCombinedHistory(
    BookingProvider bookingProvider,
  ) {
    final List<SystemAuditLogRecord> all = List<SystemAuditLogRecord>.from(
      bookingProvider.auditLogs,
    );
    final existingKeys = all
        .map((e) => '${e.eventType}|${e.bookingId}|${e.title}')
        .toSet();

    for (final b in bookingProvider.bookings) {
      final bkKey = 'booking|${b.id}';
      if (!existingKeys.any((k) => k.startsWith(bkKey))) {
        all.add(
          SystemAuditLogRecord(
            id: 'HIST-BK-${b.id}',
            eventType: 'booking',
            title: 'ຈອງຊ່າງ: ${b.customerName} ➔ ${b.technicianName}',
            details:
                '#${b.id} • ${b.categoryNameLao} • ${b.problemDescription} • ${b.serviceAddress}',
            actorName: b.customerName,
            bookingId: b.id,
            amountKip: b.estimatedPriceKip,
            timestamp: b.createdAt,
          ),
        );
      }

      if (b.paymentStatus == PaymentStatus.paid) {
        final payKey = 'payment|${b.id}';
        if (!existingKeys.any((k) => k.startsWith(payKey))) {
          all.add(
            SystemAuditLogRecord(
              id: 'HIST-PAY-${b.id}',
              eventType: 'payment',
              title: 'ຊຳລະເງິນແລ້ວ #${b.id} (${b.paymentMethod.shortLaoLabel})',
              details:
                  'ລູກຄ້າ: ${b.customerName} ➔ ຊ່າງ: ${b.technicianName} • ອ້າງອີງ: ${b.paymentReference ?? "-"}',
              actorName: b.customerName,
              bookingId: b.id,
              amountKip: b.estimatedPriceKip,
              timestamp: b.paidAt ?? b.createdAt,
            ),
          );
        }
      }

      if (b.status == BookingStatus.completed) {
        final stKey = 'status|${b.id}';
        if (!existingKeys.any((k) => k.startsWith(stKey))) {
          all.add(
            SystemAuditLogRecord(
              id: 'HIST-DONE-${b.id}',
              eventType: 'status',
              title: 'ສຳເລັດງານ #${b.id}: ${b.categoryNameLao}',
              details:
                  'ຊ່າງ: ${b.technicianName} • ລູກຄ້າ: ${b.customerName} (+1 ຄະແນນສະສົມ)',
              actorName: b.technicianName,
              bookingId: b.id,
              amountKip: b.estimatedPriceKip,
              timestamp: b.paidAt ?? b.scheduledDate,
            ),
          );
        }
      }

      if (b.customerRating != null) {
        final rtKey = 'rating|${b.id}';
        if (!existingKeys.any((k) => k.startsWith(rtKey))) {
          all.add(
            SystemAuditLogRecord(
              id: 'HIST-RATE-${b.id}',
              eventType: 'rating',
              title:
                  'ໃຫ້ຄະແນນ ${b.customerRating!.round()}/5 ດາວ ➔ ${b.technicianName}',
              details:
                  '#${b.id} • ລູກຄ້າ: ${b.customerName}${b.customerReview != null && b.customerReview!.trim().isNotEmpty ? " • “${b.customerReview!.trim()}”" : ""}',
              actorName: b.customerName,
              bookingId: b.id,
              timestamp: b.ratedAt ?? b.createdAt,
            ),
          );
        }
      }
    }

    for (final v in bookingProvider.allRedeemedVouchers) {
      final exists = all.any((e) => e.details.contains(v.voucherCode));
      if (!exists) {
        all.add(
          SystemAuditLogRecord(
            id: 'HIST-VCH-${v.voucherCode}',
            eventType: 'voucher',
            title: 'ແລກຂອງລາງວັນ: ${v.giftTitleLo}',
            details:
                'ລະຫັດບັດ ${v.voucherCode} • ໃຊ້ ${v.pointsUsed} ຄະແນນ • ${v.isHandedOver ? "✅ ມອບແລ້ວ" : "⏳ ລໍຖ້າມາຮັບ"}',
            actorName: v.customerId,
            timestamp: v.redeemedAt,
          ),
        );
      }
    }

    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all;
  }

  bool _matchesDate(DateTime ts) {
    final now = DateTime.now();
    final dayOnly = DateTime(ts.year, ts.month, ts.day);
    final todayOnly = DateTime(now.year, now.month, now.day);

    switch (_datePreset) {
      case 'today':
        return dayOnly == todayOnly;
      case '7d':
        return !dayOnly.isBefore(todayOnly.subtract(const Duration(days: 6)));
      case '30d':
        return !dayOnly.isBefore(todayOnly.subtract(const Duration(days: 29)));
      case 'single':
        if (_selectedSingleDate == null) return true;
        final target = DateTime(
          _selectedSingleDate!.year,
          _selectedSingleDate!.month,
          _selectedSingleDate!.day,
        );
        return dayOnly == target;
      case 'range':
        if (_selectedDateRange == null) return true;
        final start = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
        );
        final end = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
        );
        return !dayOnly.isBefore(start) && !dayOnly.isAfter(end);
      default:
        return true;
    }
  }

  Future<void> _pickSingleDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedSingleDate ?? now,
      firstDate: DateTime(2024, 1, 1),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedSingleDate = picked;
        _datePreset = 'single';
      });
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1, 1),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _selectedDateRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 7)),
            end: now,
          ),
    );
    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
        _datePreset = 'range';
      });
    }
  }

  Future<void> _saveFullSystemSnapshot() async {
    if (_isSavingSnapshot) return;
    setState(() => _isSavingSnapshot = true);

    try {
      final auth = context.read<AuthProvider>();
      final techProvider = context.read<TechnicianProvider>();
      final bookingProvider = context.read<BookingProvider>();
      final now = DateTime.now();
      final snapId = 'SNAP-${DateFormat('yyyyMMdd-HHmmss').format(now)}';

      final totalStars = techProvider.technicians
          .fold<int>(0, (sum, t) => sum + t.totalStars);
      final totalReviews = techProvider.technicians
          .fold<int>(0, (sum, t) => sum + t.reviewCount);

      final snapshotPayload = {
        'snapshot_id': snapId,
        'saved_at': now.toIso8601String(),
        'saved_by': auth.currentUser?.name ?? 'Admin',
        'summary': {
          'total_paid_revenue_kip': bookingProvider.totalPaidRevenueKip,
          'total_pending_payment_kip': bookingProvider.totalPendingPaymentKip,
          'total_bookings': bookingProvider.bookings.length,
          'completed_bookings': bookingProvider.totalCompletedBookingsCount,
          'total_technicians': techProvider.technicians.length,
          'total_categories': techProvider.categories.length,
          'total_users': auth.allUsers.length,
          'total_cumulative_stars': totalStars,
          'total_reviews': totalReviews,
          'total_gift_vouchers': bookingProvider.allRedeemedVouchers.length,
        },
        'bookings_count': bookingProvider.bookings.length,
        'vouchers_count': bookingProvider.allRedeemedVouchers.length,
      };

      final ok = await FirebaseSyncService.pushAdminSnapshot(
        snapId,
        snapshotPayload,
      );
      await bookingProvider.recordAuditEvent(
        eventType: 'snapshot',
        title: 'Admin ບັນທຶກສຳຮອງຂໍ້ມູນທັງລະບົບຂຶ້ນ Firebase ($snapId)',
        details:
            'ລາຍຮັບ ${AppTheme.formatKip(bookingProvider.totalPaidRevenueKip)} • ຄິວຈອງ ${bookingProvider.bookings.length} • ດາວສະສົມ $totalStars★ • ບັດລາງວັນ ${bookingProvider.allRedeemedVouchers.length}',
        actorName: auth.currentUser?.name ?? 'Admin',
        amountKip: bookingProvider.totalPaidRevenueKip,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? '☁️ ບັນທຶກຂໍ້ມູນທັງລະບົບຂຶ້ນ Firebase ສຳເລັດ ($snapId)!'
                  : '⚠️ ບັນທຶກໄວ້ໃນເຄື່ອງແລ້ວ (ກວດສອບອິນເຕີເນັດເພື່ອຊິ້ງ Firebase)',
            ),
            backgroundColor:
                ok ? AppTheme.successColor : AppTheme.warningColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingSnapshot = false);
    }
  }

  (IconData, Color, String) _eventMeta(String type) {
    switch (type) {
      case 'payment':
        return (Icons.payments_rounded, AppTheme.successColor, 'ຊຳລະເງິນ');
      case 'status':
        return (Icons.task_alt_rounded, const Color(0xFF059669), 'ສະຖານະງານ');
      case 'rating':
        return (Icons.star_rounded, const Color(0xFFF59E0B), 'ໃຫ້ດາວ');
      case 'voucher':
        return (
          Icons.card_giftcard_rounded,
          const Color(0xFF7C3AED),
          'ຂອງລາງວັນ',
        );
      case 'register':
        return (
          Icons.person_add_alt_1_rounded,
          const Color(0xFF0D9488),
          'ສະໝັກໃໝ່',
        );
      case 'snapshot':
        return (
          Icons.cloud_done_rounded,
          const Color(0xFF0284C7),
          'ບັນທຶກລະບົບ',
        );
      default:
        return (
          Icons.calendar_month_rounded,
          AppTheme.primaryColor,
          'ການຈອງ',
        );
    }
  }

  void _showRecordDetailModal(SystemAuditLogRecord rec) {
    final (icon, color, badge) = _eventMeta(rec.eventType);
    final fullDate = DateFormat('dd/MM/yyyy').format(rec.timestamp);
    final fullTime = DateFormat('HH:mm:ss').format(rec.timestamp);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ບັນທຶກກວດສອບ ($badge)',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '$fullDate • ເວລາ $fullTime',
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
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('ລະຫັດບັນທຶກ', rec.id),
              _detailRow('ວັນທີ / ເວລາ', '$fullDate • $fullTime'),
              if (rec.actorName.isNotEmpty)
                _detailRow('ຜູ້ດຳເນີນການ', rec.actorName),
              if (rec.bookingId.isNotEmpty)
                _detailRow('ລະຫັດການຈອງ', '#${rec.bookingId}'),
              if (rec.amountKip > 0)
                _detailRow('ມູນຄ່າ', AppTheme.formatKip(rec.amountKip)),
              const Divider(height: 18),
              Text(
                rec.title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  rec.details,
                  style: const TextStyle(fontSize: 12.5, height: 1.45),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.cloud_done_rounded,
                      size: 15,
                      color: AppTheme.successColor,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ບັນທຶກຖາວອນໃນ Firebase Realtime Database',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ປິດ'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final allHistory = _buildCombinedHistory(bookingProvider);
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = allHistory.where((rec) {
      if (!_matchesDate(rec.timestamp)) return false;
      if (_typeFilter != 'all' && rec.eventType != _typeFilter) return false;
      if (query.isNotEmpty) {
        final hay =
            '${rec.title} ${rec.details} ${rec.actorName} ${rec.bookingId} ${DateFormat('dd/MM/yyyy HH:mm').format(rec.timestamp)}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    final filteredPaymentTotal = filtered
        .where((r) => r.eventType == 'payment')
        .fold<int>(0, (sum, r) => sum + r.amountKip);
    final filteredRatingsCount =
        filtered.where((r) => r.eventType == 'rating').length;
    final filteredBookingsCount =
        filtered.where((r) => r.eventType == 'booking').length;

    // Group filtered records by calendar date (`dd/MM/yyyy`)
    final Map<String, List<SystemAuditLogRecord>> groupedByDate = {};
    for (final rec in filtered) {
      final dateKey = DateFormat('dd/MM/yyyy').format(rec.timestamp);
      groupedByDate.putIfAbsent(dateKey, () => []).add(rec);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Top Cloud Archive & Audit Header Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF06385B), Color(0xFF0D47A1)],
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
                  const CircleAvatar(
                    radius: 19,
                    backgroundColor: Color(0xFFDBEAFE),
                    child: Icon(
                      Icons.history_edu_rounded,
                      color: AppTheme.primaryColor,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ປະຫວັດ & ກວດສອບຂໍ້ມູນຍ້ອນຫຼັງທັງລະບົບ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'ບັນທຶກຖາວອນໃນ Firebase • ກວດສອບຕາມວັນທີ, ຊ່ວງວັນທີ ແລະ ເວລາໄດ້ຈິງ',
                          style: TextStyle(
                            color: Color(0xFFDBEAFE),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed:
                        _isSavingSnapshot ? null : _saveFullSystemSnapshot,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                    ),
                    icon: _isSavingSnapshot
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.cloud_upload_rounded, size: 17),
                    label: const Text(
                      'ບັນທຶກ Snapshot ຂຶ້ນ Firebase',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => bookingProvider.syncFromFirebase(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                    ),
                    icon: const Icon(Icons.sync_rounded, size: 17),
                    label: const Text(
                      'ດຶງຂໍ້ມູນຫຼ້າສຸດ',
                      style: TextStyle(
                        fontSize: 12,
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

        // 2. Date / Time / Search Filter Card
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear_rounded, size: 18),
                          )
                        : null,
                    hintText:
                        'ຄົ້ນຫາຊື່ລູກຄ້າ, ຊື່ຊ່າງ, ລະຫັດ #BK..., ຫຼື ວັນທີ (08/12/2026)...',
                    hintStyle: const TextStyle(fontSize: 12.5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Date Picker & Quick Range Chips
                const Text(
                  '📅 ກວດສອບຕາມວັນທີ:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _dateChip('all', 'ທັງໝົດ'),
                      _dateChip('today', 'ມື້ນີ້'),
                      _dateChip('7d', '7 ວັນຫຼ້າສຸດ'),
                      _dateChip('30d', '30 ວັນຫຼ້າສຸດ'),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          avatar: const Icon(
                            Icons.calendar_today_rounded,
                            size: 15,
                            color: AppTheme.primaryColor,
                          ),
                          backgroundColor: _datePreset == 'single'
                              ? const Color(0xFFDBEAFE)
                              : Colors.white,
                          side: BorderSide(
                            color: _datePreset == 'single'
                                ? AppTheme.primaryColor
                                : const Color(0xFFCBD5E1),
                          ),
                          label: Text(
                            _datePreset == 'single' &&
                                    _selectedSingleDate != null
                                ? DateFormat('dd/MM/yyyy')
                                    .format(_selectedSingleDate!)
                                : 'ເລືອກວັນທີ',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          onPressed: _pickSingleDate,
                        ),
                      ),
                      ActionChip(
                        avatar: const Icon(
                          Icons.date_range_rounded,
                          size: 15,
                          color: Color(0xFF7C3AED),
                        ),
                        backgroundColor: _datePreset == 'range'
                            ? const Color(0xFFF3E8FF)
                            : Colors.white,
                        side: BorderSide(
                          color: _datePreset == 'range'
                              ? const Color(0xFF7C3AED)
                              : const Color(0xFFCBD5E1),
                        ),
                        label: Text(
                          _datePreset == 'range' && _selectedDateRange != null
                              ? '${DateFormat('dd/MM').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.end)}'
                              : 'ຊ່ວງວັນທີ',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF7C3AED),
                          ),
                        ),
                        onPressed: _pickDateRange,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Event Category Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _typeChip('all', 'ທຸກປະເພດ'),
                      _typeChip('booking', '📋 ການຈອງ'),
                      _typeChip('status', '✅ ສະຖານະງານ'),
                      _typeChip('payment', '💰 ຊຳລະເງິນ'),
                      _typeChip('rating', '⭐ ໃຫ້ດາວ'),
                      _typeChip('voucher', '🎁 ຂອງລາງວັນ'),
                      _typeChip('snapshot', '☁️ Snapshot'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 3. Filtered Summary Metrics Strip
        Row(
          children: [
            Expanded(
              child: _miniSummaryTile(
                '${filtered.length} ລາຍການ',
                'ພົບຕາມເງື່ອນໄຂ',
                AppTheme.primaryColor,
                const Color(0xFFEFF6FF),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _miniSummaryTile(
                AppTheme.formatKip(filteredPaymentTotal),
                'ຍອດຊຳລະໃນຊ່ວງນີ້',
                AppTheme.successColor,
                const Color(0xFFF0FDF4),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _miniSummaryTile(
                '$filteredBookingsCount ຈອງ • $filteredRatingsCount ★',
                'ການຈອງ & ຣີວິວ',
                const Color(0xFFD97706),
                const Color(0xFFFFFBEB),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 4. Date-Grouped Historical Audit Records
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.event_busy_rounded,
                  size: 40,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 8),
                const Text(
                  'ບໍ່ພົບປະຫວັດຂໍ້ມູນໃນວັນທີ ຫຼື ຕົວກອງທີ່ເລືອກ',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        else
          ...groupedByDate.entries.map((group) {
            final dateLabel = group.key;
            final items = group.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D47A1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '📅 ວັນທີ $dateLabel (${items.length} ລາຍການ)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ...items.map((rec) {
                  final (icon, color, badge) = _eventMeta(rec.eventType);
                  final timeStr = DateFormat('HH:mm:ss').format(rec.timestamp);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _showRecordDetailModal(rec),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(icon, size: 19, color: color),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          badge,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: color,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.schedule_rounded,
                                        size: 13,
                                        color: Colors.grey.shade600,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        timeStr,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (rec.amountKip > 0)
                                        Text(
                                          AppTheme.formatKip(rec.amountKip),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: color,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    rec.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    rec.details,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 6),
              ],
            );
          }),
      ],
    );
  }

  Widget _dateChip(String key, String label) {
    final selected = _datePreset == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        selected: selected,
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppTheme.textPrimary,
          ),
        ),
        selectedColor: AppTheme.primaryColor,
        onSelected: (_) => setState(() => _datePreset = key),
      ),
    );
  }

  Widget _typeChip(String key, String label) {
    final selected = _typeFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        selected: selected,
        label: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppTheme.textPrimary,
          ),
        ),
        selectedColor: const Color(0xFF0F172A),
        onSelected: (_) => setState(() => _typeFilter = key),
      ),
    );
  }

  Widget _miniSummaryTile(
    String value,
    String label,
    Color color,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
