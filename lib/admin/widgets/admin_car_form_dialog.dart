import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/car.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_theme.dart';

class AdminCarFormDialog extends StatefulWidget {
  final Car? car;
  const AdminCarFormDialog({super.key, this.car});

  @override
  State<AdminCarFormDialog> createState() => _AdminCarFormDialogState();
}

class _AdminCarFormDialogState extends State<AdminCarFormDialog> {
  final _fs = FirestoreService();
  bool _loading = false;
  bool _isNew = true;
  List<String> _imageUrls = [];
  bool _uploading = false;

  // Значение хранится на английском (ключ), подпись — на русском.
  static const _fuelOptions = {
    'Petrol': 'Бензин',
    'Diesel': 'Дизель',
    'Electro': 'Электро',
    'Hybrid': 'Гибрид',
    'Gas': 'Газ',
  };
  static const _transmissionOptions = {
    'Auto': 'Автомат',
    'Manual': 'Механика',
    'Robot': 'Робот',
    'Variator': 'Вариатор',
  };

  String? _fuelValue;
  String? _transmissionValue;

  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _price;
  late final TextEditingController _mileage;
  late final TextEditingController _color;
  late final TextEditingController _engine;
  late final TextEditingController _hp;
  late final TextEditingController _body;
  late final TextEditingController _rating;
  late final TextEditingController _desc;
  late final TextEditingController _imageUrlInput;

  @override
  void initState() {
    super.initState();
    final c = widget.car;
    _isNew = c?.isNew ?? true;
    _imageUrls = List<String>.from(c?.imageUrls ?? []);
    _brand = TextEditingController(text: c?.brand ?? '');
    _model = TextEditingController(text: c?.model ?? '');
    _year = TextEditingController(text: c?.year.toString() ?? '');
    _price = TextEditingController(text: c?.price.toString() ?? '');
    _fuelValue = _fuelOptions.containsKey(c?.fuelType) ? c?.fuelType : null;
    _transmissionValue =
        _transmissionOptions.containsKey(c?.transmission) ? c?.transmission : null;
    _mileage = TextEditingController(text: c?.mileage.toString() ?? '0');
    _color = TextEditingController(text: c?.color ?? '');
    _engine = TextEditingController(text: c?.engineVolume.toString() ?? '0');
    _hp = TextEditingController(text: c?.horsepower.toString() ?? '0');
    _body = TextEditingController(text: c?.bodyType ?? '');
    _rating = TextEditingController(text: c?.rating.toString() ?? '4.5');
    _desc = TextEditingController(text: c?.description ?? '');
    _imageUrlInput = TextEditingController();
  }

