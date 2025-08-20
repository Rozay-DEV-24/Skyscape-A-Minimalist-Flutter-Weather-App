# Skyscape — A Minimalist Flutter Weather App

A clean, single-screen weather app built with **Flutter + Dart**. It fetches **current conditions** from **OpenWeather One Call 3.0** using the user's **GPS location**, maps the condition to **Lottie animations** (sunny, rainy, clouds, snow), and shows a polished loading overlay while data is fetched or refreshed.

---

## ✨ Features
- **Current weather by GPS** (lat/lon) via OpenWeather **One Call 3.0**
- **Reverse-geocoded display name** (city/region) using `geocoding` plugin
- **Lottie animations** mapped to OpenWeather’s `weather[0].main` (Clear/Rain/Snow/Clouds + gray-sky fallbacks)
- **Loading overlay** (Lottie) for first load and refreshes
- **Resilient network flow**: HTTPS, timeouts, clear error messages
- **Minimal UI**: one page, refresh button, neat typography

---

## 🧠 Architecture & Data Flow
```
User grants location
       ↓
Geolocator → getCurrentPosition()  ──────────────┐
       ↓                                         │
(lat, lon)                                       │
       ↓                                         │
OpenWeather One Call 3.0 (current)               │
       ↓                                         │
JSON → Weather model (temp, condition)           │
       ↓                                         │
UI: title (reverse-geocode city) + temp + anim ←─┘
                       ↑
  Geocoding reverse lookup (lat,lon → city)
```

**Key modules**
- `lib/pages/weather_page.dart` — UI + Lottie animation selection + loading overlay
- `lib/services/weather_service.dart` — location permissions, One Call 3.0 fetch, reverse geocoding helper
- `lib/models/weather_model.dart` — simple data model (cityName, temperature, mainCondition)
- `android/app/src/main/AndroidManifest.xml` — location + internet permissions
- `android/app/build.gradle.kts` — (if needed) NDK pin for Android plugins

---

## 🧰 Tech Stack (Scope)
**Framework:** Flutter (Dart)  
**Packages:** `http`, `geolocator`, `geocoding`, `lottie`, `intl`  
**APIs:** OpenWeather **One Call 3.0** (`/data/3.0/onecall`)  
**Platforms:** Android (tested), iOS-compatible with equivalent plist settings  
**Build tooling:** Android SDK; optional NDK side-by-side (see Troubleshooting)

---

## 📁 Project Structure
```
lib/
  models/
    weather_model.dart
  pages/
    weather_page.dart
  services/
    weather_service.dart
assets/
  sunny.json
  rainy.json
  clouds.json
  snow.json
  loading.json
android/
  app/
    src/main/AndroidManifest.xml
    build.gradle.kts
pubspec.yaml
```

---

## 🔐 Configuration
### API Key
Use your OpenWeather API key securely via **dart-define**:
```bash
flutter run --dart-define=OWM_API_KEY=YOUR_KEY_HERE
# or
flutter build apk --dart-define=OWM_API_KEY=YOUR_KEY_HERE
```
Read it in Dart:
```dart
const kOwmKey = String.fromEnvironment('OWM_API_KEY');
```

> The sample page may hardcode the key for simplicity; prefer `--dart-define` for production.

### Permissions
**AndroidManifest.xml**
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

**iOS (Info.plist)**
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We use your location to fetch local weather.</string>
```

---

## 🚀 Run
1. Install Flutter + Android SDK (and Xcode for iOS).
2. In project root:
   ```bash
   flutter clean
   flutter pub get
   flutter run --dart-define=OWM_API_KEY=YOUR_KEY
   ```
3. Ensure emulator/device has a valid location (set a mock location if needed).

---

## 🌐 API Endpoints Used
- **One Call 3.0 (current/hours/daily bundle):**  
  `https://api.openweathermap.org/data/3.0/onecall?lat={LAT}&lon={LON}&exclude=minutely,alerts&units=metric&appid={API_KEY}`
- **Reverse Geocoding (plugin-based):** `geocoding` package.  
  > Alternatively: OpenWeather Geo API `/geo/1.0/reverse` for a remote lookup.

**Payload fields used:**
- `current.temp` → °C
- `current.weather[0].main` → condition (`Clear|Clouds|Rain|Snow|...`)

---

## 🧩 Lottie Mapping
```
Clear        → assets/sunny.json
Rain/Drizzle/Thunderstorm → assets/rainy.json
Snow         → assets/snow.json
Clouds + gray-sky (Mist/Smoke/Haze/Dust/Fog/Sand/Ash/Squall/Tornado) → assets/clouds.json
Loading      → assets/loading.json (overlay only)
```

Add these to `pubspec.yaml`:
```yaml
flutter:
  assets:
    - assets/sunny.json
    - assets/rainy.json
    - assets/clouds.json
    - assets/snow.json
    - assets/loading.json
```

---

## 🧪 Troubleshooting
- **HTTP 400 / “no location specified”**  
  Use One Call with **lat/lon** (not `q=city`). Ensure emulator/device has a location.
- **Network blocked / Cleartext**  
  Use **HTTPS** endpoints.
- **Permission errors / hangs**  
  Request location perms; ensure device location services are ON.
- **Android NDK mismatch** (plugins require NDK 27):  
  In `android/app/build.gradle.kts`:
  ```kotlin
  android { ndkVersion = "27.0.12077973" }
  ```
  Then install NDK 27 in Android Studio → SDK Manager → SDK Tools.
- **Rate limits**  
  Free OpenWeather tiers can throttle; back off or cache.

---

## 📄 License
MIT (adjust as needed).

---

## 🙏 Credits
- Weather data by [OpenWeather](https://openweathermap.org/)
- Animations via [LottieFiles](https://lottiefiles.com/) (attribution per each asset)
- Flutter community packages: `geolocator`, `geocoding`, `lottie`, `http`
