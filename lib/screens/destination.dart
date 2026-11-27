class Destination {
  final String name;
  final String capital;
  final String region;
  final int population;
  final String flagUrl;

  Destination({
    required this.name,
    required this.capital,
    required this.region,
    required this.population,
    required this.flagUrl,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    final capital = json['capital'] as String?;
    final code = (json['alpha2Code'] as String).toLowerCase();

    return Destination(
      name: json['name'] as String,
      capital: capital == null || capital.isEmpty ? 'N/A' : capital,
      region: json['region'] as String,
      population: json['population'] as int,
      flagUrl: 'https://flagcdn.com/w80/$code.png',
    );
  }

  // Convert Destination object into a Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'capital': capital,
      'region': region,
      'population': population,
      'flagUrl': flagUrl,
    };
  }

  // Convert SQLite Map back into a Destination object
  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      name: map['name'] as String,
      capital: map['capital'] as String,
      region: map['region'] as String,
      population: map['population'] as int,
      flagUrl: map['flagUrl'] as String,
    );
  }
}