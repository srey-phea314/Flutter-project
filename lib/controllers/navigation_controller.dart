import 'package:get/get.dart';

class NavigationController extends GetxController {
  var selectedIndex = 0.obs;
  var hasNewFavorite = false.obs;

  // Change BottomNavigation tab
  void changeTab(int index) {
    selectedIndex.value = index;
  }

  // Show red dot notification on Favorites icon
  void showFavoriteNotification() {
    hasNewFavorite.value = true;
  }

  // Clear notification
  void clearFavoriteNotification() {
    hasNewFavorite.value = false;
  }

  // 🔥 Jump directly to Favorites tab
  void goToFavorites() {
    selectedIndex.value = 1; // Favorites tab index
    showFavoriteNotification(); // show red dot
  }
}
