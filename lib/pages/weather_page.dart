// lib/pages/weather_page.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});
  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  // Animations
  static const _animSunny = 'assets/sunny.json';
  static const _animRainy = 'assets/rainy.json';
  static const _animClouds = 'assets/clouds.json';
  static const _animSnow   = 'assets/snow.json';
  static const _animLoading = 'assets/loading.json'; // <— your new loader

  // Weather service
  final String apiKey = 'b8ffdf5945d950994297010b955ffbcd';
  late final WeatherService _svc = WeatherService(apiKey);

  Weather? _weather;
  String? _error;
  bool _loading = true;

  String _animFor(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return _animSunny;
      case 'rain':
      case 'drizzle':
      case 'thunderstorm':
        return _animRainy;
      case 'snow':
        return _animSnow;
      case 'clouds':
        return _animClouds;
      // gray/low-visibility → reuse clouds
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
      case 'sand':
      case 'ash':
      case 'squall':
      case 'tornado':
        return _animClouds;
      default:
        return _animClouds;
    }
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pos = await _svc.getCurrentPosition();
      final w = await _svc.getOneCall(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() => _weather = w);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final title = _error != null
        ? 'Oops'
        : (_weather?.cityName.isNotEmpty == true
            ? _weather!.cityName
            : _loading
                ? 'Loading...'
                : 'Your location');

    final body = _error ??
        (_weather != null
            ? '${_weather!.temperature.toStringAsFixed(1)}°C • ${_weather!.mainCondition}'
            : 'Loading...');

    final String animPath = (_error != null || _loading || _weather == null)
        ? _animClouds // show neutral weather art underneath loader
        : _animFor(_weather!.mainCondition);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Main weather content
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Weather animation (hidden by loader overlay when _loading)
                    Lottie.asset(
                      animPath,
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                    ),

                    if (!_loading)
                      Text(
                        body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20),
                      )
                    else
                      const SizedBox(height: 20),

                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _loading ? null : _fetch,
                      child: const Text('Refresh'),
                    ),
                  ],
                ),
              ),
            ),

            // Loading overlay (shown both on first load and while refreshing)
            if (_loading)
              Positioned.fill(
                child: Container(
                  color: Theme.of(context)
                      .colorScheme
                      .surface
                      .withOpacity(0.95),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        _animLoading,
                        width: 220,
                        height: 220,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Fetching weather...',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
