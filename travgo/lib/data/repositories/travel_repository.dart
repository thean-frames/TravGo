import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../models/airport_model.dart';
import '../models/flight_model.dart';
import '../models/hotel_model.dart';

enum FlightSortOption { cheapest, shortest, earliest }

enum HotelSortOption { recommended, cheapest, highestRated, nearest }

/// Repository that loads local JSON mock datasets and simulates network latency.
class TravelRepository {
  final AssetBundle _bundle;
  final Duration simulatedDelay;

  List<AirportModel>? _cachedAirports;
  List<FlightModel>? _cachedFlights;
  List<HotelModel>? _cachedHotels;

  TravelRepository({
    AssetBundle? bundle,
    this.simulatedDelay = const Duration(
      milliseconds: AppConstants.simulatedLatencyMs,
    ),
  }) : _bundle = bundle ?? rootBundle;

  Future<List<AirportModel>> getAirports() async {
    if (_cachedAirports != null) return _cachedAirports!;
    final raw = await _bundle.loadString('lib/data/mock_sources/airports.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _cachedAirports = decoded
        .map((e) => AirportModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedAirports!;
  }

  Future<List<FlightModel>> getAllFlights() async {
    if (_cachedFlights != null) return _cachedFlights!;
    final raw = await _bundle.loadString('lib/data/mock_sources/flights.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _cachedFlights = decoded
        .map((e) => FlightModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedFlights!;
  }

  Future<List<HotelModel>> getAllHotels() async {
    if (_cachedHotels != null) return _cachedHotels!;
    final raw = await _bundle.loadString('lib/data/mock_sources/hotels.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _cachedHotels = decoded
        .map((e) => HotelModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedHotels!;
  }

  /// Searches flights for [originCode] -> [destinationCode] and [cabinClass].
  Future<List<FlightModel>> searchFlights({
    required String originCode,
    required String originCity,
    required String destinationCode,
    required String destinationCity,
    required String cabinClass,
  }) async {
    final all = await getAllFlights();
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final exactMatches = all.where((f) {
      return f.originCode == originCode &&
          f.destinationCode == destinationCode &&
          f.cabinClass == cabinClass;
    }).toList();

    if (exactMatches.isNotEmpty) {
      return exactMatches;
    }

    // Fallback: synthesize realistic schedules for secondary airport pairs so
    // any route selected in the Bottom Sheet returns meaningful results.
    final baseTemplates = all.where((f) => f.cabinClass == cabinClass).take(4);
    var idx = 1;
    return baseTemplates.map((template) {
      final number = 310 + idx * 17;
      idx++;
      return FlightModel(
        id: 'DYN-$originCode-$destinationCode-$idx',
        airline: template.airline,
        airlineCode: template.airlineCode,
        flightNumber: '${template.airlineCode}-$number',
        originCode: originCode,
        originCity: originCity,
        destinationCode: destinationCode,
        destinationCity: destinationCity,
        departureTime: template.departureTime,
        arrivalTime: template.arrivalTime,
        durationMinutes: template.durationMinutes,
        transits: template.transits,
        transitCity: template.transitCity,
        cabinClass: cabinClass,
        baggageKg: template.baggageKg,
        cabinBaggageKg: template.cabinBaggageKg,
        isRefundable: template.isRefundable,
        isReschedulable: template.isReschedulable,
        price: template.price,
        originalPrice: template.originalPrice,
        aircraft: template.aircraft,
        facilities: template.facilities,
      );
    }).toList();
  }

  /// Searches hotels matching destination city or property name.
  Future<List<HotelModel>> searchHotels({required String destination}) async {
    final all = await getAllHotels();
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final q = destination.trim().toLowerCase();
    if (q.isEmpty || q == 'semua') {
      return all;
    }

    final matched = all.where((h) {
      return h.city.toLowerCase().contains(q) ||
          h.name.toLowerCase().contains(q) ||
          h.area.toLowerCase().contains(q);
    }).toList();

    return matched.isNotEmpty ? matched : all;
  }

  Future<HotelModel?> getHotelById(String id) async {
    final all = await getAllHotels();
    for (final hotel in all) {
      if (hotel.id == id) return hotel;
    }
    return null;
  }
}
