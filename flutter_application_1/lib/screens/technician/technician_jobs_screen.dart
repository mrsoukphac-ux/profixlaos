import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/booking_card.dart';

/// Technician My Jobs & Schedule Management Screen (ວຽກຂອງຂ້ອຍ)
/// Supports full status progression: accepted -> on_the_way -> in_progress -> completed
class TechnicianJobsScreen extends StatefulWidget {
  const TechnicianJobsScreen({super.key});

  @override
  State<TechnicianJobsScreen> createState() => _TechnicianJobsScreenState();
}

class _TechnicianJobsScreenState extends State<TechnicianJobsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bookingProvider = context.watch<BookingProvider>();
    final techId = auth.currentUser?.technicianId ?? 'tech_01';

    final allTechJobs =
        bookingProvider.activeAndHistoryJobsForTechnician(techId);

    final activeJobs =
        allTechJobs.where((b) => b.status.isActiveJob).toList();

    final pastJobs = allTechJobs
        .where((b) =>
            b.status == BookingStatus.completed ||
            b.status == BookingStatus.rejected ||
            b.status == BookingStatus.cancelled)
        .toList();

    final isPhone = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: isPhone ? 48 : 130,
        leading: isPhone
            ? IconButton(
                tooltip: 'ກັບໜ້າແລກ',
                onPressed: () => auth.switchRole(UserRole.customer),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              )
            : Padding(
                padding: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
                child: TextButton.icon(
                  onPressed: () => auth.switchRole(UserRole.customer),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 17),
                  label: const Text(
                    'ກັບໜ້າແລກ',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
        title: Text(
          isPhone ? 'ວຽກຂອງຂ້ອຍ' : 'ວຽກຂອງຂ້ອຍ & ຕາຕະລາງນັດ',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'ກຳລັງດຳເນີນການ (${activeJobs.length})'),
            Tab(text: 'ປະຫວັດວຽກ (${pastJobs.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          activeJobs.isEmpty
              ? const _EmptyJobsPlaceholder(
                  text: 'ຍັງບໍ່ມີວຽກທີ່ກຳລັງດຳເນີນການໃນຕອນນີ້',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: activeJobs.length,
                  itemBuilder: (context, index) {
                    final job = activeJobs[index];
                    return BookingCard(
                      booking: job,
                      isTechnicianView: true,
                      onOnTheWay: () async {
                        await bookingProvider.updateStatus(
                          bookingId: job.id,
                          newStatus: BookingStatus.onTheWay,
                          technicianNote: 'ຊ່າງກຳລັງເດີນທາງໄປຫາສະຖານທີ່ຂອງລູກຄ້າ',
                        );
                      },
                      onStartWork: () async {
                        await bookingProvider.updateStatus(
                          bookingId: job.id,
                          newStatus: BookingStatus.inProgress,
                          technicianNote:
                              'ຊ່າງເດີນທາງຮອດໜ້າວຽກ ແລະ ເລີ່ມດຳເນີນການແລ້ວ',
                        );
                      },
                      onCompleteWork: () async {
                        await bookingProvider.updateStatus(
                          bookingId: job.id,
                          newStatus: BookingStatus.completed,
                          technicianNote:
                              'ດຳເນີນການສຳເລັດຮຽບຮ້ອຍ ຂອບໃຈທີ່ໃຊ້ບໍລິການ ProfixLaos',
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('ບັນທຶກການສຳເລັດວຽກຮຽບຮ້ອຍແລ້ວ!'),
                              backgroundColor: AppTheme.successColor,
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
          pastJobs.isEmpty
              ? const _EmptyJobsPlaceholder(
                  text: 'ຍັງບໍ່ມີປະຫວັດວຽກທີ່ສຳເລັດ',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: pastJobs.length,
                  itemBuilder: (context, index) {
                    final pastJob = pastJobs[index];
                    return BookingCard(
                      booking: pastJob,
                      isTechnicianView: true,
                      onPay: () async {
                        await bookingProvider.payForBooking(
                          bookingId: pastJob.id,
                          paymentMethod: pastJob.paymentMethod,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('ຢືນຢັນການຮັບຊຳລະເງິນສົດໜ້າງານສຳເລັດ!'),
                              backgroundColor: AppTheme.successColor,
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
        ],
      ),
    );
  }
}

class _EmptyJobsPlaceholder extends StatelessWidget {
  final String text;

  const _EmptyJobsPlaceholder({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_turned_in_outlined,
            size: 54,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
