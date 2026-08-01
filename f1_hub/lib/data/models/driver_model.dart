class DriverModel {
  final int? driverNumber;
  final String? broadcastName;
  final String? fullName;
  final String? nameAcronym;
  final String? teamName;
  final String? teamColour;
  final String? firstName;
  final String? lastName;
  final String? headshotUrl;
  final String? countryCode;

  DriverModel({
    this.driverNumber,
    this.broadcastName,
    this.fullName,
    this.nameAcronym,
    this.teamName,
    this.teamColour,
    this.firstName,
    this.lastName,
    this.headshotUrl,
    this.countryCode,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      driverNumber: json['driver_number'] as int?,
      broadcastName: json['broadcast_name'] as String?,
      fullName: json['full_name'] as String?,
      nameAcronym: json['name_acronym'] as String?,
      teamName: json['team_name'] as String?,
      teamColour: json['team_colour'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      headshotUrl: json['headshot_url'] as String?,
      countryCode: json['country_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driver_number': driverNumber,
      'broadcast_name': broadcastName,
      'full_name': fullName,
      'name_acronym': nameAcronym,
      'team_name': teamName,
      'team_colour': teamColour,
      'first_name': firstName,
      'last_name': lastName,
      'headshot_url': headshotUrl,
      'country_code': countryCode,
    };
  }
}
