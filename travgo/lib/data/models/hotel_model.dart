/// Photo slide metadata for hotel cards and galleries.
class HotelPhoto {
  final String title;
  final String subtitle;
  final List<String> palette;

  const HotelPhoto({
    required this.title,
    required this.subtitle,
    required this.palette,
  });

  factory HotelPhoto.fromJson(Map<String, dynamic> json) {
    return HotelPhoto(
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      palette: List<String>.from(json['palette'] as List<dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'palette': palette,
      };
}

/// Room option inside a hotel property.
class RoomTypeModel {
  final String id;
  final String name;
  final String bedType;
  final int sizeSqm;
  final int maxGuests;
  final int pricePerNight;
  final int breakfastPrice;
  final bool breakfastIncludedByDefault;
  final bool isRefundable;
  final List<String> amenities;

  const RoomTypeModel({
    required this.id,
    required this.name,
    required this.bedType,
    required this.sizeSqm,
    required this.maxGuests,
    required this.pricePerNight,
    required this.breakfastPrice,
    this.breakfastIncludedByDefault = false,
    required this.isRefundable,
    required this.amenities,
  });

  factory RoomTypeModel.fromJson(Map<String, dynamic> json) {
    return RoomTypeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      bedType: json['bedType'] as String,
      sizeSqm: json['sizeSqm'] as int,
      maxGuests: json['maxGuests'] as int,
      pricePerNight: json['pricePerNight'] as int,
      breakfastPrice: json['breakfastPrice'] as int,
      breakfastIncludedByDefault:
          (json['breakfastIncludedByDefault'] as bool?) ?? false,
      isRefundable: json['isRefundable'] as bool,
      amenities: List<String>.from(json['amenities'] as List<dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'bedType': bedType,
        'sizeSqm': sizeSqm,
        'maxGuests': maxGuests,
        'pricePerNight': pricePerNight,
        'breakfastPrice': breakfastPrice,
        'breakfastIncludedByDefault': breakfastIncludedByDefault,
        'isRefundable': isRefundable,
        'amenities': amenities,
      };
}

/// Hotel property loaded from local mock JSON.
class HotelModel {
  final String id;
  final String name;
  final String city;
  final String area;
  final String address;
  final int starRating;
  final double reviewScore;
  final String reviewLabel;
  final int reviewCount;
  final double distanceFromCenterKm;
  final int pricePerNight;
  final int originalPricePerNight;
  final String? promoBadge;
  final bool isRefundable;
  final String description;
  final List<String> facilities;
  final double latitude;
  final double longitude;
  final List<String> nearbyLandmarks;
  final String themeColorHex;
  final List<HotelPhoto> photos;
  final List<RoomTypeModel> rooms;

  const HotelModel({
    required this.id,
    required this.name,
    required this.city,
    required this.area,
    required this.address,
    required this.starRating,
    required this.reviewScore,
    required this.reviewLabel,
    required this.reviewCount,
    required this.distanceFromCenterKm,
    required this.pricePerNight,
    required this.originalPricePerNight,
    this.promoBadge,
    required this.isRefundable,
    required this.description,
    required this.facilities,
    required this.latitude,
    required this.longitude,
    required this.nearbyLandmarks,
    required this.themeColorHex,
    required this.photos,
    required this.rooms,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: json['id'] as String,
      name: json['name'] as String,
      city: json['city'] as String,
      area: json['area'] as String,
      address: json['address'] as String,
      starRating: json['starRating'] as int,
      reviewScore: (json['reviewScore'] as num).toDouble(),
      reviewLabel: json['reviewLabel'] as String,
      reviewCount: json['reviewCount'] as int,
      distanceFromCenterKm: (json['distanceFromCenterKm'] as num).toDouble(),
      pricePerNight: json['pricePerNight'] as int,
      originalPricePerNight: json['originalPricePerNight'] as int,
      promoBadge: json['promoBadge'] as String?,
      isRefundable: json['isRefundable'] as bool,
      description: json['description'] as String,
      facilities: List<String>.from(json['facilities'] as List<dynamic>),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      nearbyLandmarks:
          List<String>.from(json['nearbyLandmarks'] as List<dynamic>),
      themeColorHex: json['themeColorHex'] as String,
      photos: (json['photos'] as List<dynamic>)
          .map((e) => HotelPhoto.fromJson(e as Map<String, dynamic>))
          .toList(),
      rooms: (json['rooms'] as List<dynamic>)
          .map((e) => RoomTypeModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'city': city,
        'area': area,
        'address': address,
        'starRating': starRating,
        'reviewScore': reviewScore,
        'reviewLabel': reviewLabel,
        'reviewCount': reviewCount,
        'distanceFromCenterKm': distanceFromCenterKm,
        'pricePerNight': pricePerNight,
        'originalPricePerNight': originalPricePerNight,
        'promoBadge': promoBadge,
        'isRefundable': isRefundable,
        'description': description,
        'facilities': facilities,
        'latitude': latitude,
        'longitude': longitude,
        'nearbyLandmarks': nearbyLandmarks,
        'themeColorHex': themeColorHex,
        'photos': photos.map((e) => e.toJson()).toList(),
        'rooms': rooms.map((e) => e.toJson()).toList(),
      };
}

/// Parameters for searching hotels.
class HotelSearchQuery {
  final String destination;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int guests;
  final int rooms;

  const HotelSearchQuery({
    required this.destination,
    required this.checkInDate,
    required this.checkOutDate,
    this.guests = 2,
    this.rooms = 1,
  });

  int get nights {
    final diff = checkOutDate.difference(checkInDate).inDays;
    return diff < 1 ? 1 : diff;
  }

  HotelSearchQuery copyWith({
    String? destination,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    int? guests,
    int? rooms,
  }) {
    return HotelSearchQuery(
      destination: destination ?? this.destination,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      guests: guests ?? this.guests,
      rooms: rooms ?? this.rooms,
    );
  }
}
