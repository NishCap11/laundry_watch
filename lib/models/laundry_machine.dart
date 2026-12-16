// Owner: Dinie — LaundryMachine data model.

class LaundryMachine {
  final String id;
  final String name;
  final String mahallah; 
  final String type; 
  final bool isFree;
  final int minutesLeft; 
  final double price; 
  final bool isFavourite;
  final DateTime createdAt; 

  const LaundryMachine({
    required this.id,
    required this.name,
    required this.mahallah,
    required this.type,
    required this.isFree,
    required this.minutesLeft,
    required this.price,
    this.isFavourite = false,
    required this.createdAt,
  });

  
  LaundryMachine copyWith({
    String? name,
    String? mahallah,
    String? type,
    bool? isFree,
    int? minutesLeft,
    double? price,
    bool? isFavourite,
  }) {
    return LaundryMachine(
      id: id, 
      name: name ?? this.name,
      mahallah: mahallah ?? this.mahallah,
      type: type ?? this.type,
      isFree: isFree ?? this.isFree,
      minutesLeft: minutesLeft ?? this.minutesLeft,
      price: price ?? this.price,
      isFavourite: isFavourite ?? this.isFavourite,
      createdAt: createdAt, 
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mahallah': mahallah,
      'type': type,
      'isFree': isFree,
      'minutesLeft': minutesLeft,
      'price': price,
      'isFavourite': isFavourite,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  
  factory LaundryMachine.fromJson(Map<String, dynamic> json) {
    return LaundryMachine(
      id: json['id'] as String,
      name: json['name'] as String,
      mahallah: json['mahallah'] as String,
      type: json['type'] as String,
      isFree: json['isFree'] as bool,
      minutesLeft: (json['minutesLeft'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      isFavourite: json['isFavourite'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
