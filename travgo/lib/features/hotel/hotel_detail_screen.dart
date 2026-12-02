import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/photo_art_card.dart';
import '../../core/widgets/price_tag.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/saved_traveler_picker_sheet.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/hotel_model.dart';
import '../../data/models/passenger_model.dart';
import '../../data/repositories/providers.dart';

/// Hotel Detail & Room Selection Screen: fullscreen photo gallery, property
/// description, facilities, interactive location map, and room + breakfast picker.
class HotelDetailScreen extends ConsumerStatefulWidget {
  final HotelModel hotel;

  const HotelDetailScreen({super.key, required this.hotel});

  @override
  ConsumerState<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends ConsumerState<HotelDetailScreen> {
  int _photoIndex = 0;
  final Map<String, bool> _breakfastSelection = {};

  @override
  void initState() {
    super.initState();
    for (final room in widget.hotel.rooms) {
      _breakfastSelection[room.id] = room.breakfastIncludedByDefault;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hotel = widget.hotel;
    final query = ref.watch(hotelSearchQueryProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            title: Text(
              hotel.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'hotel-hero-${hotel.id}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      itemCount:
                          hotel.photos.isNotEmpty ? hotel.photos.length : 1,
                      onPageChanged: (i) => setState(() => _photoIndex = i),
                      itemBuilder: (_, idx) {
                        final photo =
                            hotel.photos.isNotEmpty ? hotel.photos[idx] : null;
                        final palette = photo != null
                            ? photo.palette.map(hexToColor).toList()
                            : [hexToColor(hotel.themeColorHex), AppColors.primary];
                        return GestureDetector(
                          onTap: () => _openFullscreenGallery(idx),
                          child: PhotoArtCard(
                            title: photo?.title ?? hotel.name,
                            subtitle: photo?.subtitle ?? hotel.area,
                            palette: palette,
                            icon: idx == 0
                                ? Icons.pool_rounded
                                : idx == 1
                                    ? Icons.king_bed_rounded
                                    : Icons.restaurant_rounded,
                          ),
                        );
                      },
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: InkWell(
                        onTap: () => _openFullscreenGallery(_photoIndex),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.fullscreen_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Galeri ${_photoIndex + 1}/${hotel.photos.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Header Info
                Row(
                  children: [
                    ...List.generate(
                      hotel.starRating,
                      (_) => const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (hotel.isRefundable)
                      const StatusBadge(
                        label: 'Gratis Pembatalan',
                        tone: StatusBadgeTone.success,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  hotel.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hotel.address,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                // Review score banner
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${hotel.reviewScore}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${hotel.reviewLabel} • ${hotel.reviewCount} ulasan',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Jarak ${hotel.distanceFromCenterKm} km dari pusat kota ${hotel.city}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Description
                const Text(
                  'Tentang Properti',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  hotel.description,
                  style: const TextStyle(height: 1.45, fontSize: 13.5),
                ),
                const SizedBox(height: 16),
                // Facilities
                const Text(
                  'Fasilitas Utama',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: hotel.facilities.map((fac) {
                    return Chip(
                      avatar: Icon(
                        _facilityIcon(fac),
                        size: 16,
                        color: AppColors.primary,
                      ),
                      label: Text(fac),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                // Location Map Preview
                const Text(
                  'Lokasi & Tempat Terdekat',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                _LocationMapCard(
                  hotel: hotel,
                  onExpandMap: () => _openInteractiveMap(hotel),
                ),
                const SizedBox(height: 20),
                // Room Selection
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Pilihan Tipe Kamar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${query.nights} Malam, ${query.rooms} Kamar',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...hotel.rooms.map((room) {
                  final includeBreakfast =
                      _breakfastSelection[room.id] ?? false;
                  final nightlyRate = room.pricePerNight +
                      (includeBreakfast && !room.breakfastIncludedByDefault
                          ? room.breakfastPrice
                          : 0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    room.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusBadge(
                                  label: room.isRefundable
                                      ? 'Refundable'
                                      : 'Non-Refundable',
                                  tone: room.isRefundable
                                      ? StatusBadgeTone.success
                                      : StatusBadgeTone.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${room.bedType} • ${room.sizeSqm} m² • Maks ${room.maxGuests} tamu',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: room.amenities
                                  .map(
                                    (a) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? AppColors.darkElevatedSurface
                                            : AppColors.backgroundSurface,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        a,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(),
                            ),
                            if (room.breakfastIncludedByDefault)
                              const Row(
                                children: [
                                  Icon(
                                    Icons.free_breakfast_rounded,
                                    size: 16,
                                    color: AppColors.success,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Sudah termasuk sarapan pagi',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              )
                            else
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                activeThumbColor: AppColors.primary,
                                value: includeBreakfast,
                                onChanged: (val) => setState(
                                  () => _breakfastSelection[room.id] = val,
                                ),
                                title: const Text(
                                  'Tambah Sarapan Pagi',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                ),
                                subtitle: Text(
                                  '+${Formatters.formatIdr(room.breakfastPrice)} /kamar/malam',
                                ),
                              ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: PriceTag(
                                    price: nightlyRate,
                                    suffix: '/malam',
                                    alignment: CrossAxisAlignment.start,
                                  ),
                                ),
                                PrimaryButton(
                                  label: 'Pilih Kamar',
                                  height: 42,
                                  onPressed: () => _openGuestBookingSheet(
                                    room: room,
                                    includeBreakfast: includeBreakfast,
                                    query: query,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  IconData _facilityIcon(String facility) {
    final lower = facility.toLowerCase();
    if (lower.contains('wifi')) return Icons.wifi_rounded;
    if (lower.contains('kolam')) return Icons.pool_rounded;
    if (lower.contains('sarapan')) return Icons.free_breakfast_rounded;
    if (lower.contains('parkir')) return Icons.local_parking_rounded;
    if (lower.contains('gym')) return Icons.fitness_center_rounded;
    if (lower.contains('spa')) return Icons.spa_rounded;
    return Icons.check_circle_outline_rounded;
  }

  void _openFullscreenGallery(int initialIndex) {
    final photos = widget.hotel.photos;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              PageView.builder(
                controller: PageController(initialPage: initialIndex),
                itemCount: photos.isNotEmpty ? photos.length : 1,
                itemBuilder: (_, idx) {
                  final photo = photos.isNotEmpty ? photos[idx] : null;
                  final palette = photo != null
                      ? photo.palette.map(hexToColor).toList()
                      : [
                          hexToColor(widget.hotel.themeColorHex),
                          AppColors.primary,
                        ];
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: PhotoArtCard(
                          title: photo?.title ?? widget.hotel.name,
                          subtitle: photo?.subtitle ?? widget.hotel.address,
                          palette: palette,
                          borderRadius: BorderRadius.circular(16),
                          icon: Icons.apartment_rounded,
                        ),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: 40,
                right: 16,
                child: IconButton(
                  style: IconButton.styleFrom(backgroundColor: Colors.white24),
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openInteractiveMap(HotelModel hotel) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Peta Lokasi • ${hotel.area}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 260,
                width: double.infinity,
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 2.5,
                  child: _StylizedMapCanvas(hotel: hotel, interactiveHint: true),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hotel.address,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Koordinat: ${hotel.latitude.toStringAsFixed(4)}, ${hotel.longitude.toStringAsFixed(4)}',
                      style: Theme.of(context).textTheme.bodySmall,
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

  Future<void> _openGuestBookingSheet({
    required RoomTypeModel room,
    required bool includeBreakfast,
    required HotelSearchQuery query,
  }) async {
    final profile = ref.read(userProfileProvider);
    final formKey = GlobalKey<FormState>();
    final contactNameCtrl = TextEditingController(text: profile.fullName);
    final contactEmailCtrl = TextEditingController(text: profile.email);
    final contactPhoneCtrl = TextEditingController(text: profile.phone);
    final guestNameCtrl = TextEditingController(text: profile.fullName);
    final guestIdCtrl = TextEditingController();

    final baseRoomTotal = room.pricePerNight * query.nights * query.rooms;
    final breakfastTotal =
        (includeBreakfast && !room.breakfastIncludedByDefault)
            ? room.breakfastPrice * query.nights * query.rooms
            : 0;
    final taxFee =
        ((baseRoomTotal + breakfastTotal) * AppConstants.taxAndServiceRate)
            .round();
    final total = baseRoomTotal + breakfastTotal + taxFee;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            14,
            16,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Data Tamu • ${room.name}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final saved =
                              await SavedTravelerPickerSheet.show(ctx);
                          if (saved != null) {
                            guestNameCtrl.text = saved.fullName;
                            guestIdCtrl.text = saved.idNumber;
                          }
                        },
                        icon: const Icon(Icons.flash_on_rounded, size: 16),
                        label: const Text('Autofill'),
                      ),
                    ],
                  ),
                  Text(
                    '${query.nights} Malam • ${query.rooms} Kamar • Total ${Formatters.formatIdr(total)}',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: contactNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pemesan',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama pemesan wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: contactEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email untuk Voucher Hotel',
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Email tidak valid'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: contactPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Telepon',
                    ),
                    validator: (v) => (v == null || v.trim().length < 9)
                        ? 'Nomor telepon tidak valid'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: guestNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Tamu Check-in',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama tamu wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: 'Lanjut Pembayaran (${Formatters.formatIdr(total)})',
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        final draft = CheckoutDraft(
                          type: BookingType.hotel,
                          travelDate: query.checkInDate,
                          endDate: query.checkOutDate,
                          contact: ContactInfo(
                            fullName: contactNameCtrl.text.trim(),
                            email: contactEmailCtrl.text.trim(),
                            phone: contactPhoneCtrl.text.trim(),
                          ),
                          passengers: [
                            PassengerModel(
                              id: 'GUEST-1',
                              title: 'Tn./Ny.',
                              fullName: guestNameCtrl.text.trim(),
                              idNumber: guestIdCtrl.text.trim().isEmpty
                                  ? '-'
                                  : guestIdCtrl.text.trim(),
                              birthDate: '-',
                              passengerType: 'Tamu Utama',
                            ),
                          ],
                          hotel: widget.hotel,
                          selectedRoom: room,
                          roomCount: query.rooms,
                          guestCount: query.guests,
                          includeBreakfast: includeBreakfast ||
                              room.breakfastIncludedByDefault,
                          basePrice: baseRoomTotal,
                          addOnsPrice: breakfastTotal,
                          taxAndServiceFee: taxFee,
                        );
                        Navigator.pop(ctx);
                        context.push('/checkout', extra: draft);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LocationMapCard extends StatelessWidget {
  final HotelModel hotel;
  final VoidCallback onExpandMap;

  const _LocationMapCard({
    required this.hotel,
    required this.onExpandMap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onExpandMap,
            child: SizedBox(
              height: 136,
              width: double.infinity,
              child: Stack(
                children: [
                  _StylizedMapCanvas(hotel: hotel),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 4),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.zoom_out_map_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Buka Peta',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: hotel.nearbyLandmarks
                  .map(
                    (landmark) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 15,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              landmark,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StylizedMapCanvas extends StatelessWidget {
  final HotelModel hotel;
  final bool interactiveHint;

  const _StylizedMapCanvas({
    required this.hotel,
    this.interactiveHint = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDFF2FE), Color(0xFFECFDF5)],
        ),
      ),
      child: Stack(
        children: [
          // Stylized road grid lines
          CustomPaint(
            size: Size.infinite,
            painter: _MapGridPainter(),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 6),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.hotel_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        hotel.area,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.secondaryCta,
                  size: 32,
                ),
              ],
            ),
          ),
          if (interactiveHint)
            const Positioned(
              left: 10,
              top: 10,
              child: Chip(
                label: Text(
                  'Cubit untuk zoom',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 5;
    final subRoadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 2.5;

    canvas.drawLine(
      Offset(0, size.height * 0.35),
      Offset(size.width, size.height * 0.55),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.28, 0),
      Offset(size.width * 0.42, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, 0),
      Offset(size.width * 0.65, size.height),
      subRoadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width, size.height * 0.68),
      subRoadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
