import 'package:geolocator/geolocator.dart';

class SunsetCoordinates {
  final double latitude;
  final double longitude;

  const SunsetCoordinates(this.latitude, this.longitude);
}

abstract class LocationService {
  Future<SunsetCoordinates> getCurrentLocation();
}

class GpsLocationService implements LocationService {
  @override
  Future<SunsetCoordinates> getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Activa los servicios de ubicación del iPhone.');
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Concede permiso de ubicación desde Ajustes.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );

    return SunsetCoordinates(position.latitude, position.longitude);
  }
}
