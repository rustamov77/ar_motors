class Car {
  final String id;
  final String brand;
  final String model;
  final int year;
  final double price;
  final List<String> imageUrls;
  final String fuelType;
  final String transmission;
  final int mileage;
  final String color;
  final double engineVolume;
  final int horsepower;
  final String bodyType;
  final bool isNew;
  final double rating;
  final String description;

  const Car({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    this.imageUrls = const [],
    required this.fuelType,
    required this.transmission,
    required this.mileage,
    required this.color,
    required this.engineVolume,
    required this.horsepower,
    required this.bodyType,
    required this.isNew,
    required this.rating,
    required this.description,
  });

  String get imageUrl => imageUrls.isNotEmpty ? imageUrls.first : '';
  String get fullName => '$brand $model';
  String get priceFormatted => '\$${price.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]},',
  )}';

  factory Car.fromMap(String id, Map<String, dynamic> map) {
    final rawUrls = map['imageUrls'];
    final List<String> imageUrls;
    if (rawUrls is List && rawUrls.isNotEmpty) {
      imageUrls = List<String>.from(rawUrls);
    } else {
      final single = (map['imageUrl'] as String?) ?? '';
      imageUrls = single.isNotEmpty ? [single] : [];
    }

    return Car(
      id:            id,
      brand:         map['brand']        ?? '',
      model:         map['model']        ?? '',
      year:          (map['year']        ?? 2024) as int,
      price:         (map['price']       ?? 0).toDouble(),
      imageUrls:     imageUrls,
      fuelType:      map['fuelType']     ?? '',
      transmission:  map['transmission'] ?? '',
      mileage:       (map['mileage']     ?? 0) as int,
      color:         map['color']        ?? '',
      engineVolume:  (map['engineVolume'] ?? 0).toDouble(),
      horsepower:    (map['horsepower']  ?? 0) as int,
      bodyType:      map['bodyType']     ?? '',
      isNew:         map['isNew']        ?? true,
      rating:        (map['rating']      ?? 4.5).toDouble(),
      description:   map['description']  ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'brand':        brand,
    'model':        model,
    'year':         year,
    'price':        price,
    'imageUrl':     imageUrl,
    'imageUrls':    imageUrls,
    'fuelType':     fuelType,
    'transmission': transmission,
    'mileage':      mileage,
    'color':        color,
    'engineVolume': engineVolume,
    'horsepower':   horsepower,
    'bodyType':     bodyType,
    'isNew':        isNew,
    'rating':       rating,
    'description':  description,
  };

  Car copyWith({
    String? id, String? brand, String? model, int? year,
    double? price, List<String>? imageUrls, String? fuelType,
    String? transmission, int? mileage, String? color,
    double? engineVolume, int? horsepower, String? bodyType,
    bool? isNew, double? rating, String? description,
  }) {
    return Car(
      id:            id            ?? this.id,
      brand:         brand         ?? this.brand,
      model:         model         ?? this.model,
      year:          year          ?? this.year,
      price:         price         ?? this.price,
      imageUrls:     imageUrls     ?? this.imageUrls,
      fuelType:      fuelType      ?? this.fuelType,
      transmission:  transmission  ?? this.transmission,
      mileage:       mileage       ?? this.mileage,
      color:         color         ?? this.color,
      engineVolume:  engineVolume  ?? this.engineVolume,
      horsepower:    horsepower    ?? this.horsepower,
      bodyType:      bodyType      ?? this.bodyType,
      isNew:         isNew         ?? this.isNew,
      rating:        rating        ?? this.rating,
      description:   description   ?? this.description,
    );
  }
}
