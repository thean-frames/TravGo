import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/models/booking_model.dart';
import 'data/models/hotel_model.dart';
import 'data/repositories/local_storage_repository.dart';
import 'data/repositories/providers.dart';
import 'features/bookings/bookings_screen.dart';
import 'features/bookings/e_ticket_screen.dart';
import 'features/checkout/checkout_screen.dart';
import 'features/checkout/payment_instruction_screen.dart';
import 'features/flight/flight_detail_booking_screen.dart';
import 'features/flight/flight_results_screen.dart';
import 'features/flight/flight_search_screen.dart';
import 'features/home/home_screen.dart';
import 'features/hotel/hotel_detail_screen.dart';
import 'features/hotel/hotel_listing_screen.dart';
import 'features/hotel/hotel_search_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/profile/saved_travelers_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  final storage = LocalStorageRepository();
  await storage.init();

  runApp(
    ProviderScope(
      overrides: [
        localStorageRepositoryProvider.overrideWithValue(storage),
      ],
      child: const TravGoApp(),
    ),
  );
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final _routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _MainBottomNavShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                builder: (context, state) => const BookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/flight/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const FlightSearchScreen(),
      ),
      GoRoute(
        path: '/flight/results',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const FlightResultsScreen(),
      ),
      GoRoute(
        path: '/flight/detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra as FlightBookingArgs;
          return FlightDetailBookingScreen(args: args);
        },
      ),
      GoRoute(
        path: '/hotel/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HotelSearchScreen(),
      ),
      GoRoute(
        path: '/hotel/results',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HotelListingScreen(),
      ),
      GoRoute(
        path: '/hotel/detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final hotel = state.extra as HotelModel;
          return HotelDetailScreen(hotel: hotel);
        },
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final draft = state.extra as CheckoutDraft;
          return CheckoutScreen(draft: draft);
        },
      ),
      GoRoute(
        path: '/checkout/payment/:bookingId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return PaymentInstructionScreen(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: '/bookings/ticket/:bookingId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return ETicketScreen(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: '/profile/travelers',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SavedTravelersScreen(),
      ),
    ],
  );
});

class TravGoApp extends ConsumerWidget {
  const TravGoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(_routerProvider);
    final profile = ref.watch(userProfileProvider);

    return MaterialApp.router(
      title: 'TravGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: profile.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
    );
  }
}

class _MainBottomNavShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const _MainBottomNavShell({required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    final pendingOrActiveCount = bookings
        .where(
          (b) =>
              b.status == BookingStatus.pendingPayment ||
              b.status == BookingStatus.active,
        )
        .length;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: pendingOrActiveCount > 0,
              backgroundColor: AppColors.secondaryCta,
              label: Text('$pendingOrActiveCount'),
              child: const Icon(Icons.confirmation_number_outlined),
            ),
            activeIcon: Badge(
              isLabelVisible: pendingOrActiveCount > 0,
              backgroundColor: AppColors.secondaryCta,
              label: Text('$pendingOrActiveCount'),
              child: const Icon(Icons.confirmation_number_rounded),
            ),
            label: 'Pesanan Saya',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
