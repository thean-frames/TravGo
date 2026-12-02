import 'flight_model.dart';
import 'hotel_model.dart';
import 'passenger_model.dart';

enum BookingType { flight, hotel }

enum BookingStatus { pendingPayment, active, completed }

/// Persisted flight or hotel booking stored in Hive.
class BookingModel {
  final String id;
  final String pnrCode;
  final BookingType type;
  final BookingStatus status;
  final DateTime createdAt;
  final DateTime travelDate;
  final DateTime? endDate;
  final ContactInfo contact;
  final List<PassengerModel> passengers;

  // Flight-specific details
  final FlightModel? outboundFlight;
  final FlightModel? returnFlight;
  final List<String> selectedSeats;
  final bool hasInsurance;

  // Hotel-specific details
  final HotelModel? hotel;
  final RoomTypeModel? selectedRoom;
  final int roomCount;
  final int guestCount;
  final bool includeBreakfast;

  // Pricing & Payment
  final int basePrice;
  final int addOnsPrice;
  final int taxAndServiceFee;
  final int discountAmount;
  final String? promoCode;
  final int totalPrice;
  final String paymentMethodName;
  final String paymentNumber;

  const BookingModel({
    required this.id,
    required this.pnrCode,
    required this.type,
    required this.status,
    required this.createdAt,
    required this.travelDate,
    this.endDate,
    required this.contact,
    required this.passengers,
    this.outboundFlight,
    this.returnFlight,
    this.selectedSeats = const [],
    this.hasInsurance = false,
    this.hotel,
    this.selectedRoom,
    this.roomCount = 1,
    this.guestCount = 1,
    this.includeBreakfast = false,
    required this.basePrice,
    required this.addOnsPrice,
    required this.taxAndServiceFee,
    required this.discountAmount,
    this.promoCode,
    required this.totalPrice,
    required this.paymentMethodName,
    required this.paymentNumber,
  });

  String get title {
    if (type == BookingType.flight && outboundFlight != null) {
      return '${outboundFlight!.originCode} → ${outboundFlight!.destinationCode}';
    }
    if (type == BookingType.hotel && hotel != null) {
      return hotel!.name;
    }
    return 'Pesanan TravGo';
  }

