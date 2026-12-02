import 'package:flutter/material.dart';

/// Promo definition stored locally for Home carousel & Checkout validation.
class PromoBannerItem {
  final String code;
  final String title;
  final String subtitle;
  final int discountAmount;
  final int minTransaction;
  final String badgeText;
  final List<Color> gradientColors;
  final String applicableType; // 'all', 'flight', 'hotel'

  const PromoBannerItem({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.discountAmount,
    required this.minTransaction,
    required this.badgeText,
    required this.gradientColors,
    this.applicableType = 'all',
  });
}

/// Payment method option for Mock Checkout.
class PaymentMethodOption {
  final String id;
  final String category; // 'Virtual Account', 'E-Wallet', 'Kartu Kredit'
  final String name;
  final String subtitle;
  final String mockPrefix;
  final IconData icon;

  const PaymentMethodOption({
    required this.id,
    required this.category,
    required this.name,
    required this.subtitle,
    required this.mockPrefix,
    required this.icon,
  });
}

abstract final class AppConstants {
  static const String appName = 'TravGo';
  static const String appTagline = 'Jelajahi Dunia dalam Satu Genggaman';

  // Pricing & Fees
  static const int travelInsurancePerPassenger = 45000;
  static const int extraLegroomSeatFee = 85000;
  static const int standardSeatFee = 35000;
  static const double taxAndServiceRate = 0.05; // 5% pajak & biaya layanan
  static const int simulatedLatencyMs = 650; // 500-800 ms per PRD

  // Popular Cities on Home Dashboard
  static const List<String> popularCities = [
    'Jakarta',
    'Bali',
    'Yogyakarta',
    'Singapura',
  ];

  // Local Promo Codes
  static const List<PromoBannerItem> promos = [
    PromoBannerItem(
      code: 'TRAVGO50',
      title: 'Diskon Langsung Rp50.000',
      subtitle: 'Berlaku untuk pemesanan tiket pesawat maupun hotel tanpa ribet.',
      discountAmount: 50000,
      minTransaction: 300000,
      badgeText: 'PROMO UTAMA',
      gradientColors: [Color(0xFF0194F3), Color(0xFF0066CC)],
      applicableType: 'all',
    ),
    PromoBannerItem(
      code: 'TERBANGHEMAT',
      title: 'Potongan Pesawat Rp100.000',
      subtitle: 'Terbang nyaman ke Bali, Medan, Surabaya & Singapura.',
      discountAmount: 100000,
      minTransaction: 800000,
      badgeText: 'KHUSUS PESAWAT',
      gradientColors: [Color(0xFFFF5E1F), Color(0xFFD93800)],
      applicableType: 'flight',
    ),
    PromoBannerItem(
      code: 'STAYCATION',
      title: 'Hemat Hotel Rp75.000',
      subtitle: 'Nikmati staycation akhir pekan bersama keluarga tercinta.',
      discountAmount: 75000,
      minTransaction: 500000,
      badgeText: 'KHUSUS HOTEL',
      gradientColors: [Color(0xFF00AA5B), Color(0xFF047857)],
      applicableType: 'hotel',
    ),
  ];

  // Payment Methods
  static const List<PaymentMethodOption> paymentMethods = [
    PaymentMethodOption(
      id: 'va_bca',
      category: 'Virtual Account',
      name: 'BCA Virtual Account',
      subtitle: 'Verifikasi otomatis instan',
      mockPrefix: '88010',
      icon: Icons.account_balance_rounded,
    ),
    PaymentMethodOption(
      id: 'va_mandiri',
      category: 'Virtual Account',
      name: 'Mandiri Virtual Account',
      subtitle: 'Bayar via Livin\' by Mandiri',
      mockPrefix: '89022',
      icon: Icons.account_balance_rounded,
    ),
    PaymentMethodOption(
      id: 'va_bni',
      category: 'Virtual Account',
      name: 'BNI Virtual Account',
      subtitle: 'Bayar via BNI Mobile Banking',
      mockPrefix: '88088',
      icon: Icons.account_balance_rounded,
    ),
    PaymentMethodOption(
      id: 'ewallet_gopay',
      category: 'E-Wallet',
      name: 'GoPay',
      subtitle: 'Bayar cepat dengan saldo GoPay',
      mockPrefix: 'GP-',
      icon: Icons.account_balance_wallet_rounded,
    ),
    PaymentMethodOption(
      id: 'ewallet_ovo',
      category: 'E-Wallet',
      name: 'OVO',
      subtitle: 'Koneksi langsung ke nomor OVO',
      mockPrefix: 'OVO-',
      icon: Icons.account_balance_wallet_rounded,
    ),
    PaymentMethodOption(
      id: 'ewallet_qris',
      category: 'E-Wallet',
      name: 'QRIS',
      subtitle: 'Scan QR dari semua aplikasi pembayaran',
      mockPrefix: 'QRIS-',
      icon: Icons.qr_code_2_rounded,
    ),
    PaymentMethodOption(
      id: 'cc_card',
      category: 'Kartu Kredit',
      name: 'Kartu Kredit / Debit Online',
      subtitle: 'Visa, Mastercard, JCB (Simulasi 3DS)',
      mockPrefix: 'CC-',
      icon: Icons.credit_card_rounded,
    ),
  ];

  // Hotel Filter Facilities
  static const List<String> hotelFacilityFilters = [
    'WiFi',
    'Kolam Renang',
    'Sarapan Gratis',
    'Parkir',
  ];
}
