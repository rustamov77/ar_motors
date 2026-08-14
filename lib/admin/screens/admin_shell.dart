import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/theme_provider.dart';
import '../../widgets/app_theme.dart';
import 'admin_cars_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_inquiries_screen.dart';

const _navItems = [
  (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Обзор'),
  (Icons.directions_car_outlined, Icons.directions_car_rounded, 'Автомобили'),
  (Icons.inbox_outlined, Icons.inbox_rounded, 'Заявки'),
];

const _screens = [
  AdminDashboardScreen(),
  AdminCarsScreen(),
  AdminInquiriesScreen(),
];

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;

    if (wide) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Row(
          children: [
            _Sidebar(
              index: _index,
              onSelect: (i) => setState(() => _index = i),
            ),
            Expanded(child: _screens[_index]),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(_navItems[_index].$3)),
      drawer: Drawer(
        child: _Sidebar(
          index: _index,
          onSelect: (i) {
            setState(() => _index = i);
            Navigator.pop(context);
          },
        ),
      ),
      body: _screens[_index],
    );
  }
}

class _Sidebar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  const _Sidebar({required this.index, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final themeProvider = context.watch<ThemeProvider>();

    return Container(
      width: 260,
      color: Theme.of(context).cardTheme.color,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.accent, AppTheme.accentDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.directions_car_filled_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AR MOTORS',
                          style: GoogleFonts.nunito(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Admin Panel',
                          style: GoogleFonts.nunito(
                            color: AppTheme.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            const SizedBox(height: 12),
            ...List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final selected = i == index;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                child: Material(
                  color: selected
                      ? AppTheme.accent.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelect(i),
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Icon(
                            selected ? item.$2 : item.$1,
                            color: selected
                                ? AppTheme.accent
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.5),
                            size: 22,
                          ),
                          const SizedBox(width: 14),
                          Text(
                            item.$3,
                            style: GoogleFonts.nunito(
                              color: selected
                                  ? AppTheme.accent
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.7),
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const Spacer(),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            ListTile(
              leading: Icon(
                themeProvider.isDark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                color:
                    Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              title: Text(
                'Тема',
                style: GoogleFonts.nunito(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Switch(
                value: themeProvider.isDark,
                activeTrackColor: AppTheme.accent.withValues(alpha: 0.5),
                activeThumbColor: AppTheme.accent,
                onChanged: (_) => themeProvider.toggle(),
              ),
              onTap: themeProvider.toggle,
            ),
            ListTile(
              leading: Icon(Icons.account_circle_outlined,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6)),
              title: Text(
                auth.currentUser?.email ?? '',
                style: GoogleFonts.nunito(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => auth.signOut(),
                  icon: const Icon(Icons.logout, size: 18, color: AppTheme.error),
                  label: Text('Выйти',
                      style: GoogleFonts.nunito(
                          color: AppTheme.error, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppTheme.error.withValues(alpha: 0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