  String get subtitle {
    if (type == BookingType.flight && outboundFlight != null) {
      final rt = returnFlight != null ? ' • Pulang-Pergi' : ' • Sekali Jalan';
      return '${outboundFlight!.airline} (${outboundFlight!.flightNumber})$rt';
    }
    if (type == BookingType.hotel && hotel != null && selectedRoom != null) {
      return '${selectedRoom!.name} • $roomCount Kamar';
    }
    return '';
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      pnrCode: json['pnrCode'] as String,
      type: BookingType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => BookingType.flight,
      ),
      status: BookingStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => BookingStatus.pendingPayment,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      travelDate: DateTime.parse(json['travelDate'] as String),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      contact: ContactInfo.fromJson(
        Map<String, dynamic>.from(json['contact'] as Map),
      ),
      passengers: (json['passengers'] as List<dynamic>)
          .map((e) => PassengerModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      outboundFlight: json['outboundFlight'] != null
          ? FlightModel.fromJson(
              Map<String, dynamic>.from(json['outboundFlight'] as Map),
            )
          : null,
      returnFlight: json['returnFlight'] != null
          ? FlightModel.fromJson(
              Map<String, dynamic>.from(json['returnFlight'] as Map),
            )
          : null,
      selectedSeats: json['selectedSeats'] != null
          ? List<String>.from(json['selectedSeats'] as List<dynamic>)
          : const [],
      hasInsurance: (json['hasInsurance'] as bool?) ?? false,
      hotel: json['hotel'] != null
          ? HotelModel.fromJson(
              Map<String, dynamic>.from(json['hotel'] as Map),
            )
          : null,
      selectedRoom: json['selectedRoom'] != null
          ? RoomTypeModel.fromJson(
              Map<String, dynamic>.from(json['selectedRoom'] as Map),
            )
          : null,
      roomCount: (json['roomCount'] as int?) ?? 1,
      guestCount: (json['guestCount'] as int?) ?? 1,
      includeBreakfast: (json['includeBreakfast'] as bool?) ?? false,
      basePrice: json['basePrice'] as int,
      addOnsPrice: json['addOnsPrice'] as int,
      taxAndServiceFee: json['taxAndServiceFee'] as int,
      discountAmount: json['discountAmount'] as int,
      promoCode: json['promoCode'] as String?,
      totalPrice: json['totalPrice'] as int,
      paymentMethodName: json['paymentMethodName'] as String,
      paymentNumber: json['paymentNumber'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pnrCode': pnrCode,
        'type': type.name,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'travelDate': travelDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'contact': contact.toJson(),
        'passengers': passengers.map((e) => e.toJson()).toList(),
        'outboundFlight': outboundFlight?.toJson(),
        'returnFlight': returnFlight?.toJson(),
        'selectedSeats': selectedSeats,
        'hasInsurance': hasInsurance,
        'hotel': hotel?.toJson(),
        'selectedRoom': selectedRoom?.toJson(),
        'roomCount': roomCount,
        'guestCount': guestCount,
        'includeBreakfast': includeBreakfast,
        'basePrice': basePrice,
        'addOnsPrice': addOnsPrice,
        'taxAndServiceFee': taxAndServiceFee,
        'discountAmount': discountAmount,
        'promoCode': promoCode,
        'totalPrice': totalPrice,
        'paymentMethodName': paymentMethodName,
        'paymentNumber': paymentNumber,
      };

  BookingModel copyWith({
    BookingStatus? status,
    String? pnrCode,
    String? paymentMethodName,
    String? paymentNumber,
  }) {
    return BookingModel(
      id: id,
      pnrCode: pnrCode ?? this.pnrCode,
      type: type,
      status: status ?? this.status,
      createdAt: createdAt,
      travelDate: travelDate,
      endDate: endDate,
      contact: contact,
      passengers: passengers,
      outboundFlight: outboundFlight,
      returnFlight: returnFlight,
      selectedSeats: selectedSeats,
      hasInsurance: hasInsurance,
      hotel: hotel,
      selectedRoom: selectedRoom,
      roomCount: roomCount,
      guestCount: guestCount,
      includeBreakfast: includeBreakfast,
      basePrice: basePrice,
      addOnsPrice: addOnsPrice,
      taxAndServiceFee: taxAndServiceFee,
      discountAmount: discountAmount,
      promoCode: promoCode,
      totalPrice: totalPrice,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      paymentNumber: paymentNumber ?? this.paymentNumber,
    );
  }
}

/// Ephemeral checkout payload passed from Flight/Hotel booking screen to Checkout.
class CheckoutDraft {
  final BookingType type;
  final DateTime travelDate;
  final DateTime? endDate;
  final ContactInfo contact;
  final List<PassengerModel> passengers;

  // Flight fields
  final FlightModel? outboundFlight;
  final FlightModel? returnFlight;
  final List<String> selectedSeats;
  final bool hasInsurance;

  // Hotel fields
  final HotelModel? hotel;
  final RoomTypeModel? selectedRoom;
  final int roomCount;
  final int guestCount;
  final bool includeBreakfast;

  // Breakdown before promo
  final int basePrice;
  final int addOnsPrice;
  final int taxAndServiceFee;

  const CheckoutDraft({
    required this.type,
    required this.travelDate,
    this.endDate,
    required this.contact,
    required this.passengers,
    this.outboundFlight,
    this.returnFlight,
    this.selectedSeats = const [],
    this.hasInsurance = false,
    this.hotel,
    this.selectedRoom,
    this.roomCount = 1,
    this.guestCount = 1,
    this.includeBreakfast = false,
    required this.basePrice,
    required this.addOnsPrice,
    required this.taxAndServiceFee,
  });

  int get subtotalBeforeDiscount => basePrice + addOnsPrice + taxAndServiceFee;
}
