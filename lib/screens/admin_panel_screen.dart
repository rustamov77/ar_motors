import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/cars_data.dart';
import '../models/car.dart';
import '../models/inquiry.dart';
import '../services/firestore_service.dart';
import '../widgets/app_theme.dart';
import 'car_form_screen.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Admin Panel'),
          bottom: TabBar(
            indicatorColor: AppTheme.accent,
            labelColor: AppTheme.accent,
            unselectedLabelColor:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
            labelStyle: GoogleFonts.nunito(fontWeight: FontWeight.w700),
            tabs: const [
              Tab(text: 'Cars'),
              Tab(text: 'Applications'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CarsTab(),
            _InquiriesTab(),
          ],
        ),
        floatingActionButton: _AddCarFab(),
        persistentFooterButtons: [
          _ReseedButton(),
        ],
      ),
    );
  }
}

// ── Reseed button ─────────────────────────────────────────────────────────────

class _ReseedButton extends StatefulWidget {
  @override
  State<_ReseedButton> createState() => _ReseedButtonState();
}

class _ReseedButtonState extends State<_ReseedButton> {
  bool _loading = false;

  Future<void> _reseed() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).cardTheme.color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Update car data?',
          style: GoogleFonts.nunito(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'All current cars in Firestore will be deleted and replaced with updated data (including multiple photos).',
          style: GoogleFonts.nunito(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel',
                style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Update', style: GoogleFonts.nunito(color: AppTheme.accent)),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    setState(() => _loading = true);
    try {
      await FirestoreService().reseedCars(sampleCars);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cars updated successfully',
                style: GoogleFonts.nunito(color: Colors.white)),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: _loading ? null : _reseed,
      icon: _loading
          ? const SizedBox(
              width: 16, height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accent),
            )
          : const Icon(Icons.cloud_sync_outlined, color: AppTheme.accent, size: 18),
      label: Text(
        _loading ? 'Updating...' : 'Update Firestore data',
        style: GoogleFonts.nunito(color: AppTheme.accent, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── FAB visible only on Cars tab ─────────────────────────────────────────────

class _AddCarFab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tab = DefaultTabController.of(context);
    return AnimatedBuilder(
      animation: tab,
      builder: (_, __) => tab.index == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CarFormScreen()),
              ),
              backgroundColor: AppTheme.accent,
              foregroundColor: Theme.of(context).scaffoldBackgroundColor,
              icon: const Icon(Icons.add),
              label: Text(
                'Add Car',
                style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

// ── Cars tab ─────────────────────────────────────────────────────────────────

class _CarsTab extends StatelessWidget {
  const _CarsTab();

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    return StreamBuilder<List<Car>>(
      stream: fs.carsStream(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppTheme.accent));
        }
        if (!snap.hasData || snap.data!.isEmpty) {
          return Center(
            child: Text(
              'No cars yet',
              style: GoogleFonts.nunito(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.4),
              ),
            ),
          );
        }

        final cars = snap.data!;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: cars.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final car = cars[i];
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    car.imageUrl,
                    width: 60,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 60,
                      height: 50,
                      color: Theme.of(context).colorScheme.surface,
                      child: const Icon(Icons.directions_car,
                          color: AppTheme.accent, size: 24),
                    ),
                  ),
                ),
                title: Text(
                  '${car.brand} ${car.model}',
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '\$${car.price.toStringAsFixed(0)}  •  ${car.year}  •  ${car.isNew ? "New" : "B/U"}',
                  style: GoogleFonts.nunito(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: AppTheme.accent, size: 20),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CarFormScreen(car: car)),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline,
                          color: AppTheme.error.withValues(alpha: 0.8),
                          size: 20),
                      onPressed: () => _confirmDelete(context, fs, car),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, FirestoreService fs, Car car) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).cardTheme.color,
        title: Text('Delete car?',
            style: GoogleFonts.nunito(
                color: Theme.of(context).colorScheme.onSurface)),
        content: Text(
          '${car.brand} ${car.model} will be permanently removed.',
          style: GoogleFonts.nunito(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.accent)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              fs.deleteCar(car.id);
            },
            child: Text('Delete', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }
}

// ── Inquiries tab ─────────────────────────────────────────────────────────────

class _InquiriesTab extends StatelessWidget {
  const _InquiriesTab();

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    return StreamBuilder<List<Inquiry>>(
      stream: fs.allInquiriesStream(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppTheme.accent));
        }
        if (!snap.hasData || snap.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 56,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'No applications yet',
                  style: GoogleFonts.nunito(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        final list = snap.data!;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) =>
              _AdminInquiryCard(inquiry: list[i], fs: fs),
        );
      },
    );
  }
}

class _AdminInquiryCard extends StatelessWidget {
  final Inquiry inquiry;
  final FirestoreService fs;

  const _AdminInquiryCard({required this.inquiry, required this.fs});

  static const _statuses = ['New', 'In Progress', 'Completed', 'Rejected'];

  Color _statusColor(String s) {
    switch (s) {
      case 'In Progress': return Colors.orange;
      case 'Completed':   return AppTheme.success;
      case 'Rejected':    return AppTheme.error;
      default:            return AppTheme.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(inquiry.status);
    final cardColor =
        Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  inquiry.carName.isEmpty ? 'General Request' : inquiry.carName,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Status dropdown
              GestureDetector(
                onTap: () => _showStatusPicker(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        inquiry.status,
                        style: GoogleFonts.nunito(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.expand_more, color: color, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),

          if (inquiry.carPrice.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              inquiry.carPrice,
              style: GoogleFonts.nunito(
                color: AppTheme.accent,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],

          const SizedBox(height: 10),
          Divider(color: Theme.of(context).dividerColor, height: 1),
          const SizedBox(height: 10),

          // Contact info
          Row(
            children: [
              Icon(
                Icons.person_outline,
                size: 14,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.4),
              ),
              const SizedBox(width: 6),
              Text(
                inquiry.name,
                style: GoogleFonts.nunito(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.phone_outlined,
                size: 14,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.4),
              ),
              const SizedBox(width: 6),
              Text(
                inquiry.phone,
                style: GoogleFonts.nunito(
                  color: AppTheme.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          if (inquiry.message.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 14,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.3),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    inquiry.message,
                    style: GoogleFonts.nunito(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 12,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.3),
              ),
              const SizedBox(width: 4),
              Text(
                _formatDate(inquiry.createdAt),
                style: GoogleFonts.nunito(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.3),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showStatusPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Change Status',
              style: GoogleFonts.nunito(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            ..._statuses.map((s) {
              final color = _statusColor(s);
              final isSelected = inquiry.status == s;
              return ListTile(
                onTap: () {
                  Navigator.pop(context);
                  if (!isSelected) fs.updateInquiryStatus(inquiry.id, s);
                },
                leading: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(
                  s,
                  style: GoogleFonts.nunito(
                    color: isSelected
                        ? color
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check, color: color, size: 18)
                    : null,
                contentPadding: EdgeInsets.zero,
                dense: true,
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
