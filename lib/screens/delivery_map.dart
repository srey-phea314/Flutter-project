import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/delivery_location_controller.dart';

class DeliveryMap extends StatelessWidget {
  DeliveryMap({super.key});

  final ctrl = Get.find<DeliveryLocationController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.hardEdge,
        child: FlutterMap(
          options: MapOptions(
            center: ctrl.selectedLocation.value,
            zoom: 15,
            onTap: (_, point) {
              ctrl.updateLocation(point); // update location & address
            },
          ),
          children: [
            TileLayer(
              urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
              userAgentPackageName: 'com.example.app',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: ctrl.selectedLocation.value,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.location_pin,
                    color: Color(0xFFB54A10),
                    size: 40,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
