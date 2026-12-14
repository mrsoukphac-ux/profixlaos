import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/profix_side_drawer.dart';
import '../../widgets/rate_technician_dialog.dart';
import 'payment_simulation_screen.dart';

/// Customer My Bookings, Service Tracking & Payment History Screen
/// (ການຈອງຂອງຂ້ອຍ / ປະຫວັດການຈອງ / ປະຫວັດການຊຳລະເງິນ)
class CustomerBookingsScreen extends StatefulWidget {
  const CustomerBookingsScreen({super.key});

  @override
  State<CustomerBookingsScreen> createState() => _CustomerBookingsScreenState();
}

class _CustomerBookingsScreenState extends State<CustomerBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openPaymentScreen(
    BuildContext context,
    BookingModel booking,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentSimulationScreen(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bookingProvider = context.watch<BookingProvider>();
    final customerId = auth.currentUser?.id ?? 'cust_01';
    final lang = auth.language;

    final allCustomerBookings =
        bookingProvider.bookingsForCustomer(customerId);

    final activeBookings = allCustomerBookings
        .where((b) =>
            b.status == BookingStatus.pending ||
            b.status == BookingStatus.accepted ||
            b.status == BookingStatus.onTheWay ||
            b.status == BookingStatus.inProgress)
        .toList();

    final historyBookings = allCustomerBookings
        .where((b) =>
            b.status == BookingStatus.completed ||
            b.status == BookingStatus.rejected ||
            b.status == BookingStatus.cancelled)
        .toList();

    final paidBookings = bookingProvider.paidBookingsForCustomer(customerId);

    return Scaffold(
      drawer: const ProFixSideDrawer(),
      appBar: AppBar(
        title: Text(
          AppStrings.tr(
            lang,
            lo: 'ການຈອງ & ຊຳລະເງິນ',
            th: 'การจอง & ชำระเงิน',
            en: 'Bookings & Payments',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: CustomerNotificationBellButton()),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
          tabs: [
            Tab(
              text:
                  '${AppStrings.tr(lang, lo: 'ດຳເນີນການ', th: 'ดำเนินการ', en: 'Active')} (${activeBookings.length})',
            ),
            Tab(
              text:
                  '${AppStrings.tr(lang, lo: 'ປະຫວັດ', th: 'ประวัติ', en: 'History')} (${historyBookings.length})',
            ),
            Tab(
              text:
                  '${AppStrings.tr(lang, lo: 'ຊຳລະເງິນ', th: 'ชำระเงิน', en: 'Paid')} (${paidBookings.length})',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _BookingListView(
            bookings: activeBookings,
            emptyText: AppStrings.tr(
              lang,
              lo: 'ຍັງບໍ່ມີລາຍການຈອງຊ່າງທີ່ກຳລັງດຳເນີນການ',
              th: 'ยังไม่มีรายการจองช่างที่กำลังดำเนินการ',
              en: 'No active service bookings yet',
            ),
            onCancelBooking: (bookingId) async {
              await bookingProvider.updateStatus(
                bookingId: bookingId,
                newStatus: BookingStatus.cancelled,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppStrings.tr(
                        lang,
                        lo: 'ຍົກເລີກການຈອງສຳເລັດແລ້ວ',
                        th: 'ยกเลิกการจองสำเร็จแล้ว',
                        en: 'Booking cancelled successfully',
                      ),
                    ),
                  ),
                );
              }
            },
            onPayBooking: (booking) => _openPaymentScreen(context, booking),
          ),
          _BookingListView(
            bookings: historyBookings,
            emptyText: AppStrings.tr(
              lang,
              lo: 'ຍັງບໍ່ມີປະຫວັດການຈອງຊ່າງ',
              th: 'ยังไม่มีประวัติการจองช่าง',
              en: 'No booking history yet',
            ),
            onPayBooking: (booking) => _openPaymentScreen(context, booking),
            onRateBooking: (booking) => showRateTechnicianDialog(
              context: context,
              booking: booking,
            ),
          ),
          _PaymentHistoryListView(paidBookings: paidBookings, lang: lang),
        ],
      ),
    );
  }
}

class _BookingListView extends StatelessWidget {
  final List<BookingModel> bookings;
  final String emptyText;
  final ValueChanged<String>? onCancelBooking;
  final ValueChanged<BookingModel>? onPayBooking;
  final ValueChanged<BookingModel>? onRateBooking;

  const _BookingListView({
    required this.bookings,
    required this.emptyText,
    this.onCancelBooking,
    this.onPayBooking,
    this.onRateBooking,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_note_rounded,
                size: 56,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                emptyText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final item = bookings[index];
        return BookingCard(
          booking: item,
          isTechnicianView: false,
          onCancel: onCancelBooking != null
              ? () => onCancelBooking!(item.id)
              : null,
          onPay: onPayBooking != null ? () => onPayBooking!(item) : null,
          onRate: onRateBooking != null ? () => onRateBooking!(item) : null,
        );
      },
    );
  }
}

class _PaymentHistoryListView extends StatelessWidget {
  final List<BookingModel> paidBookings;
  final AppLanguage lang;

  const _PaymentHistoryListView({
    required this.paidBookings,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    if (paidBookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 56,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 10),
            Text(
              AppStrings.tr(
                lang,
                lo: 'ຍັງບໍ່ມີປະຫວັດການຊຳລະເງິນ',
                th: 'ยังไม่มีประวัติการชำระเงิน',
                en: 'No payment history yet',
              ),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    final totalPaid = paidBookings.fold<int>(
      0,
      (sum, item) => sum + item.estimatedPriceKip,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: AppTheme.successColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.successColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.tr(
                  lang,
                  lo: 'ຍອດຊຳລະຄ່າບໍລິການທັງໝົດ:',
                  th: 'ยอดชำระค่าบริการทั้งหมด:',
                  en: 'Total Service Fees Paid:',
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              Text(
                AppStrings.formatKip(lang, totalPaid),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  color: AppTheme.successColor,
                ),
              ),
            ],
          ),
        ),
        ...paidBookings.map((b) {
          final paidDateStr =
              DateFormat('dd/MM/yyyy HH:mm').format(b.paidAt ?? b.createdAt);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PaymentSimulationScreen(booking: b),
                  ),
                );
              },
              leading: CircleAvatar(
                backgroundColor: AppTheme.successColor.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.receipt_rounded,
                  color: AppTheme.successColor,
                ),
              ),
              title: Text(
                '${AppStrings.categoryName(lang, b.categoryNameLao)} • ${AppStrings.personName(lang, b.technicianName)}',
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: Text(
                '${AppStrings.tr(lang, lo: 'ລະຫັດ', th: 'รหัส', en: 'ID')} #${b.id} • ${AppStrings.paymentMethodShortLabel(lang, b.paymentMethod.apiValue)} (${b.paymentReference ?? "TXN-PAID"})\n${AppStrings.tr(lang, lo: 'ຊຳລະເມື່ອ', th: 'ชำระเมื่อ', en: 'Paid on')}: $paidDateStr',
                style: const TextStyle(fontSize: 12),
              ),
              isThreeLine: true,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppStrings.formatKip(lang, b.estimatedPriceKip),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.successColor,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    AppStrings.tr(
                      lang,
                      lo: 'ເບິ່ງໃບບິນ',
                      th: 'ดูใบเสร็จ',
                      en: 'View Receipt',
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
