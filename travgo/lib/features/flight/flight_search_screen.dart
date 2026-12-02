import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/models/airport_model.dart';
import '../../data/repositories/providers.dart';
import 'widgets/airport_picker_sheet.dart';

/// Flight Search Form: One-Way/Round-Trip, Airport Picker Bottom Sheet,
/// Swap button, Departure/Return Date Picker, Passenger & Cabin Class.
class FlightSearchScreen extends ConsumerStatefulWidget {
  const FlightSearchScreen({super.key});

  @override
  ConsumerState<FlightSearchScreen> createState() => _FlightSearchScreenState();
}

class _FlightSearchScreenState extends ConsumerState<FlightSearchScreen> {
  double _swapTurns = 0;

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(flightSearchQueryProvider);
    final airportsAsync = ref.watch(airportsProvider);
    final airports = airportsAsync.asData?.value ?? const <AirportModel>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Cari Tiket Pesawat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // One-Way / Round-Trip Toggle
          Card(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                children: [
                  Expanded(
                    child: _RouteTypeButton(
                      label: 'Sekali Jalan',
                      selected: !query.isRoundTrip,
                      onTap: () => ref
                          .read(flightSearchQueryProvider.notifier)
                          .update(query.copyWith(isRoundTrip: false)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _RouteTypeButton(
                      label: 'Pulang-Pergi',
                      selected: query.isRoundTrip,
                      onTap: () {
                        final ret = query.returnDate ??
                            query.departureDate.add(const Duration(days: 3));
                        ref.read(flightSearchQueryProvider.notifier).update(
                              query.copyWith(
                                isRoundTrip: true,
                                returnDate: ret.isBefore(query.departureDate)
                                    ? query.departureDate
                                        .add(const Duration(days: 2))
                                    : ret,
                              ),
                            );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Origin & Destination with Swap Button
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  Column(
                    children: [
                      _SelectorTile(
                        icon: Icons.flight_takeoff_rounded,
                        label: 'Dari',
                        value: '${query.originCity} (${query.originCode})',
                        onTap: () async {
                          if (airports.isEmpty) return;
                          final picked = await AirportPickerSheet.show(
                            context,
                            title: 'Pilih Bandara Asal',
                            airports: airports,
                            excludeCode: query.destinationCode,
                          );
                          if (picked != null) {
                            ref.read(flightSearchQueryProvider.notifier).update(
                                  query.copyWith(
                                    originCode: picked.code,
                                    originCity: picked.city,
                                  ),
                                );
                          }
                        },
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(),
                      ),
                      _SelectorTile(
                        icon: Icons.flight_land_rounded,
                        label: 'Ke',
                        value:
                            '${query.destinationCity} (${query.destinationCode})',
                        onTap: () async {
                          if (airports.isEmpty) return;
                          final picked = await AirportPickerSheet.show(
                            context,
                            title: 'Pilih Bandara Tujuan',
                            airports: airports,
                            excludeCode: query.originCode,
                          );
                          if (picked != null) {
                            ref.read(flightSearchQueryProvider.notifier).update(
                                  query.copyWith(
                                    destinationCode: picked.code,
                                    destinationCity: picked.city,
                                  ),
                                );
                          }
                        },
                      ),
                    ],
                  ),
                  Positioned(
                    right: 4,
                    child: Material(
                      color: AppColors.primaryLight,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          setState(() => _swapTurns += 0.5);
                          ref.read(flightSearchQueryProvider.notifier).update(
                                query.copyWith(
                                  originCode: query.destinationCode,
                                  originCity: query.destinationCity,
                                  destinationCode: query.originCode,
                                  destinationCity: query.originCity,
                                ),
                              );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: AnimatedRotation(
                            turns: _swapTurns,
                            duration: const Duration(milliseconds: 240),
                            child: const Icon(
                              Icons.swap_vert_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Departure & Return Date Pickers
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _SelectorTile(
                    icon: Icons.calendar_today_rounded,
                    label: 'Tanggal Berangkat',
                    value: Formatters.formatDateLong(query.departureDate),
                    onTap: () => _pickDate(isReturn: false),
                  ),
                  if (query.isRoundTrip) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(),
                    ),
                    _SelectorTile(
                      icon: Icons.event_available_rounded,
                      label: 'Tanggal Pulang',
                      value: Formatters.formatDateLong(
                        query.returnDate ??
                            query.departureDate.add(const Duration(days: 3)),
                      ),
                      onTap: () => _pickDate(isReturn: true),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Passengers & Cabin Class
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _SelectorTile(
                    icon: Icons.people_outline_rounded,
                    label: 'Penumpang',
                    value: _passengerSummary(
                      query.adults,
                      query.children,
                      query.infants,
                    ),
                    onTap: _showPassengerSheet,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  _SelectorTile(
                    icon: Icons.airline_seat_recline_extra_rounded,
                    label: 'Kelas Kabin',
                    value: query.cabinClass,
                    onTap: _showCabinSheet,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Cari Tiket',
            icon: Icons.search_rounded,
            onPressed: () => context.push('/flight/results'),
          ),
          const SizedBox(height: 16),
          // Quick Popular Routes
          const Text(
            'Rute Populer',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickRouteChip(
                label: 'Jakarta (CGK) → Bali (DPS)',
                onTap: () => _applyQuickRoute('CGK', 'Jakarta', 'DPS', 'Bali (Denpasar)'),
              ),
              _QuickRouteChip(
                label: 'Jakarta (CGK) → Medan (KNO)',
                onTap: () => _applyQuickRoute('CGK', 'Jakarta', 'KNO', 'Medan'),
              ),
              _QuickRouteChip(
                label: 'Jakarta (CGK) → Singapura (SIN)',
                onTap: () => _applyQuickRoute('CGK', 'Jakarta', 'SIN', 'Singapura'),
              ),
              _QuickRouteChip(
                label: 'Jakarta (CGK) → Surabaya (SUB)',
                onTap: () => _applyQuickRoute('CGK', 'Jakarta', 'SUB', 'Surabaya'),
              ),
              _QuickRouteChip(
                label: 'Jakarta (CGK) → Yogyakarta (YIA)',
                onTap: () => _applyQuickRoute('CGK', 'Jakarta', 'YIA', 'Yogyakarta'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _applyQuickRoute(
    String oCode,
    String oCity,
    String dCode,
    String dCity,
  ) {
    final q = ref.read(flightSearchQueryProvider);
    ref.read(flightSearchQueryProvider.notifier).update(
          q.copyWith(
            originCode: oCode,
            originCity: oCity,
            destinationCode: dCode,
            destinationCity: dCity,
          ),
        );
  }

  Future<void> _pickDate({required bool isReturn}) async {
    final query = ref.read(flightSearchQueryProvider);
    final now = DateTime.now();
    final firstDate = isReturn ? query.departureDate : now;
    final initial = isReturn
        ? (query.returnDate != null && !query.returnDate!.isBefore(firstDate)
            ? query.returnDate!
            : firstDate.add(const Duration(days: 2)))
        : (query.departureDate.isBefore(now) ? now : query.departureDate);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;

    if (isReturn) {
      ref
          .read(flightSearchQueryProvider.notifier)
          .update(query.copyWith(returnDate: picked));
    } else {
      final adjustedReturn = query.returnDate != null &&
              query.returnDate!.isBefore(picked)
          ? picked.add(const Duration(days: 2))
          : query.returnDate;
      ref.read(flightSearchQueryProvider.notifier).update(
            query.copyWith(
              departureDate: picked,
              returnDate: adjustedReturn,
            ),
          );
    }
  }

  Future<void> _showPassengerSheet() async {
    final query = ref.read(flightSearchQueryProvider);
    var adults = query.adults;
    var children = query.children;
    var infants = query.infants;

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Jumlah Penumpang',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  _CounterRow(
                    title: 'Dewasa',
                    subtitle: 'Usia 12 tahun ke atas',
                    value: adults,
                    min: 1,
                    max: 7,
                    onChanged: (v) => setSheetState(() {
                      adults = v;
                      if (infants > adults) infants = adults;
                    }),
                  ),
                  const Divider(),
                  _CounterRow(
                    title: 'Anak',
                    subtitle: 'Usia 2 - 11 tahun',
                    value: children,
                    min: 0,
                    max: 6,
                    onChanged: (v) => setSheetState(() => children = v),
                  ),
                  const Divider(),
                  _CounterRow(
                    title: 'Bayi',
                    subtitle: 'Di bawah 2 tahun (maks = Dewasa)',
                    value: infants,
                    min: 0,
                    max: adults,
                    onChanged: (v) => setSheetState(() => infants = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: 'Selesai',
                      onPressed: () {
                        ref.read(flightSearchQueryProvider.notifier).update(
                              query.copyWith(
                                adults: adults,
                                children: children,
                                infants: infants,
                              ),
                            );
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showCabinSheet() async {
    final query = ref.read(flightSearchQueryProvider);
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Kelas Kabin',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              RadioGroup<String>(
                groupValue: query.cabinClass,
                onChanged: (val) {
                  if (val == null) return;
                  ref
                      .read(flightSearchQueryProvider.notifier)
                      .update(query.copyWith(cabinClass: val));
                  Navigator.pop(ctx);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final cls in ['Ekonomi', 'Bisnis'])
                      RadioListTile<String>(
                        value: cls,
                        activeColor: AppColors.primary,
                        title: Text(
                          cls,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          cls == 'Ekonomi'
                              ? 'Tarif hemat dengan kenyamanan standar'
                              : 'Ruang kaki ekstra, lounge & prioritas boarding',
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _passengerSummary(int adults, int children, int infants) {
    final parts = <String>['$adults Dewasa'];
    if (children > 0) parts.add('$children Anak');
    if (infants > 0) parts.add('$infants Bayi');
    return parts.join(', ');
  }
}

class _RouteTypeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RouteTypeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : Theme.of(context).textTheme.bodyMedium?.color,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}

class _SelectorTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SelectorTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _CounterRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
            color: AppColors.primary,
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
          IconButton(
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline_rounded),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _QuickRouteChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickRouteChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: onTap,
    );
  }
}
