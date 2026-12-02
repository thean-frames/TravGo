import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/providers.dart';

/// My Bookings Screen: 3 tabs (Aktif, Menunggu Pembayaran, Riwayat Selesai)
/// backed by Hive local persistence.
class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allBookings = ref.watch(bookingsProvider);
    final active =
        allBookings.where((b) => b.status == BookingStatus.active).toList();
    final pending = allBookings
        .where((b) => b.status == BookingStatus.pendingPayment)
        .toList();
    final completed =
        allBookings.where((b) => b.status == BookingStatus.completed).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pesanan Saya'),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppColors.secondaryCta,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Aktif (${active.length})'),
              Tab(text: 'Menunggu (${pending.length})'),
              Tab(text: 'Selesai (${completed.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BookingsTabList(
              items: active,
              emptyIcon: Icons.confirmation_number_outlined,
              emptyTitle: 'Belum ada E-Ticket aktif',
              emptySubtitle:
                  'Pesan tiket pesawat atau hotel untuk melihat e-ticket terbit di sini.',
            ),
            _BookingsTabList(
              items: pending,
              emptyIcon: Icons.payments_outlined,
              emptyTitle: 'Tidak ada tagihan tertunda',
              emptySubtitle:
                  'Pesanan yang menunggu pembayaran akan muncul di tab ini.',
            ),
            _BookingsTabList(
              items: completed,
              emptyIcon: Icons.history_rounded,
              emptyTitle: 'Belum ada riwayat perjalanan',
              emptySubtitle: 'Perjalanan yang telah selesai tercatat di sini.',
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingsTabList extends StatelessWidget {
  final List<BookingModel> items;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;

  const _BookingsTabList({
    required this.items,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(emptyIcon, size: 54, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(
                emptyTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final booking = items[index];
        return _BookingCard(booking: booking);
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;

  const _BookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final isFlight = booking.type == BookingType.flight;
    final (badgeLabel, badgeTone) = switch (booking.status) {
      BookingStatus.active => ('Lunas • E-Ticket Terbit', StatusBadgeTone.success),
      BookingStatus.pendingPayment => (
          'Menunggu Pembayaran',
          StatusBadgeTone.warning,
        ),
      BookingStatus.completed => ('Riwayat Selesai', StatusBadgeTone.info),
    };

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (booking.status == BookingStatus.pendingPayment) {
            context.push('/checkout/payment/${booking.id}');
          } else {
            context.push('/bookings/ticket/${booking.id}');
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: isFlight
                        ? AppColors.primaryLight
                        : AppColors.secondaryCtaLight,
                    child: Icon(
                      isFlight ? Icons.flight_rounded : Icons.hotel_rounded,
                      size: 18,
                      color: isFlight
                          ? AppColors.primary
                          : AppColors.secondaryCta,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isFlight ? 'Tiket Pesawat' : 'Hotel & Penginapan',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          'PNR: ${booking.pnrCode}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(label: badgeLabel, tone: badgeTone),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(),
              ),
              Text(
                booking.title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (booking.subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  booking.subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    Formatters.formatDateShort(booking.travelDate),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    Formatters.formatIdr(booking.totalPrice),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondaryCta,
                      fontSize: 14.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: booking.status == BookingStatus.pendingPayment
                    ? FilledButton.icon(
                        onPressed: () =>
                            context.push('/checkout/payment/${booking.id}'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondaryCta,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.payment_rounded, size: 16),
                        label: const Text(
                          'Bayar Sekarang',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      )
                    : OutlinedButton.icon(
                        onPressed: () =>
                            context.push('/bookings/ticket/${booking.id}'),
                        icon: const Icon(Icons.qr_code_rounded, size: 16),
                        label: Text(
                          booking.status == BookingStatus.active
                              ? 'Lihat E-Ticket'
                              : 'Lihat Voucher',
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
