import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const _key = 'locale';
  Locale _locale = const Locale('en');

  Locale get locale => _locale;
  bool get isRu => _locale.languageCode == 'ru';

  LocaleProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      _locale = Locale(saved);
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }

  AppStrings get s => isRu ? AppStrings.ru : AppStrings.en;
}

// ── Строки приложения ─────────────────────────────────────────────────────────

class AppStrings {
  // Общие
  final String all;
  final String cancel;
  final String soon;
  // Home
  final String premiumAutos;
  final String carsInStock;
  final String rating;
  final String support;
  final String searchHint;
  final String brand;
  final String sorting;
  final String onlyNew;
  final String foundCarsTemplate; // содержит {count}
  final String reset;
  final String noCarsFound;
  final String sortBy;
  final String sortPopularity;
  final String sortPriceAsc;
  final String sortPriceDesc;
  final String sortYear;
  final String sortRating;
  // Типы кузова
  final String sedan;
  final String crossover;
  final String hatchback;
  final String offroad;
  // Нав бар
  final String catalog;
  final String favorites;
  final String applications;
  final String profile;
  // Избранное
  final String noFavorites;
  final String noFavoritesSubtitle;
  // Заявки
  final String myApplications;
  final String newApplication;
  final String noApplications;
  final String noApplicationsSubtitle;
  final String generalRequest;
  // Форма заявки
  final String leaveRequest;
  final String fillNamePhone;
  final String sendError;
  final String applicationSent;
  final String managerWillContact;
  final String returnToCatalog;
  final String yourDetails;
  final String yourName;
  final String enterName;
  final String phoneNumber;
  final String messagePlaceholder;
  final String messageOptional;
  final String sendApplication;
  final String privacyAgreement;
  // Детали авто
  final String characteristics;
  final String description;
  final String fuel;
  final String transmission;
  final String mileage;
  final String newCar;
  final String color;
  final String capacity;
  final String power;
  final String body;
  final String condition;
  final String used;
  final String call;
  final String salesDepartment;
  final String callNow;
  final String yearLabel;  // суффикс года "2024 год / 2024 Year"
  final String yearSpec;   // название в спецификации
  // Профиль
  final String loginForAccess;
  final String welcomeBack;
  final String loginRegister;
  final String signOut;
  final String adminPanel;
  final String applicationSection;
  final String notifications;
  final String language;
  final String darkMode;
  final String references;
  final String contactUs;
  final String privacyPolicy;
  final String aboutApp;
  final String version;
  final String developer;
  // Карточка авто
  final String price;
  final String bu;
  final String newBadge;
  // Контакты (profile)
  final String writeOnTelegram;
  final String orDivider;
  // Расширенные фильтры
  final String filters;
  final String priceRange;
  final String yearRange;
  final String apply;
  final String anyValue;
  // Похожие авто
  final String similarCars;
  // Уведомления
  final String notificationsEnabled;
  final String notificationsDisabled;
  // Переводы значений топлива/коробки (хранятся в БД на английском)
  final Map<String, String> fuelLabels;
  final Map<String, String> transmissionLabels;
  final Map<String, String> colorLabels;
  // Единицы измерения
  final String unitKm;
  final String unitL;
  final String unitHp;

