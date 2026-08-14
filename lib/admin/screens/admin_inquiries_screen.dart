import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/inquiry.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_theme.dart';
import '../utils/web_download.dart';

class AdminInquiriesScreen extends StatefulWidget {
  const AdminInquiriesScreen({super.key});

  @override
  State<AdminInquiriesScreen> createState() => _AdminInquiriesScreenState();
}

class _AdminInquiriesScreenState extends State<AdminInquiriesScreen> {
  final _fs = FirestoreService();
  String _filter = 'All';

  static const _filters = ['All', 'New', 'In Progress', 'Completed', 'Rejected'];
  static const _filterLabels = {
    'All': 'Все',
    'New': 'Новые',
    'In Progress': 'В работе',
    'Completed': 'Завершены',
    'Rejected': 'Отклонены',
  };

  static const _statusRu = {
    'New': 'Новая',
    'In Progress': 'В работе',
    'Completed': 'Завершена',
    'Rejected': 'Отклонена',
  };

  String _fmtDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  void _exportCsv(BuildContext context, List<Inquiry> items) {
    const headers = [
      'Дата',
      'Имя',
      'Телефон',
      'Автомобиль',
      'Цена',
      'Статус',
      'Сообщение',
    ];
    final rows = <String>[headers.map(csvEscape).join(',')];
    for (final i in items) {
      rows.add([
        _fmtDate(i.createdAt),
        i.name,
        i.phone,
        i.carName,
        i.carPrice,
        _statusRu[i.status] ?? i.status,
        i.message,
      ].map(csvEscape).join(','));
    }
    final stamp = DateTime.now();
    final filename =
        'inquiries_${stamp.year}-${stamp.month.toString().padLeft(2, '0')}-${stamp.day.toString().padLeft(2, '0')}.csv';
    downloadTextFile(rows.join('\r\n'), filename);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Экспортировано заявок: ${items.length}'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Inquiry>>(
      stream: _fs.allInquiriesStream(),
      builder: (context, snap) {
        final loading = snap.connectionState == ConnectionState.waiting;
        var list = snap.data ?? [];
        if (_filter != 'All') {
          list = list.where((i) => i.status == _filter).toList();
        }

        return Padding(
          padding: const EdgeInsets.all(24),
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
                        Text(
                          'Заявки',
                          style: GoogleFonts.nunito(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${snap.data?.length ?? 0} всего',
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
                  OutlinedButton.icon(
                    onPressed:
                        list.isEmpty ? null : () => _exportCsv(context, list),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('Экспорт CSV'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accent,
                      side: BorderSide(
                          color: AppTheme.accent.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _filters.map((f) {
                    final selected = _filter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _filter = f),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppTheme.accent
                                : Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected
                                  ? AppTheme.accent
                                  : Theme.of(context).dividerColor,
                            ),
                          ),
                          child: Text(
                            _filterLabels[f]!,
                            style: GoogleFonts.nunito(
                              color: selected
                                  ? Theme.of(context).scaffoldBackgroundColor
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.6),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppTheme.accent))
                    : list.isEmpty
                        ? Center(
                            child: Text(
                              'Заявок не найдено',
                              style: GoogleFonts.nunito(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: list.length,
                            separatorBuilder: (ctx, i) => const SizedBox(height: 10),
                            itemBuilder: (_, i) =>
                                _InquiryTile(inquiry: list[i], fs: _fs),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InquiryTile extends StatelessWidget {
  final Inquiry inquiry;
  final FirestoreService fs;
  const _InquiryTile({required this.inquiry, required this.fs});

  static const _statuses = ['New', 'In Progress', 'Completed', 'Rejected'];
  static const _statusLabels = {
    'New': 'Новая',
    'In Progress': 'В работе',
    'Completed': 'Завершена',
    'Rejected': 'Отклонена',
  };

  Color _statusColor(String s) {
    switch (s) {
      case 'In Progress':
        return Colors.orange;
      case 'Completed':
        return AppTheme.success;
      case 'Rejected':
        return AppTheme.error;
      default:
        return AppTheme.accent;
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(inquiry.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        inquiry.carName.isEmpty ? 'Общий запрос' : inquiry.carName,
                        style: GoogleFonts.nunito(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (inquiry.carPrice.isNotEmpty)
                      Text(
                        inquiry.carPrice,
                        style: GoogleFonts.nunito(
                          color: AppTheme.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    _infoChip(context, Icons.person_outline, inquiry.name),
                    _infoChip(context, Icons.phone_outlined, inquiry.phone,
                        color: AppTheme.accent),
                    _infoChip(
                        context, Icons.access_time, _formatDate(inquiry.createdAt)),
                  ],
                ),
                if (inquiry.message.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    inquiry.message,
                    style: GoogleFonts.nunito(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          PopupMenuButton<String>(
            initialValue: inquiry.status,
            onSelected: (v) => fs.updateInquiryStatus(inquiry.id, v),
            itemBuilder: (_) => _statuses
                .map((s) => PopupMenuItem(
                      value: s,
                      child: Row(children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: _statusColor(s), shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Text(_statusLabels[s]!),
                      ]),
                    ))
                .toList(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(
                  _statusLabels[inquiry.status] ?? inquiry.status,
                  style: GoogleFonts.nunito(
                      color: color, fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 4),
                Icon(Icons.expand_more, color: color, size: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(BuildContext context, IconData icon, String text,
      {Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon,
            size: 13,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.nunito(
            color: color ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
