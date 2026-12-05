
class Cafe {
  final String name;
  final double lat;
  final double lng;

  const Cafe({
    required this.name,
    required this.lat,
    required this.lng,
  });
}

const List<Cafe> cafes = [
  Cafe(
    name: 'Cilantro Tahrir',
    lat: 30.043669,
    lng: 31.2376639,
  ),
  Cafe(
    name: 'Brown Nose Coffee',
    lat: 30.0092455,
    lng: 31.4032927,
  ),
  Cafe(
    name: 'Café Barbera Egypt',
    lat: 30.0291416,
    lng: 31.4093379,
  ),
  Cafe(
    name: 'SeelaZ',
    lat: 30.0491635,
    lng: 31.4415766,
  ),
];
