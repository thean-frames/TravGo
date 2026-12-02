import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/booking_model.dart';
import '../models/flight_model.dart';
import '../models/passenger_model.dart';

/// Persists Bookings, Saved Travelers, and Local User Profile in Hive boxes.
class LocalStorageRepository {
  static const String bookingsBoxName = 'travgo_bookings';
  static const String travelersBoxName = 'travgo_travelers';
  static const String profileBoxName = 'travgo_profile';
  static const String _profileKey = 'user_profile';
  static const String _seededKey = 'seeded_v1';

  Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(bookingsBoxName),
      Hive.openBox<String>(travelersBoxName),
      Hive.openBox<String>(profileBoxName),
    ]);
    await _seedDefaultsIfEmpty();
  }

  Box<String> get _bookingsBox => Hive.box<String>(bookingsBoxName);
  Box<String> get _travelersBox => Hive.box<String>(travelersBoxName);
  Box<String> get _profileBox => Hive.box<String>(profileBoxName);

  Future<void> _seedDefaultsIfEmpty() async {
    if (_profileBox.get(_seededKey) == 'true') return;

    if (!_profileBox.containsKey(_profileKey)) {
      const defaultProfile = UserProfileModel(
        fullName: 'Raka Pratama',
        email: 'raka.pratama@travgo.id',
        phone: '081234567890',
        memberTier: 'TravGo Priority',
        isDarkMode: false,
      );
      await saveUserProfile(defaultProfile);
    }

    if (_travelersBox.isEmpty) {
      const defaults = [
        PassengerModel(
          id: 'TRV-P1',
          title: 'Tn.',
          fullName: 'Raka Pratama',
          idNumber: '3174011205940002',
          birthDate: '12 Mei 1994',
          nationality: 'Indonesia',
          passengerType: 'Dewasa',
        ),
        PassengerModel(
          id: 'TRV-P2',
          title: 'Ny.',
          fullName: 'Nadia Kusuma',
          idNumber: '3174015408960005',
          birthDate: '14 Agu 1996',
          nationality: 'Indonesia',
          passengerType: 'Dewasa',
        ),
      ];
      for (final p in defaults) {
        await saveTraveler(p);
      }
    }

    if (_bookingsBox.isEmpty) {
      final sampleBooking = BookingModel(
        id: 'BK-SAMPLE-01',
        pnrCode: 'TRV7X9',
        type: BookingType.flight,
        status: BookingStatus.completed,
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
        travelDate: DateTime.now().subtract(const Duration(days: 7)),
        contact: const ContactInfo(
          fullName: 'Raka Pratama',
          email: 'raka.pratama@travgo.id',
          phone: '081234567890',
        ),
        passengers: const [
          PassengerModel(
            id: 'TRV-P1',
            title: 'Tn.',
            fullName: 'Raka Pratama',
            idNumber: '3174011205940002',
            birthDate: '12 Mei 1994',
            nationality: 'Indonesia',
            passengerType: 'Dewasa',
          ),
        ],
        outboundFlight: const FlightModel(
          id: 'FL015',
          airline: 'Garuda Indonesia',
          airlineCode: 'GA',
          flightNumber: 'GA-208',
          originCode: 'CGK',
          originCity: 'Jakarta',
          destinationCode: 'YIA',
          destinationCity: 'Yogyakarta',
          departureTime: '09:10',
          arrivalTime: '10:25',
          durationMinutes: 75,
          transits: 0,
          cabinClass: 'Ekonomi',
          baggageKg: 20,
          cabinBaggageKg: 7,
          isRefundable: true,
          isReschedulable: true,
          price: 995000,
          originalPrice: 1150000,
          aircraft: 'Boeing 737-800',
          facilities: ['Bagasi 20 kg', 'Snack & Minuman'],
        ),
        selectedSeats: const ['4A'],
        hasInsurance: true,
        basePrice: 995000,
        addOnsPrice: 80000,
        taxAndServiceFee: 53750,
        discountAmount: 50000,
        promoCode: 'TRAVGO50',
        totalPrice: 1078750,
        paymentMethodName: 'BCA Virtual Account',
        paymentNumber: '88010948271625',
      );
      await saveBooking(sampleBooking);
    }

    await _profileBox.put(_seededKey, 'true');
  }

  // User Profile
  UserProfileModel getUserProfile() {
    final raw = _profileBox.get(_profileKey);
    if (raw == null) {
      return const UserProfileModel(
        fullName: 'Raka Pratama',
        email: 'raka.pratama@travgo.id',
        phone: '081234567890',
      );
    }
    return UserProfileModel.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  Future<void> saveUserProfile(UserProfileModel profile) async {
    await _profileBox.put(_profileKey, jsonEncode(profile.toJson()));
  }

  // Saved Travelers CRUD
  List<PassengerModel> getTravelers() {
    return _travelersBox.values
        .map(
          (raw) => PassengerModel.fromJson(
            jsonDecode(raw) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> saveTraveler(PassengerModel passenger) async {
    await _travelersBox.put(passenger.id, jsonEncode(passenger.toJson()));
  }

  Future<void> deleteTraveler(String id) async {
    await _travelersBox.delete(id);
  }

  // Bookings CRUD
  List<BookingModel> getBookings() {
    final list = _bookingsBox.values
        .map(
          (raw) => BookingModel.fromJson(
            jsonDecode(raw) as Map<String, dynamic>,
          ),
        )
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> saveBooking(BookingModel booking) async {
    await _bookingsBox.put(booking.id, jsonEncode(booking.toJson()));
  }

  Future<void> deleteBooking(String id) async {
    await _bookingsBox.delete(id);
  }
}