  const AppStrings({
    required this.all,
    required this.cancel,
    required this.soon,
    required this.premiumAutos,
    required this.carsInStock,
    required this.rating,
    required this.support,
    required this.searchHint,
    required this.brand,
    required this.sorting,
    required this.onlyNew,
    required this.foundCarsTemplate,
    required this.reset,
    required this.noCarsFound,
    required this.sortBy,
    required this.sortPopularity,
    required this.sortPriceAsc,
    required this.sortPriceDesc,
    required this.sortYear,
    required this.sortRating,
    required this.sedan,
    required this.crossover,
    required this.hatchback,
    required this.offroad,
    required this.catalog,
    required this.favorites,
    required this.applications,
    required this.profile,
    required this.noFavorites,
    required this.noFavoritesSubtitle,
    required this.myApplications,
    required this.newApplication,
    required this.noApplications,
    required this.noApplicationsSubtitle,
    required this.generalRequest,
    required this.leaveRequest,
    required this.fillNamePhone,
    required this.sendError,
    required this.applicationSent,
    required this.managerWillContact,
    required this.returnToCatalog,
    required this.yourDetails,
    required this.yourName,
    required this.enterName,
    required this.phoneNumber,
    required this.messagePlaceholder,
    required this.messageOptional,
    required this.sendApplication,
    required this.privacyAgreement,
    required this.characteristics,
    required this.description,
    required this.fuel,
    required this.transmission,
    required this.mileage,
    required this.newCar,
    required this.color,
    required this.capacity,
    required this.power,
    required this.body,
    required this.condition,
    required this.used,
    required this.call,
    required this.salesDepartment,
    required this.callNow,
    required this.yearLabel,
    required this.yearSpec,
    required this.loginForAccess,
    required this.welcomeBack,
    required this.loginRegister,
    required this.signOut,
    required this.adminPanel,
    required this.applicationSection,
    required this.notifications,
    required this.language,
    required this.darkMode,
    required this.references,
    required this.contactUs,
    required this.privacyPolicy,
    required this.aboutApp,
    required this.version,
    required this.developer,
    required this.price,
    required this.bu,
    required this.newBadge,
    required this.writeOnTelegram,
    required this.orDivider,
    required this.filters,
    required this.priceRange,
    required this.yearRange,
    required this.apply,
    required this.anyValue,
    required this.similarCars,
    required this.notificationsEnabled,
    required this.notificationsDisabled,
    this.fuelLabels = const {},
    this.transmissionLabels = const {},
    this.colorLabels = const {},
    required this.unitKm,
    required this.unitL,
    required this.unitHp,
  });

  /// Локализованное значение топлива (в БД хранится на английском).
  String fuelLabel(String key) => fuelLabels[key] ?? key;

  /// Локализованное значение коробки передач.
  String transmissionLabel(String key) => transmissionLabels[key] ?? key;

  /// Локализованное название цвета (в БД хранится на английском).
  String colorLabel(String key) => colorLabels[key] ?? key;

  /// "Found: 5 Cars" / "Найдено: 5 авто"
  String foundCarsText(int count) =>
      foundCarsTemplate.replaceAll('{count}', '$count');

  /// Локализованное название типа кузова по ключу (хранится на английском)
  String bodyTypeLabel(String typeKey) {
    switch (typeKey) {
      case 'All':       return all;
      case 'Sedan':     return sedan;
      case 'Crossover': return crossover;
      case 'Hatchback': return hatchback;
      case 'Offroad':   return offroad;
      default:          return typeKey;
    }
  }

