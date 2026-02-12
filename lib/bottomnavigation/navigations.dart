import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/navigation_controller.dart';
import '../screens/CartPage.dart';
import '../screens/Favorites.dart';
import 'package:project2/screens/Home.dart';

import '../screens/profile_page.dart';

class Navigations extends StatelessWidget {
  Navigations({super.key});

  final NavigationController navCtrl = Get.find<NavigationController>();
  final pages = [
    Home(),
    FavoritesPage(),
    CartPage(),
    ProfileScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Scaffold(
        body: pages[navCtrl.selectedIndex.value],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: navCtrl.selectedIndex.value,
          onTap: (index) {
            if (index == 1) {
              navCtrl.clearFavoriteNotification();
            }
            navCtrl.changeTab(index);
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey.shade600,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(Icons.favorite),
                  if (navCtrl.hasNewFavorite.value)
                    Positioned(
                      right: -6,
                      top: -2,
                      child: Container(
                        height: 10,
                        width: 10,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              label: "Favorites",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart),
              label: "Cart",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "Account",
            ),
          ],
        ),
      ),
    );
  }
}