  @override
  void dispose() {
    for (final c in [
      _brand, _model, _year, _price, _mileage,
      _color, _engine, _hp, _body, _rating, _desc, _imageUrlInput,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked =
        await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      final bytes = await picked.readAsBytes();
      final ref = FirebaseStorage.instance
          .ref()
          .child('cars/${DateTime.now().millisecondsSinceEpoch}_${picked.name}');
      await ref.putData(
        bytes,
        SettableMetadata(contentType: picked.mimeType ?? 'image/jpeg'),
      );
      final url = await ref.getDownloadURL();
      setState(() {
        _imageUrls.add(url);
        _uploading = false;
      });
    } catch (e) {
      setState(() => _uploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки: $e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  void _addImageUrl() {
    final url = _imageUrlInput.text.trim();
    if (url.isEmpty) return;
    setState(() {
      _imageUrls.add(url);
      _imageUrlInput.clear();
    });
  }

  Future<void> _save() async {
    if (_brand.text.trim().isEmpty || _model.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Укажите марку и модель'), backgroundColor: AppTheme.error),
      );
      return;
    }

    setState(() => _loading = true);
    final car = Car(
      id: widget.car?.id ?? '',
      brand: _brand.text.trim(),
      model: _model.text.trim(),
      year: int.tryParse(_year.text) ?? 2024,
      price: double.tryParse(_price.text) ?? 0,
      imageUrls: _imageUrls,
      fuelType: _fuelValue ?? '',
      transmission: _transmissionValue ?? '',
      mileage: int.tryParse(_mileage.text) ?? 0,
      color: _color.text.trim(),
      engineVolume: double.tryParse(_engine.text) ?? 0,
      horsepower: int.tryParse(_hp.text) ?? 0,
      bodyType: _body.text.trim(),
      isNew: _isNew,
      rating: double.tryParse(_rating.text) ?? 4.5,
      description: _desc.text.trim(),
    );

    if (widget.car == null) {
      await _fs.addCar(car);
    } else {
      await _fs.updateCar(car);
    }

    if (mounted) {
      setState(() => _loading = false);
      Navigator.pop(context);
    }
  }

  Widget _field(String label, TextEditingController ctrl,
      {TextInputType type = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      decoration: InputDecoration(labelText: label),
    );
  }

  Widget _dropdown(String label, String? value, Map<String, String> options,
      ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      dropdownColor: Theme.of(context).cardTheme.color,
      decoration: InputDecoration(labelText: label),
      items: options.entries
          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
          .toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.car != null;

    return Dialog(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isEdit ? 'Редактировать автомобиль' : 'Новый автомобиль',
                      style: GoogleFonts.nunito(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close)),
                ],
              ),
            ),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Фотографии',
                      style: GoogleFonts.nunito(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ..._imageUrls.asMap().entries.map((e) {
                          final index = e.key;
                          final url = e.value;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Theme.of(context).dividerColor),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (ctx, e, st) => Container(
                                      color: Theme.of(context).colorScheme.surface,
                                      child: Icon(Icons.broken_image_outlined,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.3)),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: -6,
                                right: -6,
                                child: GestureDetector(
                                  onTap: () => setState(() => _imageUrls.removeAt(index)),
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: const BoxDecoration(
                                        color: Colors.black54, shape: BoxShape.circle),
                                    child: const Icon(Icons.close, color: Colors.white, size: 13),
                                  ),
                                ),
                              ),
                              if (index == 0)
                                Positioned(
                                  bottom: 6,
                                  left: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accent.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Cover',
                                      style: GoogleFonts.nunito(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),
                        GestureDetector(
                          onTap: _uploading ? null : _pickImage,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _uploading
                                    ? AppTheme.accent
                                    : Theme.of(context).dividerColor,
                              ),
                            ),
                            child: _uploading
                                ? const Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: AppTheme.accent),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_photo_alternate_outlined,
                                          color: AppTheme.accent.withValues(alpha: 0.8)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Загрузить',
                                        style: GoogleFonts.nunito(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.5),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _imageUrlInput,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            onSubmitted: (_) => _addImageUrl(),
                            decoration: const InputDecoration(
                              hintText: 'https://... (ссылка на изображение)',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(onPressed: _addImageUrl, child: const Text('Добавить')),
                      ],
                    ),
                    const SizedBox(height: 24),
                    LayoutBuilder(builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 560;
                      final fields = <Widget>[
                        _field('Марка', _brand),
                        _field('Модель', _model),
                        _field('Год', _year, type: TextInputType.number),
                        _field('Цена (\$)', _price, type: TextInputType.number),
                        _dropdown('Тип топлива', _fuelValue, _fuelOptions,
                            (v) => setState(() => _fuelValue = v)),
                        _dropdown('Трансмиссия', _transmissionValue,
                            _transmissionOptions,
                            (v) => setState(() => _transmissionValue = v)),
                        _field('Пробег (км)', _mileage, type: TextInputType.number),
                        _field('Цвет', _color),
                        _field('Объём двигателя (л)', _engine, type: TextInputType.number),
                        _field('Мощность (л.с.)', _hp, type: TextInputType.number),
                        _field('Тип кузова', _body),
                        _field('Рейтинг', _rating, type: TextInputType.number),
                      ];
                      if (!wide) {
                        return Column(
                          children: fields
                              .map((f) => Padding(
                                  padding: const EdgeInsets.only(bottom: 14), child: f))
                              .toList(),
                        );
                      }
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: fields
                            .map((f) =>
                                SizedBox(width: (constraints.maxWidth - 14) / 2, child: f))
                            .toList(),
                      );
                    }),
                    const SizedBox(height: 14),
                    _field('Описание', _desc),
                    const SizedBox(height: 14),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: SwitchListTile(
                        title: Text('Новый автомобиль',
                            style: GoogleFonts.nunito(
                                color: Theme.of(context).colorScheme.onSurface, fontSize: 14)),
                        value: _isNew,
                        onChanged: (v) => setState(() => _isNew = v),
                        activeThumbColor: AppTheme.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Отмена',
                        style: GoogleFonts.nunito(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: (_loading || _uploading) ? null : _save,
                    child: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(isEdit ? 'Сохранить' : 'Добавить'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
