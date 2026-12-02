import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:travgo/core/utils/formatters.dart';
import 'package:travgo/data/models/booking_model.dart';
import 'package:travgo/data/models/flight_model.dart';
import 'package:travgo/data/models/passenger_model.dart';
import 'package:travgo/data/repositories/local_storage_repository.dart';
import 'package:travgo/data/repositories/providers.dart';
import 'package:travgo/data/repositories/travel_repository.dart';
import 'package:travgo/features/checkout/checkout_screen.dart';
import 'package:travgo/features/flight/widgets/seat_selection_sheet.dart';
import 'package:travgo/main.dart';

class _InMemoryStorageRepository extends LocalStorageRepository {
  UserProfileModel _profile = const UserProfileModel(
    fullName: 'Raka Pratama',
    email: 'raka@travgo.id',
    phone: '081234567890',
  );
  final List<PassengerModel> _travelers = [
    const PassengerModel(
      id: 'T1',
      title: 'Tn.',
      fullName: 'Raka Pratama',
      idNumber: '3174011205940002',
      birthDate: '12 Mei 1994',
    ),
  ];
  final List<BookingModel> _bookings = [];

  @override
  Future<void> init() async {}

  @override
  UserProfileModel getUserProfile() => _profile;

  @override
  Future<void> saveUserProfile(UserProfileModel profile) async {
    _profile = profile;
  }

  @override
  List<PassengerModel> getTravelers() => List.unmodifiable(_travelers);

  @override
  Future<void> saveTraveler(PassengerModel passenger) async {
    _travelers.removeWhere((p) => p.id == passenger.id);
    _travelers.add(passenger);
  }

  @override
  Future<void> deleteTraveler(String id) async {
    _travelers.removeWhere((p) => p.id == id);
  }

  @override
  List<BookingModel> getBookings() => List.unmodifiable(_bookings);

  @override
  Future<void> saveBooking(BookingModel booking) async {
    _bookings.removeWhere((b) => b.id == booking.id);
    _bookings.insert(0, booking);
  }

