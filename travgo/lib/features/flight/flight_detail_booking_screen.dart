import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/saved_traveler_picker_sheet.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/flight_model.dart';
import '../../data/models/passenger_model.dart';
import '../../data/repositories/providers.dart';
import 'flight_results_screen.dart';
import 'widgets/seat_selection_sheet.dart';

/// Flight Detail & Passenger Booking Form with validation, 1-tap Saved
/// Travelers autofill, Seat Selection Grid, and Travel Insurance add-ons.
class FlightDetailBookingScreen extends ConsumerStatefulWidget {
  final FlightBookingArgs args;

  const FlightDetailBookingScreen({super.key, required this.args});

  @override
  ConsumerState<FlightDetailBookingScreen> createState() =>
      _FlightDetailBookingScreenState();
}

class _FlightDetailBookingScreenState
    extends ConsumerState<FlightDetailBookingScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _contactNameCtrl;
  late final TextEditingController _contactEmailCtrl;
  late final TextEditingController _contactPhoneCtrl;

  late final List<_PassengerFormControllers> _passengerForms;
  List<String> _selectedSeats = [];
  bool _hasInsurance = true;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    final query = ref.read(flightSearchQueryProvider);

    _contactNameCtrl = TextEditingController(text: profile.fullName);
    _contactEmailCtrl = TextEditingController(text: profile.email);
    _contactPhoneCtrl = TextEditingController(text: profile.phone);

    _passengerForms = [];
    for (int i = 0; i < query.adults; i++) {
      _passengerForms.add(_PassengerFormControllers(type: 'Dewasa'));
    }
    for (int i = 0; i < query.children; i++) {
      _passengerForms.add(_PassengerFormControllers(type: 'Anak'));
    }
    for (int i = 0; i < query.infants; i++) {
      _passengerForms.add(_PassengerFormControllers(type: 'Bayi'));
    }
  }

  @override
  void dispose() {
    _contactNameCtrl.dispose();
    _contactEmailCtrl.dispose();
    _contactPhoneCtrl.dispose();
    for (final p in _passengerForms) {
      p.dispose();
    }
    super.dispose();
  }

  int _computeBasePrice(FlightSearchQuery query) {
    final outbound = widget.args.outboundFlight;
    final ret = widget.args.returnFlight;
    final perAdult = outbound.price + (ret?.price ?? 0);
    final perChild = (perAdult * 0.75).round();
    final perInfant = (perAdult * 0.15).round();
    return query.adults * perAdult +
        query.children * perChild +
        query.infants * perInfant;
  }

  int _computeAddOnsPrice(FlightSearchQuery query) {
    final seatsFee = SeatSelectionSheet.calculateSeatsFee(_selectedSeats);
    final insuranceFee = _hasInsurance
        ? query.totalPassengers * AppConstants.travelInsurancePerPassenger
        : 0;
    return seatsFee + insuranceFee;
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(flightSearchQueryProvider);
    final outbound = widget.args.outboundFlight;
    final ret = widget.args.returnFlight;

    final basePrice = _computeBasePrice(query);
    final addOns = _computeAddOnsPrice(query);
    final taxFee =
        ((basePrice + addOns) * AppConstants.taxAndServiceRate).round();
    final total = basePrice + addOns + taxFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail & Data Penumpang')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
          children: [
            _FlightSummaryCard(
              label: ret != null ? 'Penerbangan Pergi' : 'Detail Penerbangan',
              flight: outbound,
              date: query.departureDate,
            ),
            if (ret != null) ...[
              const SizedBox(height: 10),
              _FlightSummaryCard(
                label: 'Penerbangan Pulang',
                flight: ret,
                date: query.returnDate ??
                    query.departureDate.add(const Duration(days: 3)),
              ),
            ],
            const SizedBox(height: 14),
            // Contact Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Data Pemesan (Untuk E-Ticket)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            final p = ref.read(userProfileProvider);
                            setState(() {
                              _contactNameCtrl.text = p.fullName;
                              _contactEmailCtrl.text = p.email;
                              _contactPhoneCtrl.text = p.phone;
                            });
                          },
                          child: const Text('Isi Profil'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _contactNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap Pemesan',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama pemesan wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _contactEmailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email wajib diisi';
                        }
                        if (!v.contains('@') || !v.contains('.')) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _contactPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Telepon / WhatsApp',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().length < 9)
                          ? 'Masukkan nomor telepon yang valid'
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Passenger Forms
            for (int i = 0; i < _passengerForms.length; i++) ...[
              _buildPassengerCard(i, _passengerForms[i]),
              const SizedBox(height: 12),
            ],
            // Add-ons: Seat Selection & Travel Insurance
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tambahan Perjalanan (Add-ons)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primaryLight,
                        child: Icon(
                          Icons.event_seat_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      title: const Text(
                        'Pilih Kursi Pesawat',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        _selectedSeats.isEmpty
                            ? 'Kursi acak gratis, atau pilih posisi favoritmu'
                            : 'Kursi dipilih: ${_selectedSeats.join(', ')} (+${Formatters.formatIdr(SeatSelectionSheet.calculateSeatsFee(_selectedSeats))})',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        final picked = await SeatSelectionSheet.show(
                          context,
                          passengerCount: query.totalSeatedPassengers,
                          initialSeats: _selectedSeats,
                        );
                        if (picked != null) {
                          setState(() => _selectedSeats = picked);
                        }
                      },
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.primary,
                      value: _hasInsurance,
                      onChanged: (v) => setState(() => _hasInsurance = v),
                      secondary: const CircleAvatar(
                        backgroundColor: AppColors.successLight,
                        child: Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.success,
                        ),
                      ),
                      title: const Text(
                        'Asuransi Perjalanan TravGo Protect',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Perlindungan keterlambatan & bagasi (${Formatters.formatIdr(AppConstants.travelInsurancePerPassenger)}/penumpang)',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
                      'Total Estimasi (termasuk pajak)',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      Formatters.formatIdr(total),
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
                onPressed: () => _proceedToCheckout(
                  query: query,
                  basePrice: basePrice,
                  addOnsPrice: addOns,
                  taxFee: taxFee,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPassengerCard(int index, _PassengerFormControllers ctrl) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Penumpang ${index + 1} (${ctrl.type})',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () async {
                    final saved = await SavedTravelerPickerSheet.show(context);
                    if (saved != null) {
                      setState(() {
                        ctrl.title = saved.title;
                        ctrl.nameCtrl.text = saved.fullName;
                        ctrl.idCtrl.text = saved.idNumber;
                        ctrl.birthCtrl.text = saved.birthDate;
                        ctrl.nationalityCtrl.text = saved.nationality;
                      });
                    }
                  },
                  icon: const Icon(Icons.flash_on_rounded, size: 16),
                  label: const Text('Autofill'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: ctrl.title,
              decoration: const InputDecoration(labelText: 'Titel'),
              items: const ['Tn.', 'Ny.', 'Nn.']
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => ctrl.title = v ?? 'Tn.'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: ctrl.nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap (sesuai KTP/Paspor)',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama penumpang wajib diisi'
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: ctrl.idCtrl,
              decoration: const InputDecoration(
                labelText: 'NIK / Nomor Paspor',
              ),
              validator: (v) => (v == null || v.trim().length < 6)
                  ? 'NIK / Nomor Paspor minimal 6 karakter'
                  : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: ctrl.birthCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Lahir',
                      hintText: '12 Mei 1994',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Wajib diisi'
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: ctrl.nationalityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Kewarganegaraan',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Wajib diisi'
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _proceedToCheckout({
    required FlightSearchQuery query,
    required int basePrice,
    required int addOnsPrice,
    required int taxFee,
  }) {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon lengkapi seluruh data pemesan dan penumpang.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final passengers = _passengerForms
        .asMap()
        .entries
        .map(
          (entry) => PassengerModel(
            id: 'PAX-${entry.key + 1}',
            title: entry.value.title,
            fullName: entry.value.nameCtrl.text.trim(),
            idNumber: entry.value.idCtrl.text.trim(),
            birthDate: entry.value.birthCtrl.text.trim(),
            nationality: entry.value.nationalityCtrl.text.trim(),
            passengerType: entry.value.type,
          ),
        )
        .toList();

    final draft = CheckoutDraft(
      type: BookingType.flight,
      travelDate: query.departureDate,
      endDate: query.isRoundTrip ? query.returnDate : null,
      contact: ContactInfo(
        fullName: _contactNameCtrl.text.trim(),
        email: _contactEmailCtrl.text.trim(),
        phone: _contactPhoneCtrl.text.trim(),
      ),
      passengers: passengers,
      outboundFlight: widget.args.outboundFlight,
      returnFlight: widget.args.returnFlight,
      selectedSeats: _selectedSeats,
      hasInsurance: _hasInsurance,
      basePrice: basePrice,
      addOnsPrice: addOnsPrice,
      taxAndServiceFee: taxFee,
    );

    context.push('/checkout', extra: draft);
  }
}

class _FlightSummaryCard extends StatelessWidget {
  final String label;
  final FlightModel flight;
  final DateTime date;

  const _FlightSummaryCard({
    required this.label,
    required this.flight,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(label: label, tone: StatusBadgeTone.info),
                const Spacer(),
                Text(
                  Formatters.formatDateShort(date),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Hero(
                  tag: 'flight-badge-${flight.id}',
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        flight.airlineCode,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${flight.originCity} (${flight.originCode}) → ${flight.destinationCity} (${flight.destinationCode})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      Text(
                        '${flight.airline} • ${flight.flightNumber} • ${flight.departureTime} - ${flight.arrivalTime}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: 'Bagasi ${flight.baggageKg} kg',
                  tone: StatusBadgeTone.info,
                  icon: Icons.luggage_outlined,
                ),
                StatusBadge(
                  label: flight.isRefundable ? 'Bisa Refund' : 'Non-Refundable',
                  tone: flight.isRefundable
                      ? StatusBadgeTone.success
                      : StatusBadgeTone.warning,
                ),
                if (flight.isReschedulable)
                  const StatusBadge(
                    label: 'Bisa Reschedule',
                    tone: StatusBadgeTone.success,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PassengerFormControllers {
  final String type;
  String title = 'Tn.';
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController idCtrl = TextEditingController();
  final TextEditingController birthCtrl = TextEditingController();
  final TextEditingController nationalityCtrl =
      TextEditingController(text: 'Indonesia');

  _PassengerFormControllers({required this.type});

  void dispose() {
    nameCtrl.dispose();
    idCtrl.dispose();
    birthCtrl.dispose();
    nationalityCtrl.dispose();
  }
}
