class DriverStandingModel {
  final String position;
  final String points;
  final String wins;
  final String driverId;
  final String givenName;
  final String familyName;
  final String nationality;
  final String constructorId;
  final String constructorName;
  final String permanentNumber;

  DriverStandingModel({
    required this.position,
    required this.points,
    required this.wins,
    required this.driverId,
    required this.givenName,
    required this.familyName,
    required this.nationality,
    required this.constructorId,
    required this.constructorName,
    required this.permanentNumber,
  });

  factory DriverStandingModel.fromJson(Map<String, dynamic> json) {
    final driver = json['Driver'] as Map<String, dynamic>? ?? {};
    final constructors = json['Constructors'] as List<dynamic>? ?? [];
    final constructor = constructors.isNotEmpty ? constructors[0] as Map<String, dynamic> : {};

    return DriverStandingModel(
      position: json['position'] as String? ?? '',
      points: json['points'] as String? ?? '0',
      wins: json['wins'] as String? ?? '0',
      driverId: driver['driverId'] as String? ?? '',
      givenName: driver['givenName'] as String? ?? '',
      familyName: driver['familyName'] as String? ?? '',
      nationality: driver['nationality'] as String? ?? '',
      constructorId: constructor['constructorId'] as String? ?? '',
      constructorName: constructor['name'] as String? ?? '',
      permanentNumber: driver['permanentNumber'] as String? ?? '',
    );
  }
}
