/// Represents an airport with its IATA code and city metadata.
class AirportModel {
  final String code;
  final String city;
  final String name;
  final String country;

  const AirportModel({
    required this.code,
    required this.city,
    required this.name,
    required this.country,
  });

  factory AirportModel.fromJson(Map<String, dynamic> json) {
    return AirportModel(
      code: json['code'] as String,
      city: json['city'] as String,
      name: json['name'] as String,
      country: json['country'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'city': city,
        'name': name,
        'country': country,
      };
}
