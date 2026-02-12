import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/drinks_controller.dart';
import 'package:project2/screens/Home.dart';
import '../screens/Favorites.dart';
import 'package:project2/bottomnavigation/navigations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home:  Navigations(),
    );
  }
}
