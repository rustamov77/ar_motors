import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/car.dart';
import '../models/inquiry.dart';
import '../services/firestore_service.dart';

class AppState extends ChangeNotifier {
  final _fs = FirestoreService();

  List<Car> _cars = [];
  final List<Car> _favorites = [];
  List<Inquiry> _inquiries = [];
  String _selectedBrand = 'All';
  String _selectedBodyType = 'All';
  String _sortBy = 'popular';
  String _searchQuery = '';
  bool _onlyNew = false;

  // Расширенные фильтры
  String _fuelFilter = 'All';
  String _transmissionFilter = 'All';
  double? _minPrice;
  double? _maxPrice;
  int? _minYear;
  int? _maxYear;

  StreamSubscription<List<Inquiry>>? _inquiriesSubscription;

  AppState() {
    _fs.carsStream().listen((cars) {
      _cars = cars;
      notifyListeners();
    });

    // Подписываемся на заявки при изменении авторизации
    FirebaseAuth.instance.authStateChanges().listen(_onAuthChanged);
  }

  void _onAuthChanged(User? user) {
    _inquiriesSubscription?.cancel();
    if (user != null) {
      _inquiriesSubscription =
          _fs.userInquiriesStream(user.uid).listen((list) {
        _inquiries = list;
        notifyListeners();
      });
    } else {
      _inquiries = [];
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _inquiriesSubscription?.cancel();
    super.dispose();
  }

  List<Car> get cars => _filteredCars;
  List<Car> get allCars => _cars;
  List<Car> get favorites => _favorites;
  List<Inquiry> get inquiries => _inquiries;
  String get selectedBrand => _selectedBrand;
  String get selectedBodyType => _selectedBodyType;
  String get sortBy => _sortBy;
  bool get onlyNew => _onlyNew;

  String get fuelFilter => _fuelFilter;
  String get transmissionFilter => _transmissionFilter;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  int? get minYear => _minYear;
  int? get maxYear => _maxYear;

  /// Активны ли расширенные фильтры (для отображения индикатора/сброса).
  bool get hasAdvancedFilters =>
      _fuelFilter != 'All' ||
      _transmissionFilter != 'All' ||
      _minPrice != null ||
      _maxPrice != null ||
      _minYear != null ||
      _maxYear != null;

  /// Доступные значения топлива из каталога (для чипов фильтра).
  List<String> get fuelOptions {
    final set = _cars.map((c) => c.fuelType).where((e) => e.isNotEmpty).toSet();
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  /// Доступные значения коробки передач из каталога.
  List<String> get transmissionOptions {
    final set =
        _cars.map((c) => c.transmission).where((e) => e.isNotEmpty).toSet();
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  /// Границы цен в каталоге — для слайдера.
  (double, double) get priceBounds {
    if (_cars.isEmpty) return (0, 100000);
    final prices = _cars.map((c) => c.price).toList()..sort();
    return (prices.first, prices.last);
  }

  /// Границы годов выпуска в каталоге — для слайдера.
  (int, int) get yearBounds {
    if (_cars.isEmpty) return (2010, DateTime.now().year);
    final years = _cars.map((c) => c.year).toList()..sort();
    return (years.first, years.last);
  }

  List<Car> get _filteredCars {
    var result = _cars.where((car) {
      if (_selectedBrand != 'All' && car.brand != _selectedBrand) return false;
      if (_selectedBodyType != 'All' && car.bodyType != _selectedBodyType) return false;
      if (_onlyNew && !car.isNew) return false;
      if (_fuelFilter != 'All' && car.fuelType != _fuelFilter) return false;
      if (_transmissionFilter != 'All' && car.transmission != _transmissionFilter) return false;
      if (_minPrice != null && car.price < _minPrice!) return false;
      if (_maxPrice != null && car.price > _maxPrice!) return false;
      if (_minYear != null && car.year < _minYear!) return false;
      if (_maxYear != null && car.year > _maxYear!) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!car.fullName.toLowerCase().contains(q) &&
            !car.bodyType.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case 'price_asc':  result.sort((a, b) => a.price.compareTo(b.price)); break;
      case 'price_desc': result.sort((a, b) => b.price.compareTo(a.price)); break;
      case 'year':       result.sort((a, b) => b.year.compareTo(a.year));   break;
      case 'rating':     result.sort((a, b) => b.rating.compareTo(a.rating)); break;
    }
    return result;
  }

  bool isFavorite(String id) => _favorites.any((c) => c.id == id);

  void toggleFavorite(Car car) {
    if (isFavorite(car.id)) {
      _favorites.removeWhere((c) => c.id == car.id);
    } else {
      _favorites.add(car);
    }
    notifyListeners();
  }

  void setFilter({String? brand, String? bodyType, bool? onlyNew}) {
    if (brand != null) _selectedBrand = brand;
    if (bodyType != null) _selectedBodyType = bodyType;
    if (onlyNew != null) _onlyNew = onlyNew;
    notifyListeners();
  }

  void setSort(String sort) { _sortBy = sort; notifyListeners(); }
  void setSearch(String query) { _searchQuery = query; notifyListeners(); }

  /// Установить расширенные фильтры. Передавайте `clearX: true`, чтобы сбросить
  /// конкретное поле в значение «без ограничений».
  void setAdvancedFilters({
    String? fuel,
    String? transmission,
    double? minPrice,
    double? maxPrice,
    int? minYear,
    int? maxYear,
    bool clearPrice = false,
    bool clearYear = false,
  }) {
    if (fuel != null) _fuelFilter = fuel;
    if (transmission != null) _transmissionFilter = transmission;
    if (clearPrice) {
      _minPrice = null;
      _maxPrice = null;
    } else {
      if (minPrice != null) _minPrice = minPrice;
      if (maxPrice != null) _maxPrice = maxPrice;
    }
    if (clearYear) {
      _minYear = null;
      _maxYear = null;
    } else {
      if (minYear != null) _minYear = minYear;
      if (maxYear != null) _maxYear = maxYear;
    }
    notifyListeners();
  }

  Future<void> addInquiry(Inquiry inquiry) async {
    await _fs.addInquiry(inquiry);
    // Гость — добавляем локально, т.к. стрим не подключён
    if (FirebaseAuth.instance.currentUser == null) {
      _inquiries = [inquiry, ..._inquiries];
      notifyListeners();
    }
    // Авторизованный — стрим обновит список автоматически
  }

  void resetFilters() {
    _selectedBrand = 'All';
    _selectedBodyType = 'All';
    _onlyNew = false;
    _searchQuery = '';
    _fuelFilter = 'All';
    _transmissionFilter = 'All';
    _minPrice = null;
    _maxPrice = null;
    _minYear = null;
    _maxYear = null;
    notifyListeners();
  }
}
