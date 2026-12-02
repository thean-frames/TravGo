import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/repositories/providers.dart';

/// Hotel Search Form: destination city/property input, check-in/out dates with
/// automatic night count, and guest/room Bottom Sheet.
class HotelSearchScreen extends ConsumerStatefulWidget {
  const HotelSearchScreen({super.key});

  @override
  ConsumerState<HotelSearchScreen> createState() => _HotelSearchScreenState();
}

class _HotelSearchScreenState extends ConsumerState<HotelSearchScreen> {
  late final TextEditingController _destController;

  @override
  void initState() {
    super.initState();
    _destController = TextEditingController(
      text: ref.read(hotelSearchQueryProvider).destination,
    );
  }

  @override
  void dispose() {
    _destController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(hotelSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cari Hotel & Penginapan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kota Tujuan atau Nama Properti',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _destController,
                    onChanged: (val) => ref
                        .read(hotelSearchQueryProvider.notifier)
                        .update(query.copyWith(destination: val)),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Bali, Jakarta, Yogyakarta, Kempinski',
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.primary,
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Pilih Kota Populer',
                        icon: const Icon(Icons.list_alt_rounded),
                        onPressed: _showCityPickerSheet,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ...AppConstants.popularCities,
                      'Surabaya',
                    ].map((city) {
                      final active = _destController.text.toLowerCase() ==
                          city.toLowerCase();
                      return ChoiceChip(
                        label: Text(city),
                        selected: active,
                        onSelected: (_) {
                          _destController.text = city;
                          ref
                              .read(hotelSearchQueryProvider.notifier)
                              .update(query.copyWith(destination: city));
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Check-in & Check-out Dates with automatic nights calculation
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _DateFieldTile(
                          label: 'Check-in',
                          dateText: Formatters.formatDateShort(
                            query.checkInDate,
                          ),
                          onTap: () => _pickDate(isCheckOut: false),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${query.nights} Malam',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _DateFieldTile(
                          label: 'Check-out',
                          dateText: Formatters.formatDateShort(
                            query.checkOutDate,
                          ),
                          alignEnd: true,
                          onTap: () => _pickDate(isCheckOut: true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Guests & Rooms
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: const Icon(
                Icons.meeting_room_outlined,
                color: AppColors.primary,
              ),
              title: const Text(
                'Tamu & Kamar',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              subtitle: Text(
                '${query.rooms} Kamar, ${query.guests} Tamu',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              trailing: const Icon(Icons.keyboard_arrow_down_rounded),
              onTap: _showGuestRoomSheet,
            ),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Cari Hotel',
            icon: Icons.search_rounded,
            onPressed: () {
              ref.read(hotelSearchQueryProvider.notifier).update(
                    query.copyWith(destination: _destController.text.trim()),
                  );
              context.push('/hotel/results');
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate({required bool isCheckOut}) async {
    final query = ref.read(hotelSearchQueryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = isCheckOut
        ? query.checkInDate.add(const Duration(days: 1))
        : today;
    final initial = isCheckOut
        ? (query.checkOutDate.isBefore(firstDate)
            ? firstDate
            : query.checkOutDate)
        : (query.checkInDate.isBefore(today) ? today : query.checkInDate);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null) return;

    if (isCheckOut) {
      ref
          .read(hotelSearchQueryProvider.notifier)
          .update(query.copyWith(checkOutDate: picked));
    } else {
      final nextOut = !query.checkOutDate.isAfter(picked)
          ? picked.add(const Duration(days: 1))
          : query.checkOutDate;
      ref.read(hotelSearchQueryProvider.notifier).update(
            query.copyWith(checkInDate: picked, checkOutDate: nextOut),
          );
    }
  }

  Future<void> _showCityPickerSheet() async {
    final cities = [
      'Bali',
      'Jakarta',
      'Yogyakarta',
      'Singapura',
      'Surabaya',
      'Semua',
    ];
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          itemCount: cities.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (_, idx) {
            final city = cities[idx];
            return ListTile(
              leading: const Icon(
                Icons.location_city_rounded,
                color: AppColors.primary,
              ),
              title: Text(
                city == 'Semua' ? 'Semua Destinasi' : city,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                final val = city == 'Semua' ? '' : city;
                _destController.text = val;
                final q = ref.read(hotelSearchQueryProvider);
                ref
                    .read(hotelSearchQueryProvider.notifier)
                    .update(q.copyWith(destination: val));
                Navigator.pop(ctx);
              },
            );
          },
        );
      },
    );
  }

  Future<void> _showGuestRoomSheet() async {
    final query = ref.read(hotelSearchQueryProvider);
    var rooms = query.rooms;
    var guests = query.guests;

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Jumlah Kamar & Tamu',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  _GuestCounter(
                    label: 'Kamar',
                    value: rooms,
                    min: 1,
                    max: 5,
                    onChanged: (v) => setSheetState(() {
                      rooms = v;
                      if (guests < rooms) guests = rooms;
                    }),
                  ),
                  const Divider(),
                  _GuestCounter(
                    label: 'Tamu',
                    value: guests,
                    min: 1,
                    max: 12,
                    onChanged: (v) => setSheetState(() => guests = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: 'Terapkan',
                      onPressed: () {
                        ref.read(hotelSearchQueryProvider.notifier).update(
                              query.copyWith(rooms: rooms, guests: guests),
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
}

class _DateFieldTile extends StatelessWidget {
  final String label;
  final String dateText;
  final VoidCallback onTap;
  final bool alignEnd;

  const _DateFieldTile({
    required this.label,
    required this.dateText,
    required this.onTap,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Column(
          crossAxisAlignment:
              alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 3),
            Text(
              dateText,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestCounter extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _GuestCounter({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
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
