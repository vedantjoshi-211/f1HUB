class ConstructorStandingModel {
  final String position;
  final String points;
  final String wins;
  final String constructorId;
  final String name;
  final String nationality;

  ConstructorStandingModel({
    required this.position,
    required this.points,
    required this.wins,
    required this.constructorId,
    required this.name,
    required this.nationality,
  });

  factory ConstructorStandingModel.fromJson(Map<String, dynamic> json) {
    final constructor = json['Constructor'] as Map<String, dynamic>? ?? {};

    return ConstructorStandingModel(
      position: json['position'] as String? ?? '',
      points: json['points'] as String? ?? '0',
      wins: json['wins'] as String? ?? '0',
      constructorId: constructor['constructorId'] as String? ?? '',
      name: constructor['name'] as String? ?? '',
      nationality: constructor['nationality'] as String? ?? '',
    );
  }
}
