import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class DeliveryLocationController extends GetxController {
  Rx<LatLng> selectedLocation = LatLng(11.5564, 104.9282).obs; // default Phnom Penh
  RxString address = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _getCurrentLocation();
  }

  // Get current device location
  void _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      address.value = "Location services are disabled";
      return;
    }

    // Check permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        address.value = "Location permission denied";
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      address.value = "Location permissions are permanently denied";
      return;
    }

    // Get position
    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    selectedLocation.value = LatLng(position.latitude, position.longitude);

    // Convert to address
    await _updateAddress(position.latitude, position.longitude);
  }

  Future<void> updateLocation(LatLng newLocation) async {
    selectedLocation.value = newLocation;
    await _updateAddress(newLocation.latitude, newLocation.longitude);
  }

  Future<void> _updateAddress(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        address.value = '${place.street}, ${place.locality}, ${place.country}';
      }
    } catch (e) {
      address.value = '';
    }
  }
}
