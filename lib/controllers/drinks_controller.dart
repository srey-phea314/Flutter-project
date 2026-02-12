import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/drink_model.dart';

class DrinksController extends GetxController {
  RxList<Drink> drinks = <Drink>[].obs;
  RxList<String> favoriteDrinkIds = <String>[].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
    fetchDrinks();
  }

  // Fetch drinks dynamically from Firestore
  void fetchDrinks() {
    _firestore.collection('drinks').snapshots().listen((snapshot) {
      drinks.value = snapshot.docs.map((doc) {
        final data = doc.data();
        return Drink(
          id: doc.id,
          title: data['title'] ?? 'No Title',
          image: data['image'] ?? '',
          price: data['price']?.toString() ?? '0',
          rating: data['rating']?.toString() ?? '4.5',
          reviews: data['reviews']?.toString() ?? '0',
          time: data['time'] ?? '',
          category: data['category'] ?? '',
        );
      }).toList();
    });
  }

  void toggleFavorite(Drink drink) {
    if (favoriteDrinkIds.contains(drink.id)) {
      favoriteDrinkIds.remove(drink.id);
    } else {
      favoriteDrinkIds.add(drink.id);
    }
    saveFavorites();
  }

  bool isFavorite(String id) => favoriteDrinkIds.contains(id);

  void loadFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? saved = prefs.getStringList('favoriteDrinkIds');
    if (saved != null) favoriteDrinkIds.value = saved;
  }

  void saveFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setStringList('favoriteDrinkIds', favoriteDrinkIds.toList());
  }
}
