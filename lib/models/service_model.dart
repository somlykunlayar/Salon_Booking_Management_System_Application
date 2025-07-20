class Service {
  String id;
  String name;
  double price;
  int duration;
  String imageUrl;

  Service({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.imageUrl,
  });

  // Map Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'serviceName': name,
      'price': price,
      'duration': duration,
      'image': imageUrl,
    };
  }

  //  Service ຈາກ Firestore
  factory Service.fromMap(Map<String, dynamic> map, String docId) {
    return Service(
      id: docId,
      name: map['serviceName'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      duration: (map['duration'] as num?)?.toInt() ?? 0,
      imageUrl: map['image'] ?? '', 
    );
  }
}
