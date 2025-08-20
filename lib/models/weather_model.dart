class Weather {
  final String cityName;
  final double temperature;
  final String mainCondition;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.mainCondition,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? '').toString();
    final main = (json['main'] as Map<String, dynamic>?) ?? {};
    final weatherArr = (json['weather'] as List?) ?? const [];

    final temp = (main['temp'] as num?)?.toDouble();
    final cond = weatherArr.isNotEmpty
        ? (weatherArr.first as Map)['main']?.toString() ?? 'N/A'
        : 'N/A';

    if (temp == null || name.isEmpty) {
      throw FormatException('Missing temp/name in payload');
    }

    return Weather(
      cityName: name,
      temperature: temp,
      mainCondition: cond,
    );
    }
}
