import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/price_tag.dart';
import '../../core/widgets/shimmer_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/flight_model.dart';
import '../../data/repositories/providers.dart';
import '../../data/repositories/travel_repository.dart';

/// Argument bundle passed to FlightDetailBookingScreen.
class FlightBookingArgs {
  final FlightModel outboundFlight;
  final FlightModel? returnFlight;

  const FlightBookingArgs({
    required this.outboundFlight,
    this.returnFlight,
  });
}

/// Flight Search Results: horizontal date strip, client-side sort & filter,
/// shimmer loading, and optional 2-step Round-Trip selection.
class FlightResultsScreen extends ConsumerStatefulWidget {
  const FlightResultsScreen({super.key});

  @override
  ConsumerState<FlightResultsScreen> createState() =>
      _FlightResultsScreenState();
}

class _FlightResultsScreenState extends ConsumerState<FlightResultsScreen> {
  bool _isLoading = true;
  List<FlightModel> _rawFlights = [];
  FlightModel? _selectedOutbound;

  FlightSortOption _sortOption = FlightSortOption.cheapest;
  final Set<String> _selectedAirlines = {};
  int? _maxTransits; // null = semua, 0 = langsung, 1 = <=1 transit
  RangeValues? _priceRange;
  double _minAvailPrice = 500000;
  double _maxAvailPrice = 7000000;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadFlights());
  }

  Future<void> _loadFlights() async {
    setState(() => _isLoading = true);
    final query = ref.read(flightSearchQueryProvider);
    final isReturnStep = query.isRoundTrip && _selectedOutbound != null;

    final flights = await ref.read(travelRepositoryProvider).searchFlights(
          originCode: isReturnStep ? query.destinationCode : query.originCode,
          originCity: isReturnStep ? query.destinationCity : query.originCity,
          destinationCode:
              isReturnStep ? query.originCode : query.destinationCode,
          destinationCity:
              isReturnStep ? query.originCity : query.destinationCity,
          cabinClass: query.cabinClass,
        );

    if (!mounted) return;
    if (flights.isNotEmpty) {
      final prices = flights.map((e) => e.price).toList()..sort();
      _minAvailPrice = prices.first.toDouble();
      _maxAvailPrice = prices.last.toDouble();
      if (_maxAvailPrice <= _minAvailPrice) {
        _maxAvailPrice = _minAvailPrice + 500000;
      }
      _priceRange = RangeValues(_minAvailPrice, _maxAvailPrice);
    }

    setState(() {
      _rawFlights = flights;
      _isLoading = false;
    });
  }

  List<FlightModel> get _filteredAndSorted {
    var list = _rawFlights.where((f) {
      if (_selectedAirlines.isNotEmpty &&
          !_selectedAirlines.contains(f.airline)) {
        return false;
      }
      if (_maxTransits != null && f.transits > _maxTransits!) {
        return false;
      }
      if (_priceRange != null) {
        if (f.price < _priceRange!.start || f.price > _priceRange!.end) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case FlightSortOption.cheapest:
        list.sort((a, b) => a.price.compareTo(b.price));
      case FlightSortOption.shortest:
        list.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
      case FlightSortOption.earliest:
        list.sort((a, b) => a.departureTime.compareTo(b.departureTime));
    }
    return list;
  }

  int get _activeFilterCount {
    var count = 0;
    if (_selectedAirlines.isNotEmpty) count++;
    if (_maxTransits != null) count++;
    if (_priceRange != null &&
        (_priceRange!.start > _minAvailPrice ||
            _priceRange!.end < _maxAvailPrice)) {
      count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(flightSearchQueryProvider);
    final isReturnStep = query.isRoundTrip && _selectedOutbound != null;
    final activeDate = isReturnStep
        ? (query.returnDate ?? query.departureDate.add(const Duration(days: 3)))
        : query.departureDate;
    final fromCode = isReturnStep ? query.destinationCode : query.originCode;
    final toCode = isReturnStep ? query.originCode : query.destinationCode;

    final visibleFlights = _filteredAndSorted;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (isReturnStep) {
              setState(() {
                _selectedOutbound = null;
                _selectedAirlines.clear();
                _maxTransits = null;
              });
              _loadFlights();
            } else {
              context.pop();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$fromCode → $toCode'),
            Text(
              '${Formatters.formatDateDayMonth(activeDate)} • ${query.totalPassengers} Penumpang • ${query.cabinClass}',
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
          if (query.isRoundTrip)
            Container(
              width: double.infinity,
              color: isReturnStep
                  ? AppColors.secondaryCtaLight
                  : AppColors.primaryLight,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    isReturnStep
                        ? Icons.flight_land_rounded
                        : Icons.flight_takeoff_rounded,
                    size: 16,
                    color: isReturnStep
                        ? AppColors.secondaryCta
                        : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isReturnStep
                          ? 'Langkah 2/2: Pilih Penerbangan Pulang (Pergi: ${_selectedOutbound!.flightNumber})'
                          : 'Langkah 1/2: Pilih Penerbangan Pergi',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isReturnStep
                            ? AppColors.secondaryCta
                            : AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Horizontal Date Strip
          _DateStrip(
            selectedDate: activeDate,
            onSelectDate: (newDate) {
              if (isReturnStep) {
                ref
                    .read(flightSearchQueryProvider.notifier)
                    .update(query.copyWith(returnDate: newDate));
              } else {
                ref
                    .read(flightSearchQueryProvider.notifier)
                    .update(query.copyWith(departureDate: newDate));
              }
              _loadFlights();
            },
          ),
          // Sort & Filter Action Bar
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
                      _sortLabel(_sortOption),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _rawFlights.isEmpty ? null : _showFilterSheet,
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
          // Results / Shimmer
          Expanded(
            child: _isLoading
                ? const ShimmerList(itemCount: 5, itemHeight: 152)
                : visibleFlights.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.airplanemode_inactive_rounded,
                                size: 48,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Tidak ada penerbangan yang sesuai filter',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedAirlines.clear();
                                    _maxTransits = null;
                                    _priceRange = RangeValues(
                                      _minAvailPrice,
                                      _maxAvailPrice,
                                    );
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
                        itemCount: visibleFlights.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final flight = visibleFlights[index];
                          return _FlightResultCard(
                            flight: flight,
                            onTap: () => _onSelectFlight(query, flight),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _onSelectFlight(FlightSearchQuery query, FlightModel flight) {
    if (query.isRoundTrip && _selectedOutbound == null) {
      setState(() {
        _selectedOutbound = flight;
        _selectedAirlines.clear();
        _maxTransits = null;
      });
      _loadFlights();
      return;
    }

    context.push(
      '/flight/detail',
      extra: FlightBookingArgs(
        outboundFlight: _selectedOutbound ?? flight,
        returnFlight: _selectedOutbound != null ? flight : null,
      ),
    );
  }

  String _sortLabel(FlightSortOption opt) => switch (opt) {
        FlightSortOption.cheapest => 'Termurah',
        FlightSortOption.shortest => 'Tersingkat',
        FlightSortOption.earliest => 'Paling Awal',
      };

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
                'Urutkan Penerbangan',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              RadioGroup<FlightSortOption>(
                groupValue: _sortOption,
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _sortOption = val);
                  Navigator.pop(ctx);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final opt in FlightSortOption.values)
                      RadioListTile<FlightSortOption>(
                        value: opt,
                        activeColor: AppColors.primary,
                        title: Text(switch (opt) {
                          FlightSortOption.cheapest => 'Harga Termurah',
                          FlightSortOption.shortest => 'Durasi Tersingkat',
                          FlightSortOption.earliest =>
                            'Keberangkatan Paling Awal',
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
    final airlines = _rawFlights.map((e) => e.airline).toSet().toList()..sort();
    final tempAirlines = Set<String>.from(_selectedAirlines);
    var tempMaxTransits = _maxTransits;
    var tempRange =
        _priceRange ?? RangeValues(_minAvailPrice, _maxAvailPrice);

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
                        'Filter Penerbangan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempAirlines.clear();
                            tempMaxTransits = null;
                            tempRange =
                                RangeValues(_minAvailPrice, _maxAvailPrice);
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Jumlah Transit',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Semua'),
                        selected: tempMaxTransits == null,
                        onSelected: (_) =>
                            setSheetState(() => tempMaxTransits = null),
                      ),
                      ChoiceChip(
                        label: const Text('Langsung'),
                        selected: tempMaxTransits == 0,
                        onSelected: (_) =>
                            setSheetState(() => tempMaxTransits = 0),
                      ),
                      ChoiceChip(
                        label: const Text('Maks. 1 Transit'),
                        selected: tempMaxTransits == 1,
                        onSelected: (_) =>
                            setSheetState(() => tempMaxTransits = 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Maskapai',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: airlines.map((airline) {
                      final selected = tempAirlines.contains(airline);
                      return FilterChip(
                        label: Text(airline),
                        selected: selected,
                        onSelected: (val) {
                          setSheetState(() {
                            if (val) {
                              tempAirlines.add(airline);
                            } else {
                              tempAirlines.remove(airline);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Rentang Harga (${Formatters.formatCompactIdr(tempRange.start.round())} - ${Formatters.formatCompactIdr(tempRange.end.round())})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  RangeSlider(
                    values: tempRange,
                    min: _minAvailPrice,
                    max: _maxAvailPrice,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setSheetState(() => tempRange = v),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          _selectedAirlines
                            ..clear()
                            ..addAll(tempAirlines);
                          _maxTransits = tempMaxTransits;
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

class _DateStrip extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;

  const _DateStrip({
    required this.selectedDate,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final baseDay = DateTime(today.year, today.month, today.day);
    final start = selectedDate.difference(baseDay).inDays >= 3
        ? selectedDate.subtract(const Duration(days: 2))
        : baseDay;

    return Container(
      height: 62,
      color: AppColors.primary,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: 7,
        itemBuilder: (context, index) {
          final day = start.add(Duration(days: index));
          final isSelected = day.year == selectedDate.year &&
              day.month == selectedDate.month &&
              day.day == selectedDate.day;
          return GestureDetector(
            onTap: () => onSelectDate(day),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Formatters.formatWeekdayShort(day),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.primary : Colors.white70,
                    ),
                  ),
                  Text(
                    Formatters.formatDateDayMonth(day),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.primary : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FlightResultCard extends StatelessWidget {
  final FlightModel flight;
  final VoidCallback onTap;

  const _FlightResultCard({
    required this.flight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Hero(
                    tag: 'flight-badge-${flight.id}',
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        width: 38,
                        height: 38,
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
                            fontSize: 13,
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
                          flight.airline,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${flight.flightNumber} • ${flight.cabinClass}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (flight.isRefundable)
                    const StatusBadge(
                      label: 'Refundable',
                      tone: StatusBadgeTone.success,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        flight.departureTime,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        flight.originCode,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          Text(
                            Formatters.formatDuration(flight.durationMinutes),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary,
                                ),
                              ),
                              const Expanded(
                                child: Divider(
                                  color: AppColors.primary,
                                  thickness: 1.2,
                                ),
                              ),
                              const Icon(
                                Icons.flight_rounded,
                                size: 15,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            flight.transits == 0
                                ? 'Langsung'
                                : '${flight.transits} Transit (${flight.transitCity ?? ''})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: flight.transits == 0
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        flight.arrivalTime,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        flight.destinationCode,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.luggage_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Bagasi ${flight.baggageKg} kg',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  PriceTag(
                    price: flight.price,
                    originalPrice: flight.originalPrice,
                    suffix: '/org',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
