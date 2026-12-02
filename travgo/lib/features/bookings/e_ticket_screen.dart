import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/providers.dart';

/// Digital E-Ticket / Hotel Voucher screen with 6-character PNR Code,
/// passenger/schedule details, and interactive QR Code via qr_flutter.
class ETicketScreen extends ConsumerWidget {
  final String bookingId;

  const ETicketScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    final booking = bookings.where((b) => b.id == bookingId).firstOrNull;

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('E-Ticket Digital')),
        body: const Center(child: Text('E-Ticket tidak ditemukan.')),
      );
    }

    final qrPayload = jsonEncode({
      'app': 'TravGo',
      'pnr': booking.pnrCode,
      'type': booking.type.name,
      'title': booking.title,
      'date': booking.travelDate.toIso8601String(),
      'pax': booking.passengers.map((p) => p.displayName).toList(),
    });

    final isFlight = booking.type == BookingType.flight;

    return Scaffold(
      appBar: AppBar(
        title: Text(isFlight ? 'E-Ticket Pesawat' : 'Voucher Hotel'),
        actions: [
          IconButton(
            tooltip: 'Bagikan / Simpan',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'E-Ticket ${booking.pnrCode} siap disimpan/dibagikan.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Brand Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: AppColors.primary,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isFlight
                              ? 'TRAVGO BOARDING PASS / E-TICKET'
                              : 'TRAVGO HOTEL VOUCHER',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      StatusBadge(
                        label: booking.status == BookingStatus.completed
                            ? 'Selesai'
                            : 'Lunas',
                        tone: StatusBadgeTone.success,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // PNR Code Banner
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kode Booking (PNR)',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                booking.pnrCode,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.2,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: booking.pnrCode),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Kode PNR ${booking.pnrCode} disalin!',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 15),
                            label: const Text('Salin PNR'),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: _DashedDivider(),
                      ),
                      if (isFlight && booking.outboundFlight != null)
                        _buildFlightDetails(context, booking)
                      else if (booking.hotel != null)
                        _buildHotelDetails(context, booking),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: _DashedDivider(),
                      ),
                      // Passenger / Guest Identities
                      Text(
                        isFlight ? 'Data Penumpang' : 'Tamu Terdaftar',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...booking.passengers.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final p = entry.value;
                        final seat = idx < booking.selectedSeats.length
                            ? booking.selectedSeats[idx]
                            : null;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${idx + 1}. ${p.displayName} (${p.passengerType})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (seat != null)
                                StatusBadge(
                                  label: 'Kursi $seat',
                                  tone: StatusBadgeTone.info,
                                ),
                            ],
                          ),
                        );
                      }),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: _DashedDivider(),
                      ),
                      // Interactive QR Code
                      Center(
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () =>
                                  _showExpandedQrDialog(context, booking, qrPayload),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: QrImageView(
                                  data: qrPayload,
                                  size: 176,
                                  eyeStyle: const QrEyeStyle(
                                    eyeShape: QrEyeShape.square,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Ketuk QR Code untuk memperbesar saat check-in',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (booking.status == BookingStatus.active)
            OutlinedButton.icon(
              onPressed: () async {
                await ref
                    .read(bookingsProvider.notifier)
                    .markAsCompleted(booking.id);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pesanan dipindahkan ke Riwayat Selesai.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.task_alt_rounded),
              label: const Text('Tandai Perjalanan Selesai'),
            ),
        ],
      ),
    );
  }

  Widget _buildFlightDetails(BuildContext context, BookingModel booking) {
    final f = booking.outboundFlight!;
    final ret = booking.returnFlight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FlightLegBlock(
          label: ret != null ? 'Keberangkatan' : 'Jadwal Penerbangan',
          airline: '${f.airline} (${f.flightNumber})',
          date: Formatters.formatDateLong(booking.travelDate),
          originCode: f.originCode,
          originCity: f.originCity,
          depTime: f.departureTime,
          destCode: f.destinationCode,
          destCity: f.destinationCity,
          arrTime: f.arrivalTime,
          duration: Formatters.formatDuration(f.durationMinutes),
          extraInfo: 'Kelas ${f.cabinClass} • Bagasi ${f.baggageKg} kg',
        ),
        if (ret != null) ...[
          const SizedBox(height: 14),
          _FlightLegBlock(
            label: 'Kepulangan',
            airline: '${ret.airline} (${ret.flightNumber})',
            date: Formatters.formatDateLong(
              booking.endDate ?? booking.travelDate,
            ),
            originCode: ret.originCode,
            originCity: ret.originCity,
            depTime: ret.departureTime,
            destCode: ret.destinationCode,
            destCity: ret.destinationCity,
            arrTime: ret.arrivalTime,
            duration: Formatters.formatDuration(ret.durationMinutes),
            extraInfo: 'Kelas ${ret.cabinClass} • Bagasi ${ret.baggageKg} kg',
          ),
        ],
      ],
    );
  }

  Widget _buildHotelDetails(BuildContext context, BookingModel booking) {
    final hotel = booking.hotel!;
    final room = booking.selectedRoom!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hotel.name,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 3),
        Text(
          hotel.address,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Check-in', style: Theme.of(context).textTheme.bodySmall),
                  Text(
                    Formatters.formatDateShort(booking.travelDate),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Text('Mulai 14:00', style: TextStyle(fontSize: 11.5)),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Check-out', style: Theme.of(context).textTheme.bodySmall),
                  Text(
                    Formatters.formatDateShort(
                      booking.endDate ?? booking.travelDate,
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Text('Maks 12:00', style: TextStyle(fontSize: 11.5)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            StatusBadge(
              label: '${room.name} (${booking.roomCount} Kamar)',
              tone: StatusBadgeTone.info,
            ),
            StatusBadge(
              label: booking.includeBreakfast
                  ? 'Termasuk Sarapan'
                  : 'Tanpa Sarapan',
              tone: booking.includeBreakfast
                  ? StatusBadgeTone.success
                  : StatusBadgeTone.warning,
            ),
          ],
        ),
      ],
    );
  }

  void _showExpandedQrDialog(
    BuildContext context,
    BookingModel booking,
    String qrPayload,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('QR E-Ticket • ${booking.pnrCode}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: QrImageView(data: qrPayload, size: 230),
            ),
            const SizedBox(height: 10),
            Text(
              booking.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _FlightLegBlock extends StatelessWidget {
  final String label;
  final String airline;
  final String date;
  final String originCode;
  final String originCity;
  final String depTime;
  final String destCode;
  final String destCity;
  final String arrTime;
  final String duration;
  final String extraInfo;

  const _FlightLegBlock({
    required this.label,
    required this.airline,
    required this.date,
    required this.originCode,
    required this.originCity,
    required this.depTime,
    required this.destCode,
    required this.destCity,
    required this.arrTime,
    required this.duration,
    required this.extraInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label • $date',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          airline,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  originCode,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  depTime,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Text(originCity, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            Expanded(
              child: Column(
                children: [
                  Text(duration, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.flight_takeoff_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  destCode,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  arrTime,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Text(destCity, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(extraInfo, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 10).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: 5,
              height: 1.2,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkBorder
                  : AppColors.border,
            ),
          ),
        );
      },
    );
  }
}
