import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/car.dart';
import '../data/app_state.dart';
import '../theme/locale_provider.dart';
import '../widgets/app_theme.dart';
import 'inquiry_screen.dart';

class CarDetailScreen extends StatelessWidget {
  final Car car;

  const CarDetailScreen({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isFav = state.isFavorite(car.id);
    final s = context.watch<LocaleProvider>().s;
    final cardColor = Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () => state.toggleFavorite(car),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFav ? Colors.redAccent : Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carousel — на всю ширину, высота с учётом статус-бара + appbar
            SizedBox(
              height: top + kToolbarHeight + 200,
              child: _ImageCarousel(imageUrls: car.imageUrls),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.accent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppTheme.accent.withValues(alpha: 0.4)),
                              ),
                              child: Text(
                                car.brand.toUpperCase(),
                                style: GoogleFonts.nunito(
                                  color: AppTheme.accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              car.model,
                              style: GoogleFonts.nunito(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${car.year} ${s.yearLabel}',
                              style: GoogleFonts.nunito(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            car.priceFormatted,
                            style: GoogleFonts.nunito(
                              color: AppTheme.accent,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star, color: AppTheme.accent, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '${car.rating} / 5.0',
                                style: GoogleFonts.nunito(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    s.characteristics,
                    style: GoogleFonts.nunito(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _specGrid(context, s),

                  const SizedBox(height: 24),

                  Text(
                    s.description,
                    style: GoogleFonts.nunito(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Text(
                      car.description,
                      style: GoogleFonts.nunito(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ),

                  ..._buildSimilarSection(context, state, s),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _makeCall(context),
                icon: const Icon(Icons.phone, size: 18),
                label: Text(s.call),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.accent,
                  side: const BorderSide(color: AppTheme.accent),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => InquiryScreen(car: car)),
                ),
                icon: const Icon(Icons.send, size: 18),
                label: Text(s.leaveRequest),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specGrid(BuildContext context, AppStrings s) {
    final tiles = <Widget>[
      _specTile(context, Icons.local_gas_station_outlined, s.fuel,
          s.fuelLabel(car.fuelType)),
      _specTile(context, Icons.settings, s.transmission,
          s.transmissionLabel(car.transmission)),
      _specTile(context, Icons.speed, s.mileage,
          car.mileage == 0 ? s.newCar : '${car.mileage} ${s.unitKm}'),
      _specTile(context, Icons.palette_outlined, s.color,
          s.colorLabel(car.color)),
      if (car.engineVolume > 0)
        _specTile(context, Icons.engineering, s.capacity,
            '${car.engineVolume} ${s.unitL}'),
      _specTile(context, Icons.bolt, s.power, '${car.horsepower} ${s.unitHp}'),
      _specTile(context, Icons.directions_car_outlined, s.body,
          s.bodyTypeLabel(car.bodyType)),
      _specTile(
        context,
        car.isNew ? Icons.new_releases_outlined : Icons.history,
        s.condition,
        car.isNew ? s.newCar : s.used,
      ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 10));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }

  Widget _specTile(BuildContext context, IconData icon, String label, String value) {
    final cardColor = Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.accent, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSimilarSection(
      BuildContext context, AppState state, AppStrings s) {
    final all = state.allCars;
    final similar = all
        .where((c) =>
            c.id != car.id &&
            (c.brand == car.brand || c.bodyType == car.bodyType))
        .toList();
    // Если похожих мало — дополняем остальными авто из каталога.
    if (similar.length < 4) {
      for (final c in all) {
        if (c.id != car.id && !similar.any((e) => e.id == c.id)) {
          similar.add(c);
        }
      }
    }
    final display = similar.take(8).toList();
    if (display.isEmpty) return const [];

    return [
      const SizedBox(height: 28),
      Text(
        s.similarCars,
        style: GoogleFonts.nunito(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 200,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: display.length,
          separatorBuilder: (ctx, i) => const SizedBox(width: 12),
          itemBuilder: (ctx, i) => _SimilarCarCard(car: display[i]),
        ),
      ),
    ];
  }

  static const _phoneNumber = '+998771777712';
  static const _phoneDisplay = '+998 77 177 77 12';

  void _makeCall(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _CallSheet(
        phoneNumber: _phoneNumber,
        phoneDisplay: _phoneDisplay,
      ),
    );
  }
}

// ── Image carousel ────────────────────────────────────────────────────────────

class _ImageCarousel extends StatefulWidget {
  final List<String> imageUrls;
  const _ImageCarousel({required this.imageUrls});

  @override
  State<_ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<_ImageCarousel> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openFullScreen(BuildContext context, List<String> urls, int index) {
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, _, _) => _FullScreenGallery(
          imageUrls: urls,
          initialIndex: index,
        ),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.imageUrls;
    final hasMultiple = urls.length > 1;

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: urls.isEmpty ? 1 : urls.length,
          onPageChanged: (i) => setState(() => _currentPage = i),
          itemBuilder: (_, i) {
            if (urls.isEmpty) {
              return Container(
                color: Theme.of(context).colorScheme.surface,
                child: Icon(
                  Icons.directions_car,
                  size: 80,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              );
            }
            return GestureDetector(
              onTap: () => _openFullScreen(context, urls, i),
              child: Image.network(
                urls[i],
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, _, _) => Container(
                  color: Theme.of(context).colorScheme.surface,
                  child: Icon(
                    Icons.directions_car,
                    size: 80,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                ),
              ),
            );
          },
        ),

        // Gradient overlay (не блокирует жесты)
        IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.7),
                ],
              ),
            ),
          ),
        ),

        // Счётчик фото
        if (urls.isNotEmpty)
          Positioned(
            bottom: hasMultiple ? 44 : 16,
            right: 12,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentPage + 1} / ${urls.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),

        // Dots
        if (hasMultiple)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: SmoothPageIndicator(
                  controller: _pageController,
                  count: urls.length,
                  effect: WormEffect(
                    dotWidth: 7,
                    dotHeight: 7,
                    spacing: 6,
                    activeDotColor: AppTheme.accent,
                    dotColor: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Full-screen gallery ───────────────────────────────────────────────────────

class _FullScreenGallery extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const _FullScreenGallery({
    required this.imageUrls,
    required this.initialIndex,
  });

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery>
    with SingleTickerProviderStateMixin {
  late final PageController _ctrl;
  late final TransformationController _transformCtrl;
  late final AnimationController _animCtrl;
  Animation<Matrix4>? _zoomAnim;
  late int _current;
  TapDownDetails? _doubleTapDetails;

  bool _isZoomed = false;
  double _lastTx = 0;
  double _overscrollX = 0;
  static const double _threshold = 120.0; // нужно тянуть дальше перед переходом

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _ctrl = PageController(initialPage: widget.initialIndex);
    _transformCtrl = TransformationController();
    _transformCtrl.addListener(() {
      final zoomed = _transformCtrl.value.getMaxScaleOnAxis() > 1.01;
      if (zoomed != _isZoomed) setState(() => _isZoomed = zoomed);
    });
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..addListener(() {
        if (_zoomAnim != null) _transformCtrl.value = _zoomAnim!.value;
      });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _transformCtrl.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _animateTo(Matrix4 target) {
    _zoomAnim = Matrix4Tween(
      begin: _transformCtrl.value,
      end: target,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward(from: 0);
  }

  void _onDoubleTap() {
    final scale = _transformCtrl.value.getMaxScaleOnAxis();
    if (scale > 1.5) {
      _animateTo(Matrix4.identity());
    } else {
      final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
      _animateTo(Matrix4.identity()
        ..translateByDouble(-pos.dx * 1.5, -pos.dy * 1.5, 0, 1)
        ..scaleByDouble(2.5, 2.5, 2.5, 1));
    }
  }

  void _onInteractionStart(ScaleStartDetails _) {
    _lastTx = _transformCtrl.value.storage[12];
    _overscrollX = 0;
  }

  void _onInteractionUpdate(ScaleUpdateDetails details) {
    if (!_isZoomed || details.pointerCount != 1) {
      _overscrollX = 0;
      return;
    }

    final currentTx = _transformCtrl.value.storage[12];
    final attemptedDx = details.focalPointDelta.dx;
    final actualDx = currentTx - _lastTx;
    _lastTx = currentTx;

    final atBoundary = attemptedDx.abs() > 2.0 && actualDx.abs() < 1.0;
    final movedFreely = actualDx.abs() > 2.0;

    if (atBoundary) {
      // Упёрся в край — копим оверскролл
      _overscrollX += attemptedDx;
    } else if (movedFreely) {
      // Свободно двигается — сбрасываем накопление
      _overscrollX = 0;
    }
    // Маленькие значения (шум) — не трогаем накопление

    if (_overscrollX.abs() >= _threshold) {
      final goNext = _overscrollX < 0;
      _overscrollX = 0;
      _animateTo(Matrix4.identity());
      final target = goNext ? _current + 1 : _current - 1;
      if (target >= 0 && target < widget.imageUrls.length) {
        _ctrl.animateToPage(target,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut);
      }
    }
  }

  void _onInteractionEnd(ScaleEndDetails _) {
    _overscrollX = 0;
    if (_transformCtrl.value.getMaxScaleOnAxis() < 1.05) {
      _animateTo(Matrix4.identity());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Фото с зумом
          PageView.builder(
            controller: _ctrl,
            // Когда зумим — PageView выключен, сами обрабатываем переход
            physics: _isZoomed
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            itemCount: widget.imageUrls.length,
            onPageChanged: (i) {
              setState(() => _current = i);
              _animateTo(Matrix4.identity());
            },
            itemBuilder: (_, i) {
              return GestureDetector(
                onDoubleTapDown: (d) => _doubleTapDetails = d,
                onDoubleTap: _onDoubleTap,
                child: InteractiveViewer(
                  transformationController: i == _current ? _transformCtrl : null,
                  minScale: 1.0,
                  maxScale: 4.0,
                  panEnabled: true,
                  onInteractionStart: i == _current ? _onInteractionStart : null,
                  onInteractionUpdate: i == _current ? _onInteractionUpdate : null,
                  onInteractionEnd: i == _current ? _onInteractionEnd : null,
                  child: Center(
                    child: Image.network(
                      widget.imageUrls[i],
                      fit: BoxFit.contain,
                      width: double.infinity,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white38,
                        size: 64,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Кнопка закрытия
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 12,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
            ),
          ),

          // Счётчик
          if (widget.imageUrls.length > 1)
            Positioned(
              top: MediaQuery.of(context).padding.top + 14,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_current + 1} / ${widget.imageUrls.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

          // Подсказка: свайп чтобы листать
          if (widget.imageUrls.length > 1)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 24,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: SmoothPageIndicator(
                    controller: _ctrl,
                    count: widget.imageUrls.length,
                    effect: WormEffect(
                      dotWidth: 7,
                      dotHeight: 7,
                      spacing: 6,
                      activeDotColor: AppTheme.accent,
                      dotColor: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Similar car card ──────────────────────────────────────────────────────────

class _SimilarCarCard extends StatelessWidget {
  final Car car;
  const _SimilarCarCard({required this.car});

  @override
  Widget build(BuildContext context) {
    final cardColor =
        Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    Widget placeholder() => Container(
          color: Theme.of(context).colorScheme.surface,
          child: Icon(
            Icons.directions_car_rounded,
            size: 40,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
          ),
        );

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CarDetailScreen(car: car)),
      ),
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 105,
              width: double.infinity,
              child: car.imageUrl.isEmpty
                  ? placeholder()
                  : Image.network(
                      car.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, e, st) => placeholder(),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car.brand.toUpperCase(),
                    style: GoogleFonts.nunito(
                      color: AppTheme.accent,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    car.model,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    car.priceFormatted,
                    style: GoogleFonts.nunito(
                      color: AppTheme.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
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

// ── Messenger button (WhatsApp / Telegram) ────────────────────────────────────

class _MessengerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MessengerButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20, color: color),
      label: Text(
        label,
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

// ── Call bottom sheet ─────────────────────────────────────────────────────────

class _CallSheet extends StatelessWidget {
  final String phoneNumber;
  final String phoneDisplay;

  const _CallSheet({
    required this.phoneNumber,
    required this.phoneDisplay,
  });

  static const _telegramUsername = 'russtaamov7';

  Future<void> _launch(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    Navigator.pop(context);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchTelegram(BuildContext context) async {
    Navigator.pop(context);
    final tgApp = Uri.parse('tg://resolve?domain=$_telegramUsername');
    if (await canLaunchUrl(tgApp)) {
      await launchUrl(tgApp);
      return;
    }
    final tgWeb = Uri.parse('https://t.me/$_telegramUsername');
    await launchUrl(tgWeb, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 28),

          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.accent, AppTheme.accentDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accent.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.phone_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 20),

          Text(
            'AR MOTORS',
            style: GoogleFonts.nunito(
              color: AppTheme.accent,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.read<LocaleProvider>().s.salesDepartment,
            style: GoogleFonts.nunito(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.accent.withValues(alpha: 0.08)
                  : AppTheme.accent.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.phone_outlined, color: AppTheme.accent, size: 18),
                const SizedBox(width: 10),
                Text(
                  phoneDisplay,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _launch(context),
              icon: const Icon(Icons.phone_rounded, size: 20),
              label: Text(context.read<LocaleProvider>().s.callNow,
                  style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: _MessengerButton(
              icon: Icons.telegram,
              label: 'Telegram',
              color: const Color(0xFF229ED9),
              onTap: () => _launchTelegram(context),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                context.read<LocaleProvider>().s.cancel,
                style: GoogleFonts.nunito(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