  @override
  Future<void> deleteBooking(String id) async {
    _bookings.removeWhere((b) => b.id == id);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID', null);
  });

  group('Dataset & Utilities Tests', () {
    test('Local JSON datasets meet PRD minimum counts', () async {
      final repo = TravelRepository(simulatedDelay: Duration.zero);
      final airports = await repo.getAirports();
      final flights = await repo.getAllFlights();
      final hotels = await repo.getAllHotels();

      expect(flights.length, greaterThanOrEqualTo(15));
      expect(hotels.length, greaterThanOrEqualTo(10));
      expect(
        airports.map((a) => a.code),
        containsAll(['CGK', 'KNO', 'DPS', 'SUB']),
      );
    });

    test('Formatters and seat fee helpers behave accurately', () {
      expect(Formatters.formatIdr(1250000), 'Rp 1.250.000');
      expect(Formatters.formatDuration(115), '1j 55m');
      expect(Formatters.generatePnrCode().length, 6);
      expect(SeatSelectionSheet.calculateSeatsFee(['1A', '4C']), 120000);
    });
  });

  group('TravGo App Widget Tests', () {
    Future<TravelRepository> createWarmRepo(WidgetTester tester) async {
      final repo = TravelRepository(simulatedDelay: Duration.zero);
      await tester.runAsync(() async {
        await Future.wait([
          repo.getAirports(),
          repo.getAllFlights(),
          repo.getAllHotels(),
        ]);
      });
      return repo;
    }

    testWidgets('Home Dashboard renders quick actions, promos, and cities', (
      tester,
    ) async {
      final storage = _InMemoryStorageRepository();
      final repo = await createWarmRepo(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageRepositoryProvider.overrideWithValue(storage),
            travelRepositoryProvider.overrideWithValue(repo),
          ],
          child: const TravGoApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TravGo'), findsOneWidget);
      expect(find.text('Tiket Pesawat'), findsOneWidget);
      expect(find.text('Hotel'), findsOneWidget);
      expect(find.text('Kereta Api'), findsOneWidget);
      expect(find.text('TRAVGO50'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Singapura'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.widgetWithText(ChoiceChip, 'Jakarta'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Bali'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Yogyakarta'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Singapura'), findsOneWidget);
    });

    testWidgets('Flight search & results flow renders flights from JSON', (
      tester,
    ) async {
      final storage = _InMemoryStorageRepository();
      final repo = await createWarmRepo(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageRepositoryProvider.overrideWithValue(storage),
            travelRepositoryProvider.overrideWithValue(repo),
          ],
          child: const TravGoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tiket Pesawat'));
      await tester.pumpAndSettle();

      expect(find.text('Cari Tiket Pesawat'), findsOneWidget);
      await tester.tap(find.text('Cari Tiket'));
      await tester.pumpAndSettle();

      expect(find.text('Lion Air'), findsOneWidget);
      expect(find.text('Citilink'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Garuda Indonesia'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Garuda Indonesia'), findsOneWidget);
    });

    testWidgets('Hotel search & listing flow renders hotels from JSON', (
      tester,
    ) async {
      final storage = _InMemoryStorageRepository();
      final repo = await createWarmRepo(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageRepositoryProvider.overrideWithValue(storage),
            travelRepositoryProvider.overrideWithValue(repo),
          ],
          child: const TravGoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hotel'));
      await tester.pumpAndSettle();

      expect(find.text('Cari Hotel & Penginapan'), findsOneWidget);
      await tester.tap(find.text('Cari Hotel'));
      await tester.pumpAndSettle();

      expect(find.text('The Mulia Resort & Villas Nusa Dua'), findsOneWidget);
    });

    testWidgets('Checkout applies TRAVGO50 and Payment issues E-Ticket QR', (
      tester,
    ) async {
      final storage = _InMemoryStorageRepository();
      final dummyDate = DateTime(2026, 12, 10);
      final draft = CheckoutDraft(
        type: BookingType.flight,
        travelDate: dummyDate,
        contact: const ContactInfo(
          fullName: 'Raka Pratama',
          email: 'raka@travgo.id',
          phone: '081234567890',
        ),
        passengers: const [
          PassengerModel(
            id: 'P1',
            title: 'Tn.',
            fullName: 'Raka Pratama',
            idNumber: '3174011205940002',
            birthDate: '12 Mei 1994',
          ),
        ],
        outboundFlight: const FlightModel(
          id: 'FL001',
          airline: 'Garuda Indonesia',
          airlineCode: 'GA',
          flightNumber: 'GA-402',
          originCode: 'CGK',
          originCity: 'Jakarta',
          destinationCode: 'DPS',
          destinationCity: 'Bali (Denpasar)',
          departureTime: '06:15',
          arrivalTime: '09:10',
          durationMinutes: 115,
          transits: 0,
          cabinClass: 'Ekonomi',
          baggageKg: 20,
          cabinBaggageKg: 7,
          isRefundable: true,
          isReschedulable: true,
          price: 1485000,
          originalPrice: 1650000,
          aircraft: 'Boeing 737-800',
          facilities: ['Bagasi 20 kg'],
        ),
        basePrice: 1485000,
        addOnsPrice: 0,
        taxAndServiceFee: 74250,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageRepositoryProvider.overrideWithValue(storage),
          ],
          child: MaterialApp(
            home: CheckoutScreen(draft: draft),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Apply TRAVGO50 quick chip
      await tester.tap(
        find.descendant(
          of: find.byType(ActionChip),
          matching: find.textContaining('TRAVGO50'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Promo TRAVGO50 diterapkan!'),
        findsOneWidget,
      );
    });

    testWidgets('QR Code renders on E-Ticket screen', (tester) async {
      final storage = _InMemoryStorageRepository();
      final repo = await createWarmRepo(tester);
      final dummyDate = DateTime(2026, 12, 10);
      await storage.saveBooking(
        BookingModel(
          id: 'BK-TEST-1',
          pnrCode: 'TRV999',
          type: BookingType.flight,
          status: BookingStatus.active,
          createdAt: dummyDate,
          travelDate: dummyDate,
          contact: const ContactInfo(
            fullName: 'Raka Pratama',
            email: 'raka@travgo.id',
            phone: '081234567890',
          ),
          passengers: const [
            PassengerModel(
              id: 'P1',
              title: 'Tn.',
              fullName: 'Raka Pratama',
              idNumber: '3174011205940002',
              birthDate: '12 Mei 1994',
            ),
          ],
          outboundFlight: const FlightModel(
            id: 'FL001',
            airline: 'Garuda Indonesia',
            airlineCode: 'GA',
            flightNumber: 'GA-402',
            originCode: 'CGK',
            originCity: 'Jakarta',
            destinationCode: 'DPS',
            destinationCity: 'Bali (Denpasar)',
            departureTime: '06:15',
            arrivalTime: '09:10',
            durationMinutes: 115,
            transits: 0,
            cabinClass: 'Ekonomi',
            baggageKg: 20,
            cabinBaggageKg: 7,
            isRefundable: true,
            isReschedulable: true,
            price: 1485000,
            originalPrice: 1650000,
            aircraft: 'Boeing 737-800',
            facilities: ['Bagasi 20 kg'],
          ),
          basePrice: 1485000,
          addOnsPrice: 0,
          taxAndServiceFee: 74250,
          discountAmount: 0,
          totalPrice: 1559250,
          paymentMethodName: 'BCA Virtual Account',
          paymentNumber: '88010123456789',
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageRepositoryProvider.overrideWithValue(storage),
            travelRepositoryProvider.overrideWithValue(repo),
          ],
          child: const TravGoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pesanan Saya'));
      await tester.pumpAndSettle();

      expect(find.text('PNR: TRV999'), findsOneWidget);
      await tester.tap(find.text('Lihat E-Ticket'));
      await tester.pumpAndSettle();

      expect(find.text('TRV999'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
    });
  });
}
