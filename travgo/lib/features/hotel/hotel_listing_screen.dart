import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/photo_art_card.dart';
import '../../core/widgets/price_tag.dart';
import '../../core/widgets/shimmer_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/hotel_model.dart';
import '../../data/repositories/providers.dart';
import '../../data/repositories/travel_repository.dart';

/// Hotel Listing Screen: photo carousel per card, star rating, review score,
/// distance, promo badge, shimmer loading, and star/price/facility filters.
class HotelListingScreen extends ConsumerStatefulWidget {
  const HotelListingScreen({super.key});

  @override
  ConsumerState<HotelListingScreen> createState() => _HotelListingScreenState();
}

class _HotelListingScreenState extends ConsumerState<HotelListingScreen> {
  bool _isLoading = true;
  List<HotelModel> _rawHotels = [];

  HotelSortOption _sortOption = HotelSortOption.recommended;
  final Set<int> _selectedStars = {};
  final Set<String> _selectedFacilities = {};
  RangeValues? _priceRange;
  double _minPrice = 500000;
  double _maxPrice = 7000000;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadHotels());
  }

  Future<void> _loadHotels() async {
    setState(() => _isLoading = true);
    final query = ref.read(hotelSearchQueryProvider);
    final hotels = await ref
        .read(travelRepositoryProvider)
        .searchHotels(destination: query.destination);

    if (!mounted) return;
    if (hotels.isNotEmpty) {
      final prices = hotels.map((e) => e.pricePerNight).toList()..sort();
      _minPrice = prices.first.toDouble();
      _maxPrice = prices.last.toDouble();
      if (_maxPrice <= _minPrice) _maxPrice = _minPrice + 500000;
      _priceRange = RangeValues(_minPrice, _maxPrice);
    }

    setState(() {
      _rawHotels = hotels;
      _isLoading = false;
    });
  }

  List<HotelModel> get _filteredAndSorted {
    final list = _rawHotels.where((h) {
      if (_selectedStars.isNotEmpty && !_selectedStars.contains(h.starRating)) {
        return false;
      }
      if (_selectedFacilities.isNotEmpty) {
        for (final fac in _selectedFacilities) {
          if (!h.facilities.contains(fac)) return false;
        }
      }
      if (_priceRange != null) {
        if (h.pricePerNight < _priceRange!.start ||
            h.pricePerNight > _priceRange!.end) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case HotelSortOption.recommended:
        list.sort((a, b) => b.reviewScore.compareTo(a.reviewScore));
      case HotelSortOption.cheapest:
        list.sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));
      case HotelSortOption.highestRated:
        list.sort((a, b) => b.reviewScore.compareTo(a.reviewScore));
      case HotelSortOption.nearest:
        list.sort(
          (a, b) => a.distanceFromCenterKm.compareTo(b.distanceFromCenterKm),
        );
    }
    return list;
  }

  int get _activeFilterCount {
    var count = 0;
    if (_selectedStars.isNotEmpty) count++;
    if (_selectedFacilities.isNotEmpty) count++;
    if (_priceRange != null &&
        (_priceRange!.start > _minPrice || _priceRange!.end < _maxPrice)) {
      count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(hotelSearchQueryProvider);
    final hotels = _filteredAndSorted;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              query.destination.trim().isEmpty
                  ? 'Semua Hotel'
                  : 'Hotel di ${query.destination}',
            ),
            Text(
              '${Formatters.formatDateDayMonth(query.checkInDate)} - ${Formatters.formatDateDayMonth(query.checkOutDate)} (${query.nights} Malam) • ${query.guests} Tamu',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkBorder
                      : AppColors.border,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showSortSheet,
                    icon: const Icon(Icons.swap_vert_rounded, size: 18),
                    label: Text(
                      switch (_sortOption) {
                        HotelSortOption.recommended => 'Rekomendasi',
                        HotelSortOption.cheapest => 'Termurah',
                        HotelSortOption.highestRated => 'Rating Tertinggi',
                        HotelSortOption.nearest => 'Terdekat',
                      },
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _rawHotels.isEmpty ? null : _showFilterSheet,
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: Text(
                      _activeFilterCount == 0
                          ? 'Filter'
                          : 'Filter ($_activeFilterCount)',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const ShimmerList(itemCount: 4, itemHeight: 240)
                : hotels.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.hotel_class_outlined,
                                size: 48,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Tidak ada hotel yang sesuai filter',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedStars.clear();
                                    _selectedFacilities.clear();
                                    _priceRange =
                                        RangeValues(_minPrice, _maxPrice);
                                  });
                                },
                                child: const Text('Reset Filter'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: hotels.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final hotel = hotels[index];
                          return _HotelListingCard(
                            hotel: hotel,
                            onTap: () => context.push(
                              '/hotel/detail',
                              extra: hotel,
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSortSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Urutkan Hotel',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              RadioGroup<HotelSortOption>(
                groupValue: _sortOption,
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _sortOption = val);
                  Navigator.pop(ctx);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final opt in HotelSortOption.values)
                      RadioListTile<HotelSortOption>(
                        value: opt,
                        activeColor: AppColors.primary,
                        title: Text(switch (opt) {
                          HotelSortOption.recommended => 'Rekomendasi TravGo',
                          HotelSortOption.cheapest => 'Harga Termurah',
                          HotelSortOption.highestRated =>
                            'Rating Ulasan Tertinggi',
                          HotelSortOption.nearest =>
                            'Jarak Terdekat dari Pusat Kota',
                        }),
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

  Future<void> _showFilterSheet() async {
    final tempStars = Set<int>.from(_selectedStars);
    final tempFacs = Set<String>.from(_selectedFacilities);
    var tempRange = _priceRange ?? RangeValues(_minPrice, _maxPrice);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
                  Row(
                    children: [
                      const Text(
                        'Filter Hotel',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempStars.clear();
                            tempFacs.clear();
                            tempRange = RangeValues(_minPrice, _maxPrice);
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Bintang Hotel',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [3, 4, 5].map((star) {
                      final selected = tempStars.contains(star);
                      return FilterChip(
                        label: Text('Bintang $star ★'),
                        selected: selected,
                        onSelected: (v) {
                          setSheetState(() {
                            if (v) {
                              tempStars.add(star);
                            } else {
                              tempStars.remove(star);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Fasilitas Utama',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: AppConstants.hotelFacilityFilters.map((fac) {
                      final selected = tempFacs.contains(fac);
                      return FilterChip(
                        label: Text(fac),
                        selected: selected,
                        onSelected: (v) {
                          setSheetState(() {
                            if (v) {
                              tempFacs.add(fac);
                            } else {
                              tempFacs.remove(fac);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Harga per Malam (${Formatters.formatCompactIdr(tempRange.start.round())} - ${Formatters.formatCompactIdr(tempRange.end.round())})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  RangeSlider(
                    values: tempRange,
                    min: _minPrice,
                    max: _maxPrice,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setSheetState(() => tempRange = v),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          _selectedStars
                            ..clear()
                            ..addAll(tempStars);
                          _selectedFacilities
                            ..clear()
                            ..addAll(tempFacs);
                          _priceRange = tempRange;
                        });
                        Navigator.pop(ctx);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondaryCta,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Terapkan Filter',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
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

class _HotelListingCard extends StatefulWidget {
  final HotelModel hotel;
  final VoidCallback onTap;

  const _HotelListingCard({
    required this.hotel,
    required this.onTap,
  });

  @override
  State<_HotelListingCard> createState() => _HotelListingCardState();
}

class _HotelListingCardState extends State<_HotelListingCard> {
  int _photoIndex = 0;

  @override
  Widget build(BuildContext context) {
    final hotel = widget.hotel;
    final photos = hotel.photos;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo Carousel
            Hero(
              tag: 'hotel-hero-${hotel.id}',
              child: SizedBox(
                height: 162,
                width: double.infinity,
                child: Stack(
                  children: [
                    PageView.builder(
                      itemCount: photos.isNotEmpty ? photos.length : 1,
                      onPageChanged: (i) => setState(() => _photoIndex = i),
                      itemBuilder: (_, idx) {
                        if (photos.isEmpty) {
                          return PhotoArtCard(
                            title: hotel.name,
                            subtitle: hotel.area,
                            palette: [
                              hexToColor(hotel.themeColorHex),
                              AppColors.primary,
                            ],
                            icon: Icons.hotel_rounded,
                          );
                        }
                        final photo = photos[idx];
                        return PhotoArtCard(
                          title: photo.title,
                          subtitle: photo.subtitle,
                          palette: photo.palette.map(hexToColor).toList(),
                          icon: idx == 0
                              ? Icons.pool_rounded
                              : idx == 1
                                  ? Icons.king_bed_rounded
                                  : Icons.restaurant_rounded,
                        );
                      },
                    ),
                    if (hotel.promoBadge != null)
                      Positioned(
                        left: 10,
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryCta,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            hotel.promoBadge!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    if (photos.length > 1)
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${_photoIndex + 1}/${photos.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ...List.generate(
                        hotel.starRating,
                        (_) => const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${hotel.area}, ${hotel.city}',
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      if (hotel.isRefundable)
                        const StatusBadge(
                          label: 'Refundable',
                          tone: StatusBadgeTone.success,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hotel.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '${hotel.reviewScore}/10',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${hotel.reviewLabel} (${hotel.reviewCount})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '• ${hotel.distanceFromCenterKm} km dari pusat',
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: hotel.facilities.take(4).map((f) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.darkElevatedSurface
                                  : AppColors.backgroundSurface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          f,
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    }).toList(),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Harga per kamar/malam',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      PriceTag(
                        price: hotel.pricePerNight,
                        originalPrice: hotel.originalPricePerNight,
                        suffix: '/malam',
                      ),
                    ],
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