  // ── Английская версия ──────────────────────────────────────────────────────
  static const AppStrings en = AppStrings(
    all: 'All',
    cancel: 'Cancel',
    soon: 'Soon!',
    premiumAutos: 'Premium Autos',
    carsInStock: 'Cars in stock',
    rating: 'Rating',
    support: 'Support',
    searchHint: 'Search for vehicles...',
    brand: 'Brand',
    sorting: 'Sorting',
    onlyNew: '✦ Only New',
    foundCarsTemplate: 'Found: {count} Cars',
    reset: 'Reset',
    noCarsFound: 'No cars found',
    sortBy: 'Sort by',
    sortPopularity: 'Popularity',
    sortPriceAsc: 'Price (ascending)',
    sortPriceDesc: 'Price (descending)',
    sortYear: 'Year',
    sortRating: 'Rating',
    sedan: 'Sedan',
    crossover: 'Crossover',
    hatchback: 'Hatchback',
    offroad: 'Offroad',
    catalog: 'Catalog',
    favorites: 'Favorites',
    applications: 'Applications',
    profile: 'Profile',
    noFavorites: 'No Favorites',
    noFavoritesSubtitle: 'Add your favorite cars by tapping the heart icon',
    myApplications: 'My Applications',
    newApplication: 'New Application',
    noApplications: 'No Applications',
    noApplicationsSubtitle: 'Your vehicle requests will appear here.',
    generalRequest: 'General Request',
    leaveRequest: 'Leave a request',
    fillNamePhone: 'Please fill in your name and phone number',
    sendError: 'Failed to send. Check your connection.',
    applicationSent: 'Application sent!',
    managerWillContact: 'Our manager will contact you as soon as possible.',
    returnToCatalog: 'Return to the catalog',
    yourDetails: 'Your Details',
    yourName: 'Your Name *',
    enterName: 'Enter your name',
    phoneNumber: 'Phone number *',
    messagePlaceholder: 'Ask a question or indicate a convenient time to call...',
    messageOptional: 'Message (optional)',
    sendApplication: 'Send Application',
    privacyAgreement: 'By clicking the button, you agree to the privacy policy',
    characteristics: 'Characteristics',
    description: 'Description',
    fuel: 'Fuel',
    transmission: 'Transmission',
    mileage: 'Mileage',
    newCar: 'New',
    color: 'Color',
    capacity: 'Capacity',
    power: 'Power',
    body: 'Body',
    condition: 'Condition',
    used: 'B/U',
    call: 'Call',
    salesDepartment: 'Sales Department',
    callNow: 'Call Now',
    yearLabel: 'Year',
    yearSpec: 'Year',
    loginForAccess: 'Login for full access',
    welcomeBack: 'Welcome back!',
    loginRegister: 'Login / Register',
    signOut: 'Sign Out',
    adminPanel: 'Admin Panel',
    applicationSection: 'Application',
    notifications: 'Notifications',
    language: 'Language',
    darkMode: 'Dark mode',
    references: 'References',
    contactUs: 'Contact Us',
    privacyPolicy: 'Privacy Policy',
    aboutApp: 'About App',
    version: 'Version',
    developer: 'Developer',
    price: 'Price',
    bu: 'B/U',
    newBadge: 'New',
    writeOnTelegram: 'Write on Telegram',
    orDivider: 'or',
    filters: 'Filters',
    priceRange: 'Price, \$',
    yearRange: 'Year',
    apply: 'Apply',
    anyValue: 'Any',
    similarCars: 'Similar cars',
    notificationsEnabled: 'Notifications enabled',
    notificationsDisabled: 'Notifications disabled',
    unitKm: 'km',
    unitL: 'l',
    unitHp: 'h.p.',
  );

