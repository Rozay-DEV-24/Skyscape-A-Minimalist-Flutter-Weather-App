import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/weather_model.dart';

class WeatherService {
  final String apiKey;
  WeatherService(this.apiKey);

  Future<Position> getCurrentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      await Geolocator.openLocationSettings();
      throw Exception('Location services are disabled.');
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied) throw Exception('Location permission denied.');
    if (perm == LocationPermission.deniedForever) {
      throw Exception('Location permission permanently denied. Enable in Settings.');
    }
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<Weather> getOneCall(double lat, double lon) async {
    final uri = Uri.https('api.openweathermap.org', '/data/3.0/onecall', {
      'lat': lat.toString(),
      'lon': lon.toString(),
      'exclude': 'minutely,alerts', // trim payload
      'units': 'metric',
      'appid': apiKey,
    });

    final resp = await http.get(uri).timeout(const Duration(seconds: 15));
    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    }
    final j = jsonDecode(resp.body) as Map<String, dynamic>;
    // One Call: temp in j['current']['temp'], condition in j['current']['weather'][0]['main']
    final current = (j['current'] as Map<String, dynamic>);
    final temp = (current['temp'] as num).toDouble();
    final cond = ((current['weather'] as List).first as Map)['main']?.toString() ?? 'N/A';

    // Try to get a display name via reverse-geocoding (One Call doesn’t return it)
    final name = await tryReverseGeocode(lat, lon) ?? '';

    return Weather(cityName: name, temperature: temp, mainCondition: cond);
  }

  Future<String?> tryReverseGeocode(double lat, double lon) async {
    final placemarks = await placemarkFromCoordinates(lat, lon);
    if (placemarks.isEmpty) return null;
    final p = placemarks.first;
    return p.locality?.isNotEmpty == true
        ? p.locality
        : (p.subAdministrativeArea?.isNotEmpty == true
            ? p.subAdministrativeArea
            : p.administrativeArea);
  }
}
