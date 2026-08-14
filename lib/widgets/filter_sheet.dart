import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/app_state.dart';
import '../theme/locale_provider.dart';
import 'app_theme.dart';

/// Открывает нижнюю панель с расширенными фильтрами каталога.
Future<void> showFilterSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const FilterSheet(),
  );
}

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late double _priceMin;
  late double _priceMax;
  late double _yearMin;
  late double _yearMax;
  late RangeValues _price;
  late RangeValues _year;
  late String _fuel;
  late String _transmission;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();

    final pb = state.priceBounds;
    _priceMin = pb.$1;
    _priceMax = pb.$2;
    final ps = (state.minPrice ?? _priceMin).clamp(_priceMin, _priceMax);
    final pe = (state.maxPrice ?? _priceMax).clamp(_priceMin, _priceMax);
    _price = RangeValues(ps.toDouble(), pe.toDouble());

    final yb = state.yearBounds;
    _yearMin = yb.$1.toDouble();
    _yearMax = yb.$2.toDouble();
    final ys = (state.minYear ?? yb.$1).clamp(yb.$1, yb.$2);
    final ye = (state.maxYear ?? yb.$2).clamp(yb.$1, yb.$2);
    _year = RangeValues(ys.toDouble(), ye.toDouble());

    _fuel = state.fuelFilter;
    _transmission = state.transmissionFilter;
  }

  void _apply() {
    final state = context.read<AppState>();
    final priceAtBounds = _price.start <= _priceMin && _price.end >= _priceMax;
    final yearAtBounds = _year.start <= _yearMin && _year.end >= _yearMax;

    state.setAdvancedFilters(
      fuel: _fuel,
      transmission: _transmission,
      clearPrice: priceAtBounds,
      minPrice: priceAtBounds ? null : _price.start,
      maxPrice: priceAtBounds ? null : _price.end,
      clearYear: yearAtBounds,
      minYear: yearAtBounds ? null : _year.start.round(),
      maxYear: yearAtBounds ? null : _year.end.round(),
    );
    Navigator.pop(context);
  }

  void _resetLocal() {
    setState(() {
      _price = RangeValues(_priceMin, _priceMax);
      _year = RangeValues(_yearMin, _yearMax);
      _fuel = 'All';
      _transmission = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().s;
    final state = context.read<AppState>();
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.filters,
                    style: GoogleFonts.nunito(
                      color: onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  GestureDetector(
                    onTap: _resetLocal,
                    child: Text(
                      s.reset,
                      style: GoogleFonts.nunito(
                        color: AppTheme.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Цена ─────────────────────────────────────────
              if (_priceMax > _priceMin) ...[
                _sectionTitle(
                  context,
                  '${s.priceRange}: \$${_price.start.round()} – \$${_price.end.round()}',
                ),
                RangeSlider(
                  values: _price,
                  min: _priceMin,
                  max: _priceMax,
                  divisions: _divisions((_priceMax - _priceMin) / 1000),
                  activeColor: AppTheme.accent,
                  inactiveColor: Theme.of(context).dividerColor,
                  labels: RangeLabels(
                    '\$${_price.start.round()}',
                    '\$${_price.end.round()}',
                  ),
                  onChanged: (v) => setState(() => _price = v),
                ),
                const SizedBox(height: 12),
              ],

              // ── Год ──────────────────────────────────────────
              if (_yearMax > _yearMin) ...[
                _sectionTitle(
                  context,
                  '${s.yearRange}: ${_year.start.round()} – ${_year.end.round()}',
                ),
                RangeSlider(
                  values: _year,
                  min: _yearMin,
                  max: _yearMax,
                  divisions: _divisions(_yearMax - _yearMin),
                  activeColor: AppTheme.accent,
                  inactiveColor: Theme.of(context).dividerColor,
                  labels: RangeLabels(
                    '${_year.start.round()}',
                    '${_year.end.round()}',
                  ),
                  onChanged: (v) => setState(() => _year = v),
                ),
                const SizedBox(height: 18),
              ],

              // ── Топливо ──────────────────────────────────────
              _sectionTitle(context, s.fuel),
              const SizedBox(height: 10),
              _chipsRow(
                context,
                options: state.fuelOptions,
                selected: _fuel,
                anyLabel: s.anyValue,
                labelOf: s.fuelLabel,
                onSelect: (v) => setState(() => _fuel = v),
              ),
              const SizedBox(height: 18),

              // ── Коробка ──────────────────────────────────────
              _sectionTitle(context, s.transmission),
              const SizedBox(height: 10),
              _chipsRow(
                context,
                options: state.transmissionOptions,
                selected: _transmission,
                anyLabel: s.anyValue,
                labelOf: s.transmissionLabel,
                onSelect: (v) => setState(() => _transmission = v),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _apply,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    s.apply,
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _divisions(double raw) {
    final d = raw.round();
    return d.clamp(1, 200);
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Text(
      text,
      style: GoogleFonts.nunito(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _chipsRow(
    BuildContext context, {
    required List<String> options,
    required String selected,
    required String anyLabel,
    required String Function(String) labelOf,
    required ValueChanged<String> onSelect,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final isSelected = opt == selected;
        final label = opt == 'All' ? anyLabel : labelOf(opt);
        return GestureDetector(
          onTap: () => onSelect(opt),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.accent
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? AppTheme.accent
                    : Theme.of(context).dividerColor,
              ),
            ),
            child: Text(
              label,
              style: GoogleFonts.nunito(
                color: isSelected
                    ? Theme.of(context).scaffoldBackgroundColor
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
