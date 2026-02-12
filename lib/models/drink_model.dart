class Drink {
  String id; // add this
  String title;
  String image;
  String price;
  String rating;
  String reviews;
  String time;
  String category;
  bool isFavorite;

  Drink({
    required this.id, // initialize id
    required this.title,
    required this.image,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.time,
    required this.category,
    this.isFavorite = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id, // save id
    'title': title,
    'image': image,
    'price': price,
    'rating': rating,
    'reviews': reviews,
    'time': time,
    'category': category,
    'isFavorite': isFavorite,
  };

  factory Drink.fromMap(Map<String, dynamic> map) => Drink(
    id: map['id'] ?? '', // load id
    title: map['title'] ?? '',
    image: map['image'] ?? '',
    price: map['price'] ?? '',
    rating: map['rating'] ?? '',
    reviews: map['reviews'] ?? '',
    time: map['time'] ?? '',
    category: map['category'] ?? '',
    isFavorite: map['isFavorite'] ?? false,
  );
}
