import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/car.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_theme.dart';
import '../widgets/admin_car_form_dialog.dart';

class AdminCarsScreen extends StatefulWidget {
  const AdminCarsScreen({super.key});

  @override
  State<AdminCarsScreen> createState() => _AdminCarsScreenState();
}

class _AdminCarsScreenState extends State<AdminCarsScreen> {
  final _fs = FirestoreService();
  String _search = '';

  void _openForm({Car? car}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AdminCarFormDialog(car: car),
    );
  }

  void _confirmDelete(Car car) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).cardTheme.color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Удалить автомобиль?',
          style: GoogleFonts.nunito(
            color: Theme.of(ctx).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          '${car.brand} ${car.model} будет удалён без возможности восстановления.',
          style: GoogleFonts.nunito(
            color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Отмена',
              style: GoogleFonts.nunito(
                color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _fs.deleteCar(car.id);
            },
            child: Text('Удалить',
                style: GoogleFonts.nunito(
                    color: AppTheme.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Car>>(
      stream: _fs.carsStream(),
      builder: (context, snap) {
        final loading = snap.connectionState == ConnectionState.waiting;
        var cars = snap.data ?? [];
        if (_search.trim().isNotEmpty) {
          final q = _search.toLowerCase();
          cars = cars
              .where((c) => '${c.brand} ${c.model}'.toLowerCase().contains(q))
              .toList();
        }

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Автомобили',
                          style: GoogleFonts.nunito(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${snap.data?.length ?? 0} в каталоге',
                          style: GoogleFonts.nunito(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openForm(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Добавить'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 320,
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  decoration: const InputDecoration(
                    hintText: 'Поиск по марке или модели',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppTheme.accent))
                    : cars.isEmpty
                        ? Center(
                            child: Text(
                              'Автомобили не найдены',
                              style: GoogleFonts.nunito(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                          )
                        : LayoutBuilder(builder: (context, constraints) {
                            final cols =
                                (constraints.maxWidth / 320).floor().clamp(1, 5);
                            return GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.95,
                              ),
                              itemCount: cars.length,
                              itemBuilder: (context, i) => _CarCard(
                                car: cars[i],
                                onEdit: () => _openForm(car: cars[i]),
                                onDelete: () => _confirmDelete(cars[i]),
                              ),
                            );
                          }),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CarCard extends StatelessWidget {
  final Car car;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _CarCard(
      {required this.car, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                car.imageUrl.isEmpty
                    ? Container(
                        color: Theme.of(context).colorScheme.surface,
                        child: Icon(Icons.directions_car_rounded,
                            size: 48,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.2)),
                      )
                    : Image.network(
                        car.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, e, st) => Container(
                          color: Theme.of(context).colorScheme.surface,
                          child: Icon(Icons.directions_car_rounded,
                              size: 48,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.2)),
                        ),
                      ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: car.isNew ? AppTheme.accent : Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      car.isNew ? 'NEW' : 'B/U',
                      style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        car.brand.toUpperCase(),
                        style: GoogleFonts.nunito(
                          color: AppTheme.accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        car.model,
                        style: GoogleFonts.nunito(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${car.year} • ${car.priceFormatted}',
                        style: GoogleFonts.nunito(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined,
                            color: AppTheme.accent, size: 19),
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        padding: EdgeInsets.zero,
                      ),
                      IconButton(
                        onPressed: onDelete,
                        icon: Icon(Icons.delete_outline,
                            color: AppTheme.error.withValues(alpha: 0.85), size: 19),
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
