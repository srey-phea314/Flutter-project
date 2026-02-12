import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'controllers/guest_controller.dart';
import 'firebase_options.dart';
import 'splash.dart';
import 'package:device_preview/device_preview.dart';
import 'controllers/search_controller.dart';
import 'controllers/drinks_controller.dart';
import 'controllers/promotions_controller.dart';
import 'controllers/navigation_controller.dart';
import 'controllers/delivery_location_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize controllers only once
  Get.put(GuestController(),permanent: true);
  Get.put(DrinksController());
  Get.put(PromotionsController());
  Get.put(NavigationController());
  Get.put(DeliveryLocationController());
  Get.put(AppSearchController ());
  runApp(
    DevicePreview(
      enabled: true,
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      useInheritedMediaQuery: true,
      builder: DevicePreview.appBuilder,
      home: const SplashScreen(),
    );
  }
}
