import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/providers.dart';

/// Mock Checkout Screen: Price breakdown, local promo code validation, and
/// payment method selection (Virtual Account, E-Wallet, Credit Card).
class CheckoutScreen extends ConsumerStatefulWidget {
  final CheckoutDraft draft;

  const CheckoutScreen({super.key, required this.draft});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final TextEditingController _promoCtrl = TextEditingController();
  PromoBannerItem? _appliedPromo;
  String? _promoFeedback;
  bool _promoSuccess = false;
  PaymentMethodOption _selectedPayment = AppConstants.paymentMethods.first;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  void _applyPromoCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() {
        _appliedPromo = null;
        _promoFeedback = null;
        _promoSuccess = false;
      });
      return;
    }

    final match = AppConstants.promos
        .where((p) => p.code.toUpperCase() == code)
        .firstOrNull;

    if (match == null) {
      setState(() {
        _appliedPromo = null;
        _promoSuccess = false;
        _promoFeedback = 'Kode promo "$code" tidak ditemukan.';
      });
      return;
    }

    final bookingTypeKey =
        widget.draft.type == BookingType.flight ? 'flight' : 'hotel';
    if (match.applicableType != 'all' &&
        match.applicableType != bookingTypeKey) {
      setState(() {
        _appliedPromo = null;
        _promoSuccess = false;
        _promoFeedback =
            'Kode $code hanya berlaku untuk pemesanan ${match.applicableType == 'flight' ? 'Tiket Pesawat' : 'Hotel'}.';
      });
      return;
    }

    if (widget.draft.subtotalBeforeDiscount < match.minTransaction) {
      setState(() {
        _appliedPromo = null;
        _promoSuccess = false;
        _promoFeedback =
            'Minimal transaksi ${Formatters.formatIdr(match.minTransaction)} untuk kode $code.';
      });
      return;
    }

    setState(() {
      _appliedPromo = match;
      _promoCtrl.text = match.code;
      _promoSuccess = true;
      _promoFeedback =
          'Promo ${match.code} diterapkan! Hemat ${Formatters.formatIdr(match.discountAmount)}.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final discount = _appliedPromo?.discountAmount ?? 0;
    final finalTotal =
        (draft.subtotalBeforeDiscount - discount).clamp(0, 999999999);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout & Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _buildOrderSummaryCard(draft),
          const SizedBox(height: 12),
          // Promo Code Box
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kode Promo',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'Masukkan kode (mis. TRAVGO50)',
                            prefixIcon: Icon(Icons.local_offer_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => _applyPromoCode(_promoCtrl.text),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Pakai',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  if (_promoFeedback != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _promoFeedback!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color:
                            _promoSuccess ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: AppConstants.promos.map((p) {
                      return ActionChip(
                        avatar: const Icon(Icons.confirmation_num_outlined,
                            size: 15),
                        label: Text(
                          '${p.code} (-${Formatters.formatCompactIdr(p.discountAmount)})',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        onPressed: () => _applyPromoCode(p.code),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Price Breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rincian Harga',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  _PriceRow(
                    label: draft.type == BookingType.flight
                        ? 'Harga Tiket (${draft.passengers.length} penumpang)'
                        : 'Harga Kamar (${draft.roomCount} kamar)',
                    amount: draft.basePrice,
                  ),
                  if (draft.addOnsPrice > 0)
                    _PriceRow(
                      label: draft.type == BookingType.flight
                          ? 'Add-ons (Kursi & Asuransi)'
                          : 'Tambahan Sarapan',
                      amount: draft.addOnsPrice,
                    ),
                  _PriceRow(
                    label: 'Pajak & Biaya Layanan (5%)',
                    amount: draft.taxAndServiceFee,
                  ),
                  if (discount > 0)
                    _PriceRow(
                      label: 'Diskon Promo (${_appliedPromo!.code})',
                      amount: -discount,
                      highlightColor: AppColors.success,
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Tagihan',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                        ),
                      ),
                      Text(
                        Formatters.formatIdr(finalTotal),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: AppColors.secondaryCta,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Payment Methods
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih Metode Pembayaran',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  RadioGroup<String>(
                    groupValue: _selectedPayment.id,
                    onChanged: (selectedId) {
                      if (selectedId == null) return;
                      final match = AppConstants.paymentMethods
                          .where((m) => m.id == selectedId)
                          .firstOrNull;
                      if (match != null) {
                        setState(() => _selectedPayment = match);
                      }
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final category in [
                          'Virtual Account',
                          'E-Wallet',
                          'Kartu Kredit',
                        ]) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 4),
                            child: Text(
                              category,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          ...AppConstants.paymentMethods
                              .where((m) => m.category == category)
                              .map(
                                (method) => RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  value: method.id,
                                  activeColor: AppColors.primary,
                                  secondary: Icon(
                                    method.icon,
                                    color: AppColors.primary,
                                  ),
                                  title: Text(
                                    method.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  subtitle: Text(method.subtitle),
                                ),
                              ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkBorder
                    : AppColors.border,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedPayment.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      Formatters.formatIdr(finalTotal),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondaryCta,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              PrimaryButton(
                label: 'Lanjut Pembayaran',
                onPressed: () => _createPendingBooking(finalTotal, discount),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummaryCard(CheckoutDraft draft) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(
                  label: draft.type == BookingType.flight
                      ? 'Tiket Pesawat'
                      : 'Voucher Hotel',
                  tone: StatusBadgeTone.info,
                  icon: draft.type == BookingType.flight
                      ? Icons.flight_rounded
                      : Icons.hotel_rounded,
                ),
                const Spacer(),
                Text(
                  Formatters.formatDateShort(draft.travelDate),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (draft.type == BookingType.flight &&
                draft.outboundFlight != null) ...[
              Text(
                '${draft.outboundFlight!.originCity} (${draft.outboundFlight!.originCode}) → ${draft.outboundFlight!.destinationCity} (${draft.outboundFlight!.destinationCode})',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${draft.outboundFlight!.airline} (${draft.outboundFlight!.flightNumber}) • ${draft.outboundFlight!.departureTime} - ${draft.outboundFlight!.arrivalTime}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (draft.returnFlight != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'Pulang: ${draft.returnFlight!.airline} (${draft.returnFlight!.flightNumber}) • ${Formatters.formatDateShort(draft.endDate ?? draft.travelDate)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              if (draft.selectedSeats.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Kursi dipilih: ${draft.selectedSeats.join(', ')}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ] else if (draft.hotel != null && draft.selectedRoom != null) ...[
              Text(
                draft.hotel!.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${draft.selectedRoom!.name} • ${draft.roomCount} Kamar • ${draft.guestCount} Tamu',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Check-in ${Formatters.formatDateDayMonth(draft.travelDate)} - Check-out ${Formatters.formatDateDayMonth(draft.endDate ?? draft.travelDate)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _createPendingBooking(int finalTotal, int discount) async {
    final draft = widget.draft;
    final id = 'BK-${DateTime.now().millisecondsSinceEpoch}';
    final booking = BookingModel(
      id: id,
      pnrCode: Formatters.generatePnrCode(),
      type: draft.type,
      status: BookingStatus.pendingPayment,
      createdAt: DateTime.now(),
      travelDate: draft.travelDate,
      endDate: draft.endDate,
      contact: draft.contact,
      passengers: draft.passengers,
      outboundFlight: draft.outboundFlight,
      returnFlight: draft.returnFlight,
      selectedSeats: draft.selectedSeats,
      hasInsurance: draft.hasInsurance,
      hotel: draft.hotel,
      selectedRoom: draft.selectedRoom,
      roomCount: draft.roomCount,
      guestCount: draft.guestCount,
      includeBreakfast: draft.includeBreakfast,
      basePrice: draft.basePrice,
      addOnsPrice: draft.addOnsPrice,
      taxAndServiceFee: draft.taxAndServiceFee,
      discountAmount: discount,
      promoCode: _appliedPromo?.code,
      totalPrice: finalTotal,
      paymentMethodName: _selectedPayment.name,
      paymentNumber:
          Formatters.generateMockPaymentNumber(_selectedPayment.mockPrefix),
    );

    await ref.read(bookingsProvider.notifier).addOrUpdateBooking(booking);
    if (!mounted) return;
    context.pushReplacement('/checkout/payment/${booking.id}');
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final int amount;
  final Color? highlightColor;

  const _PriceRow({
    required this.label,
    required this.amount,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = amount < 0
        ? '-${Formatters.formatIdr(amount.abs())}'
        : Formatters.formatIdr(amount);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: highlightColor,
                  ),
            ),
          ),
          Text(
            formatted,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: highlightColor,
            ),
          ),
        ],
      ),
    );
  }
}
