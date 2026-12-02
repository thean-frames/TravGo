import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/providers.dart';

/// Payment Instruction & Simulation Screen: countdown timer, mock VA / QRIS
/// details, and "Simulasi Bayar Sekarang" action that issues E-Ticket.
class PaymentInstructionScreen extends ConsumerStatefulWidget {
  final String bookingId;

  const PaymentInstructionScreen({super.key, required this.bookingId});

  @override
  ConsumerState<PaymentInstructionScreen> createState() =>
      _PaymentInstructionScreenState();
}

class _PaymentInstructionScreenState
    extends ConsumerState<PaymentInstructionScreen> {
  static const int _initialSeconds = 15 * 60;
  late int _secondsRemaining;
  Timer? _timer;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = _initialSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(bookingsProvider);
    final booking =
        bookings.where((b) => b.id == widget.bookingId).firstOrNull;

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Instruksi Pembayaran')),
        body: const Center(child: Text('Data pesanan tidak ditemukan.')),
      );
    }

    final isQris = booking.paymentMethodName.toUpperCase().contains('QRIS');

    return Scaffold(
      appBar: AppBar(title: const Text('Selesaikan Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Countdown Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warningLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.timer_outlined,
                  color: Color(0xFFB45309),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Selesaikan pembayaran dalam',
                    style: TextStyle(
                      color: Color(0xFF92400E),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB45309),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    Formatters.formatCountdown(_secondsRemaining),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Payment Details Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          booking.paymentMethodName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const StatusBadge(
                        label: 'Menunggu Pembayaran',
                        tone: StatusBadgeTone.warning,
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  if (isQris) ...[
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: QrImageView(
                          data:
                              'TRAVGO-QRIS:${booking.paymentNumber}:${booking.totalPrice}',
                          size: 168,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'ID Transaksi: ${booking.paymentNumber}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'Nomor Virtual Account / Referensi',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            booking.paymentNumber,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: booking.paymentNumber),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Nomor pembayaran disalin!'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 15),
                          label: const Text('Salin'),
                        ),
                      ],
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  Text(
                    'Total Pembayaran',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.formatIdr(booking.totalPrice),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondaryCta,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Booking Info Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Pesanan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    booking.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (booking.subtitle.isNotEmpty)
                    Text(
                      booking.subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    'Tanggal: ${Formatters.formatDateLong(booking.travelDate)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Simulasi Bayar Sekarang',
            icon: Icons.check_circle_outline_rounded,
            isLoading: _isProcessing,
            onPressed: () => _simulatePaymentSuccess(booking),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Bayar Nanti (Lihat di Pesanan Saya)',
            variant: PrimaryButtonVariant.outline,
            onPressed: () => context.go('/bookings'),
          ),
        ],
      ),
    );
  }

  Future<void> _simulatePaymentSuccess(BookingModel booking) async {
    setState(() => _isProcessing = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final pnr = booking.pnrCode.isNotEmpty
        ? booking.pnrCode
        : Formatters.generatePnrCode();
    await ref.read(bookingsProvider.notifier).markAsPaid(booking.id, pnr);

    if (!mounted) return;
    setState(() => _isProcessing = false);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.successLight,
                child: Icon(
                  Icons.check_rounded,
                  size: 38,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Pembayaran Lunas!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'E-Ticket kamu sudah terbit dengan kode PNR $pnr.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/bookings');
              },
              child: const Text('Pesanan Saya'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/bookings/ticket/${booking.id}');
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Lihat E-Ticket'),
            ),
          ],
        );
      },
    );
  }
}
