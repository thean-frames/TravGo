/// Flight schedule item loaded from local mock JSON.
class FlightModel {
  final String id;
  final String airline;
  final String airlineCode;
  final String flightNumber;
  final String originCode;
  final String originCity;
  final String destinationCode;
  final String destinationCity;
  final String departureTime;
  final String arrivalTime;
  final int durationMinutes;
  final int transits;
  final String? transitCity;
  final String cabinClass;
  final int baggageKg;
  final int cabinBaggageKg;
  final bool isRefundable;
  final bool isReschedulable;
  final int price;
  final int originalPrice;
  final String aircraft;
  final List<String> facilities;

  const FlightModel({
    required this.id,
    required this.airline,
    required this.airlineCode,
    required this.flightNumber,
    required this.originCode,
    required this.originCity,
    required this.destinationCode,
    required this.destinationCity,
    required this.departureTime,
    required this.arrivalTime,
    required this.durationMinutes,
    required this.transits,
    this.transitCity,
    required this.cabinClass,
    required this.baggageKg,
    required this.cabinBaggageKg,
    required this.isRefundable,
    required this.isReschedulable,
    required this.price,
    required this.originalPrice,
    required this.aircraft,
    required this.facilities,
  });

  factory FlightModel.fromJson(Map<String, dynamic> json) {
    return FlightModel(
      id: json['id'] as String,
      airline: json['airline'] as String,
      airlineCode: json['airlineCode'] as String,
      flightNumber: json['flightNumber'] as String,
      originCode: json['originCode'] as String,
      originCity: json['originCity'] as String,
      destinationCode: json['destinationCode'] as String,
      destinationCity: json['destinationCity'] as String,
      departureTime: json['departureTime'] as String,
      arrivalTime: json['arrivalTime'] as String,
      durationMinutes: json['durationMinutes'] as int,
      transits: json['transits'] as int,
      transitCity: json['transitCity'] as String?,
      cabinClass: json['cabinClass'] as String,
      baggageKg: json['baggageKg'] as int,
      cabinBaggageKg: json['cabinBaggageKg'] as int,
      isRefundable: json['isRefundable'] as bool,
      isReschedulable: json['isReschedulable'] as bool,
      price: json['price'] as int,
      originalPrice: json['originalPrice'] as int,
      aircraft: json['aircraft'] as String,
      facilities: List<String>.from(json['facilities'] as List<dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'airline': airline,
        'airlineCode': airlineCode,
        'flightNumber': flightNumber,
        'originCode': originCode,
        'originCity': originCity,
        'destinationCode': destinationCode,
        'destinationCity': destinationCity,
        'departureTime': departureTime,
        'arrivalTime': arrivalTime,
        'durationMinutes': durationMinutes,
        'transits': transits,
        'transitCity': transitCity,
        'cabinClass': cabinClass,
        'baggageKg': baggageKg,
        'cabinBaggageKg': cabinBaggageKg,
        'isRefundable': isRefundable,
        'isReschedulable': isReschedulable,
        'price': price,
        'originalPrice': originalPrice,
        'aircraft': aircraft,
        'facilities': facilities,
      };
}

/// Parameters for searching flights.
class FlightSearchQuery {
  final bool isRoundTrip;
  final String originCode;
  final String originCity;
  final String destinationCode;
  final String destinationCity;
  final DateTime departureDate;
  final DateTime? returnDate;
  final int adults;
  final int children;
  final int infants;
  final String cabinClass;

  const FlightSearchQuery({
    this.isRoundTrip = false,
    required this.originCode,
    required this.originCity,
    required this.destinationCode,
    required this.destinationCity,
    required this.departureDate,
    this.returnDate,
    this.adults = 1,
    this.children = 0,
    this.infants = 0,
    this.cabinClass = 'Ekonomi',
  });

  int get totalSeatedPassengers => adults + children;
  int get totalPassengers => adults + children + infants;

  FlightSearchQuery copyWith({
    bool? isRoundTrip,
    String? originCode,
    String? originCity,
    String? destinationCode,
    String? destinationCity,
    DateTime? departureDate,
    DateTime? returnDate,
    int? adults,
    int? children,
    int? infants,
    String? cabinClass,
  }) {
    return FlightSearchQuery(
      isRoundTrip: isRoundTrip ?? this.isRoundTrip,
      originCode: originCode ?? this.originCode,
      originCity: originCity ?? this.originCity,
      destinationCode: destinationCode ?? this.destinationCode,
      destinationCity: destinationCity ?? this.destinationCity,
      departureDate: departureDate ?? this.departureDate,
      returnDate: returnDate ?? this.returnDate,
      adults: adults ?? this.adults,
      children: children ?? this.children,
      infants: infants ?? this.infants,
      cabinClass: cabinClass ?? this.cabinClass,
    );
  }
}
