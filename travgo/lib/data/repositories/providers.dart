import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/airport_model.dart';
import '../models/booking_model.dart';
import '../models/flight_model.dart';
import '../models/hotel_model.dart';
import '../models/passenger_model.dart';
import '../repositories/local_storage_repository.dart';
import '../repositories/travel_repository.dart';

/// Provides mock travel dataset repository.
final travelRepositoryProvider = Provider<TravelRepository>((ref) {
  return TravelRepository();
});

/// Provides Hive local storage repository (initialized in main()).
final localStorageRepositoryProvider = Provider<LocalStorageRepository>((ref) {
  return LocalStorageRepository();
});

/// Loads airports list from local JSON.
final airportsProvider = FutureProvider<List<AirportModel>>((ref) async {
  return ref.read(travelRepositoryProvider).getAirports();
});

/// Loads all hotels from local JSON for Home destination recommendations.
final allHotelsProvider = FutureProvider<List<HotelModel>>((ref) async {
  return ref.read(travelRepositoryProvider).getAllHotels();
});

/// User Profile & Theme Mode state notifier.
class UserProfileNotifier extends Notifier<UserProfileModel> {
  @override
  UserProfileModel build() {
    return ref.read(localStorageRepositoryProvider).getUserProfile();
  }

  Future<void> updateProfile(UserProfileModel updated) async {
    state = updated;
    await ref.read(localStorageRepositoryProvider).saveUserProfile(updated);
  }

  Future<void> toggleDarkMode() async {
    final updated = state.copyWith(isDarkMode: !state.isDarkMode);
    await updateProfile(updated);
  }
}

final userProfileProvider =
    NotifierProvider<UserProfileNotifier, UserProfileModel>(
  UserProfileNotifier.new,
);

/// Saved Travelers state notifier (CRUD persisted in Hive).
class SavedTravelersNotifier extends Notifier<List<PassengerModel>> {
  @override
  List<PassengerModel> build() {
    return ref.read(localStorageRepositoryProvider).getTravelers();
  }

  Future<void> upsertTraveler(PassengerModel passenger) async {
    await ref.read(localStorageRepositoryProvider).saveTraveler(passenger);
    state = ref.read(localStorageRepositoryProvider).getTravelers();
  }

  Future<void> deleteTraveler(String id) async {
    await ref.read(localStorageRepositoryProvider).deleteTraveler(id);
    state = ref.read(localStorageRepositoryProvider).getTravelers();
  }
}

final savedTravelersProvider =
    NotifierProvider<SavedTravelersNotifier, List<PassengerModel>>(
  SavedTravelersNotifier.new,
);

/// Bookings state notifier (My Bookings persisted in Hive).
class BookingsNotifier extends Notifier<List<BookingModel>> {
  @override
  List<BookingModel> build() {
    return ref.read(localStorageRepositoryProvider).getBookings();
  }

  Future<void> addOrUpdateBooking(BookingModel booking) async {
    await ref.read(localStorageRepositoryProvider).saveBooking(booking);
    state = ref.read(localStorageRepositoryProvider).getBookings();
  }

  Future<void> markAsPaid(String bookingId, String pnrCode) async {
    final current = state.where((b) => b.id == bookingId).firstOrNull;
    if (current == null) return;
    final updated = current.copyWith(
      status: BookingStatus.active,
      pnrCode: pnrCode,
    );
    await addOrUpdateBooking(updated);
  }

  Future<void> markAsCompleted(String bookingId) async {
    final current = state.where((b) => b.id == bookingId).firstOrNull;
    if (current == null) return;
    final updated = current.copyWith(status: BookingStatus.completed);
    await addOrUpdateBooking(updated);
  }

  Future<void> deleteBooking(String bookingId) async {
    await ref.read(localStorageRepositoryProvider).deleteBooking(bookingId);
    state = ref.read(localStorageRepositoryProvider).getBookings();
  }
}

final bookingsProvider =
    NotifierProvider<BookingsNotifier, List<BookingModel>>(
  BookingsNotifier.new,
);

/// Active flight search query shared across flight search & results.
class FlightSearchQueryNotifier extends Notifier<FlightSearchQuery> {
  @override
  FlightSearchQuery build() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return FlightSearchQuery(
      isRoundTrip: false,
      originCode: 'CGK',
      originCity: 'Jakarta',
      destinationCode: 'DPS',
      destinationCity: 'Bali (Denpasar)',
      departureDate: DateTime(tomorrow.year, tomorrow.month, tomorrow.day),
      returnDate: DateTime(tomorrow.year, tomorrow.month, tomorrow.day + 3),
      adults: 1,
      children: 0,
      infants: 0,
      cabinClass: 'Ekonomi',
    );
  }

  void update(FlightSearchQuery query) => state = query;
}

final flightSearchQueryProvider =
    NotifierProvider<FlightSearchQueryNotifier, FlightSearchQuery>(
  FlightSearchQueryNotifier.new,
);

/// Active hotel search query shared across hotel search & listing.
class HotelSearchQueryNotifier extends Notifier<HotelSearchQuery> {
  @override
  HotelSearchQuery build() {
    final tomorrow = DateTime.now().add(const Duration(days: 2));
    return HotelSearchQuery(
      destination: 'Bali',
      checkInDate: DateTime(tomorrow.year, tomorrow.month, tomorrow.day),
      checkOutDate: DateTime(tomorrow.year, tomorrow.month, tomorrow.day + 2),
      guests: 2,
      rooms: 1,
    );
  }

  void update(HotelSearchQuery query) => state = query;
}

final hotelSearchQueryProvider =
    NotifierProvider<HotelSearchQueryNotifier, HotelSearchQuery>(
  HotelSearchQueryNotifier.new,
);
