import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppSearchController extends GetxController {
  RxList<Map<String, dynamic>> allItems = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> filteredItems = <Map<String, dynamic>>[].obs;

  // HISTORY
  RxList<String> history = <String>[].obs;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> fetchAllItems() async {
    allItems.clear();

    Future<void> fetchCollection(String collection, String type) async {
      final snap = await firestore.collection(collection).get();
      allItems.addAll(snap.docs.map((doc) => {
        'id': doc.id,
        'name': doc['title'] ?? doc['name'] ?? 'No Name',
        'type': type,
        'category': doc['category'] ?? '',
        'data': doc.data(),
      }));
    }
    await fetchCollection('drinks', 'drink');
    await fetchCollection('other_drinks', 'other_drink');
    await fetchCollection('special_drinks', 'special_drink');
    await fetchCollection('promotions', 'promotion');

    filteredItems.value = List.from(allItems);
  }

  void search(String query) {
    if (query.isEmpty) {
      filteredItems.value = List.from(allItems);
    } else {
      final lowerQuery = query.toLowerCase();
      filteredItems.value = allItems.where((item) {
        final nameMatch = item['name'].toString().toLowerCase().contains(lowerQuery);
        final categoryMatch = (item['category']?.toString().toLowerCase() ?? '').contains(lowerQuery);
        return nameMatch || categoryMatch;
      }).toList();
    }
  }
  void addToHistory(String query) {
    if (query.trim().isEmpty) return;
    history.remove(query);
    history.insert(0, query);
    if (history.length > 10) history.removeLast();
  }

  void clearHistory() {
    history.clear();
  }
}
