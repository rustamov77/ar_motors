import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/car.dart';
import '../services/firestore_service.dart';
import '../widgets/app_theme.dart';

class CarFormScreen extends StatefulWidget {
  final Car? car;
  const CarFormScreen({super.key, this.car});

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _fs = FirestoreService();
  bool _loading = false;
  bool _isNew = true;

  List<String> _imageUrls = [];
  bool _uploadingImage = false;
  double _uploadProgress = 0;

  static const _fuelOptions = ['Petrol', 'Diesel', 'Electro', 'Hybrid', 'Gas'];
  static const _transmissionOptions = ['Auto', 'Manual', 'Robot', 'Variator'];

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

  @override
  void initState() {
    super.initState();
    final c = widget.car;
    _isNew        = c?.isNew ?? true;
    _imageUrls    = List<String>.from(c?.imageUrls ?? []);
    _brand        = TextEditingController(text: c?.brand ?? '');
    _model        = TextEditingController(text: c?.model ?? '');
    _year         = TextEditingController(text: c?.year.toString() ?? '');
    _price        = TextEditingController(text: c?.price.toString() ?? '');
    _fuelValue         = _fuelOptions.contains(c?.fuelType) ? c?.fuelType : null;
    _transmissionValue = _transmissionOptions.contains(c?.transmission) ? c?.transmission : null;
    _mileage      = TextEditingController(text: c?.mileage.toString() ?? '0');
    _color        = TextEditingController(text: c?.color ?? '');
    _engine       = TextEditingController(text: c?.engineVolume.toString() ?? '0');
    _hp           = TextEditingController(text: c?.horsepower.toString() ?? '0');
    _body         = TextEditingController(text: c?.bodyType ?? '');
    _rating       = TextEditingController(text: c?.rating.toString() ?? '4.5');
    _desc         = TextEditingController(text: c?.description ?? '');
  }

  @override
  void dispose() {
    for (final c in [
      _brand, _model, _year, _price,
      _mileage, _color, _engine, _hp, _body, _rating, _desc,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;

    setState(() {
      _uploadingImage = true;
      _uploadProgress = 0;
    });

    try {
      final file = File(picked.path);
      final fileName = 'cars/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child(fileName);
      final task = ref.putFile(file);

      task.snapshotEvents.listen((snap) {
        if (snap.totalBytes > 0) {
          setState(() => _uploadProgress = snap.bytesTransferred / snap.totalBytes);
        }
      });

      await task;
      final url = await ref.getDownloadURL();
      setState(() {
        _imageUrls.add(url);
        _uploadingImage = false;
        _uploadProgress = 0;
      });
    } catch (e) {
      setState(() { _uploadingImage = false; _uploadProgress = 0; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload error: $e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Future<void> _addUrlDialog() async {
    final ctrl = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).cardTheme.color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Add Image URL',
          style: GoogleFonts.nunito(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: const InputDecoration(hintText: 'https://...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
              style: GoogleFonts.nunito(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: Text('Add', style: GoogleFonts.nunito(color: AppTheme.accent)),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (url != null && url.isNotEmpty) {
      setState(() => _imageUrls.add(url));
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppTheme.accent),
              title: Text('Choose from gallery',
                style: GoogleFonts.nunito(color: Theme.of(context).colorScheme.onSurface)),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppTheme.accent),
              title: Text('Take a photo',
                style: GoogleFonts.nunito(color: Theme.of(context).colorScheme.onSurface)),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
            ),
            ListTile(
              leading: const Icon(Icons.link, color: AppTheme.accent),
              title: Text('Enter URL',
                style: GoogleFonts.nunito(color: Theme.of(context).colorScheme.onSurface)),
              onTap: () { Navigator.pop(context); _addUrlDialog(); },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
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

    if (mounted) { setState(() => _loading = false); Navigator.pop(context); }
  }

  Widget _field(String label, TextEditingController ctrl,
      {TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _dropdownField(String label, String? value, List<String> options,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        dropdownColor: Theme.of(context).cardTheme.color,
        decoration: InputDecoration(labelText: label),
        items: options
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.car != null;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(isEdit ? 'Edit Car' : 'Add Car')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [

          // ── Photos section ────────────────────────────
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Photos',
              style: GoogleFonts.nunito(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                // "Add" tile
                GestureDetector(
                  onTap: _uploadingImage ? null : _showImageSourceSheet,
                  child: Container(
                    width: 100,
                    height: 100,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _uploadingImage
                            ? AppTheme.accent
                            : Theme.of(context).dividerColor,
                        width: _uploadingImage ? 1.5 : 1,
                      ),
                    ),
                    child: _uploadingImage
                        ? _uploadProgressWidget()
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppTheme.accent.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: AppTheme.accent,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Add photo',
                                style: GoogleFonts.nunito(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                  ),
                ),

                // Existing thumbnails
                ..._imageUrls.asMap().entries.map((e) {
                  final index = e.key;
                  final url = e.value;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Theme.of(context).colorScheme.surface,
                              child: Icon(Icons.broken_image_outlined,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)),
                            ),
                          ),
                        ),
                      ),
                      // Delete button
                      Positioned(
                        top: -6,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() => _imageUrls.removeAt(index)),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, color: Colors.white, size: 13),
                          ),
                        ),
                      ),
                      // First-image badge
                      if (index == 0)
                        Positioned(
                          bottom: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.accent.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Cover',
                              style: GoogleFonts.nunito(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'First photo will be used as cover. Tap × to remove.',
              style: GoogleFonts.nunito(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35),
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Fields ────────────────────────────────────
          _field('Brand', _brand),
          _field('Model', _model),
          _field('Year', _year, type: TextInputType.number),
          _field('Price (\$)', _price, type: TextInputType.number),
          _dropdownField('Fuel Type', _fuelValue, _fuelOptions,
              (v) => setState(() => _fuelValue = v)),
          _dropdownField('Transmission', _transmissionValue,
              _transmissionOptions, (v) => setState(() => _transmissionValue = v)),
          _field('Mileage (km)', _mileage, type: TextInputType.number),
          _field('Color', _color),
          _field('Engine (L)', _engine, type: TextInputType.number),
          _field('Horsepower', _hp, type: TextInputType.number),
          _field('Body Type', _body),
          _field('Rating', _rating, type: TextInputType.number),
          _field('Description', _desc),

          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: SwitchListTile(
              title: Text('New car',
                style: GoogleFonts.nunito(
                  color: Theme.of(context).colorScheme.onSurface, fontSize: 14)),
              value: _isNew,
              onChanged: (v) => setState(() => _isNew = v),
              activeThumbColor: AppTheme.accent,
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: (_loading || _uploadingImage) ? null : _save,
              child: _loading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(isEdit ? 'Save Changes' : 'Add Car'),
            ),
          ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  Widget _uploadProgressWidget() {
    final percent = (_uploadProgress * 100).toInt();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: _uploadProgress > 0 ? _uploadProgress : null,
                color: AppTheme.accent,
                strokeWidth: 3,
                backgroundColor: AppTheme.accent.withValues(alpha: 0.15),
              ),
              if (_uploadProgress > 0)
                Center(
                  child: Text(
                    '$percent%',
                    style: GoogleFonts.nunito(
                      color: AppTheme.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Uploading...',
          style: GoogleFonts.nunito(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}