  // ── Русская версия ────────────────────────────────────────────────────────
  static const AppStrings ru = AppStrings(
    all: 'Все',
    cancel: 'Отмена',
    soon: 'Скоро!',
    premiumAutos: 'Премиальные авто',
    carsInStock: 'Авто в наличии',
    rating: 'Рейтинг',
    support: 'Поддержка',
    searchHint: 'Поиск автомобиля...',
    brand: 'Марка',
    sorting: 'Сортировка',
    onlyNew: '✦ Только новые',
    foundCarsTemplate: 'Найдено: {count} авто',
    reset: 'Сбросить',
    noCarsFound: 'Автомобили не найдены',
    sortBy: 'Сортировать по',
    sortPopularity: 'По популярности',
    sortPriceAsc: 'Цена (возрастание)',
    sortPriceDesc: 'Цена (убывание)',
    sortYear: 'Год',
    sortRating: 'Рейтинг',
    sedan: 'Седан',
    crossover: 'Кроссовер',
    hatchback: 'Хэтчбек',
    offroad: 'Внедорожник',
    catalog: 'Каталог',
    favorites: 'Избранное',
    applications: 'Заявки',
    profile: 'Профиль',
    noFavorites: 'Нет избранного',
    noFavoritesSubtitle:
        'Добавляйте понравившиеся авто, нажав на значок сердца',
    myApplications: 'Мои заявки',
    newApplication: 'Новая заявка',
    noApplications: 'Нет заявок',
    noApplicationsSubtitle: 'Ваши заявки на автомобили появятся здесь.',
    generalRequest: 'Общий запрос',
    leaveRequest: 'Оставить заявку',
    fillNamePhone: 'Заполните имя и номер телефона',
    sendError: 'Ошибка отправки. Проверьте соединение.',
    applicationSent: 'Заявка отправлена!',
    managerWillContact:
        'Наш менеджер свяжется с вами в ближайшее время.',
    returnToCatalog: 'Вернуться в каталог',
    yourDetails: 'Ваши данные',
    yourName: 'Ваше имя *',
    enterName: 'Введите ваше имя',
    phoneNumber: 'Номер телефона *',
    messagePlaceholder:
        'Задайте вопрос или укажите удобное время для звонка...',
    messageOptional: 'Сообщение (по желанию)',
    sendApplication: 'Отправить заявку',
    privacyAgreement:
        'Нажимая кнопку, вы соглашаетесь с политикой конфиденциальности',
    characteristics: 'Характеристики',
    description: 'Описание',
    fuel: 'Топливо',
    transmission: 'Коробка',
    mileage: 'Пробег',
    newCar: 'Новый',
    color: 'Цвет',
    capacity: 'Объём',
    power: 'Мощность',
    body: 'Кузов',
    condition: 'Состояние',
    used: 'Б/У',
    call: 'Позвонить',
    salesDepartment: 'Отдел продаж',
    callNow: 'Позвонить',
    yearLabel: 'год',
    yearSpec: 'Год',
    loginForAccess: 'Войдите для полного доступа',
    welcomeBack: 'С возвращением!',
    loginRegister: 'Войти / Зарегистрироваться',
    signOut: 'Выйти',
    adminPanel: 'Панель администратора',
    applicationSection: 'Приложение',
    notifications: 'Уведомления',
    language: 'Язык',
    darkMode: 'Тёмный режим',
    references: 'Справочник',
    contactUs: 'Связаться с нами',
    privacyPolicy: 'Политика конфиденциальности',
    aboutApp: 'О приложении',
    version: 'Версия',
    developer: 'Разработчик',
    price: 'Цена',
    bu: 'Б/У',
    newBadge: 'Новый',
    writeOnTelegram: 'Написать в Telegram',
    orDivider: 'или',
    filters: 'Фильтры',
    priceRange: 'Цена, \$',
    yearRange: 'Год выпуска',
    apply: 'Применить',
    anyValue: 'Любой',
    similarCars: 'Похожие авто',
    notificationsEnabled: 'Уведомления включены',
    notificationsDisabled: 'Уведомления выключены',
    fuelLabels: {
      'Petrol': 'Бензин',
      'Gasoline': 'Бензин',
      'Diesel': 'Дизель',
      'Electro': 'Электро',
      'Electric': 'Электро',
      'Hybrid': 'Гибрид',
      'Gas': 'Газ',
      'LPG': 'Газ',
    },
    transmissionLabels: {
      'Auto': 'Автомат',
      'Automatic': 'Автомат',
      'Manual': 'Механика',
      'Mechanics': 'Механика',
      'Mechanical': 'Механика',
      'Robot': 'Робот',
      'Variator': 'Вариатор',
      'CVT': 'Вариатор',
    },
    colorLabels: {
      'Black': 'Чёрный',
      'White': 'Белый',
      'Grey': 'Серый',
      'Gray': 'Серый',
      'Silver': 'Серебристый',
      'Red': 'Красный',
      'Blue': 'Синий',
      'Dark Blue': 'Тёмно-синий',
      'Green': 'Зелёный',
      'Yellow': 'Жёлтый',
      'Orange': 'Оранжевый',
      'Brown': 'Коричневый',
      'Beige': 'Бежевый',
      'Gold': 'Золотистый',
      'Purple': 'Фиолетовый',
    },
    unitKm: 'км',
    unitL: 'л',
    unitHp: 'л.с.',
  );
}
