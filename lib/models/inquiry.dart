class Inquiry {
  final String id;
  final String userId;
  final String carId;
  final String carName;
  final String carPrice;
  final String name;
  final String phone;
  final String message;
  final DateTime createdAt;
  final String status;

  const Inquiry({
    required this.id,
    this.userId = '',
    required this.carId,
    required this.carName,
    required this.carPrice,
    required this.name,
    required this.phone,
    required this.message,
    required this.createdAt,
    this.status = 'New',
  });

  factory Inquiry.fromMap(String id, Map<String, dynamic> map) {
    return Inquiry(
      id:        id,
      userId:    map['userId']   ?? '',
      carId:     map['carId']    ?? '',
      carName:   map['carName']  ?? '',
      carPrice:  map['carPrice'] ?? '',
      name:      map['name']     ?? '',
      phone:     map['phone']    ?? '',
      message:   map['message']  ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      status:    map['status']   ?? 'New',
    );
  }

  Map<String, dynamic> toMap() => {
    'userId':    userId,
    'carId':     carId,
    'carName':   carName,
    'carPrice':  carPrice,
    'name':      name,
    'phone':     phone,
    'message':   message,
    'createdAt': createdAt.toIso8601String(),
    'status':    status,
  };

  Inquiry copyWith({String? status}) => Inquiry(
    id:        id,
    userId:    userId,
    carId:     carId,
    carName:   carName,
    carPrice:  carPrice,
    name:      name,
    phone:     phone,
    message:   message,
    createdAt: createdAt,
    status:    status ?? this.status,
  );
}