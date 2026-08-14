import 'package:car_sales_project/theme/locale_provider.dart';
import 'package:car_sales_project/theme/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/app_theme.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';
import 'admin_panel_screen.dart';
import 'info_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isAdmin = AuthService().loadAdminStatus();
    final s = context.watch<LocaleProvider>().s;
    final lp = context.watch<LocaleProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(s.profile, style: GoogleFonts.nunito())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Карточка пользователя ──────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.accent.withValues(alpha: 0.12),
                    AppTheme.accentDark.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppTheme.accent.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  // Аватар
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Свечение
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.accent.withValues(alpha: 0.25),
                              AppTheme.accent.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                      // Кольцо
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppTheme.accent, AppTheme.accentDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accent.withValues(alpha: 0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: user != null && user.email != null
                            ? Center(
                                child: Text(
                                  user.email![0].toUpperCase(),
                                  style: GoogleFonts.nunito(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              )
                            : const Icon(Icons.person_rounded,
                                color: Colors.white, size: 40),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.email ?? 'Guest',
                    style: GoogleFonts.nunito(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: user == null
                          ? Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.08)
                          : AppTheme.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: user == null
                            ? Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.1)
                            : AppTheme.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: user == null
                                ? Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.3)
                                : AppTheme.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          user == null ? s.loginForAccess : s.welcomeBack,
                          style: GoogleFonts.nunito(
                            color: user == null
                                ? Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.5)
                                : AppTheme.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Login / Logout
            SizedBox(
              width: double.infinity,
              child: user == null
                  ? ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AuthScreen()),
                      ),
                      child: Text(s.loginRegister),
                    )
                  : OutlinedButton(
                      onPressed: () => AuthService().signOut(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.error,
                        side: BorderSide(
                            color: AppTheme.error.withValues(alpha: 0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(s.signOut),
                    ),
            ),

            // Admin Panel — shown only to users with an `admins/{uid}` doc.
            FutureBuilder<bool>(
              future: isAdmin,
              builder: (context, snapshot) {
                if (snapshot.data != true) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AdminPanelScreen()),
                      ),
                      icon: const Icon(Icons.admin_panel_settings_outlined,
                          color: AppTheme.accent),
                      label: Text(
                        s.adminPanel,
                        style: GoogleFonts.nunito(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: AppTheme.accent.withValues(alpha: 0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 28),

            // ── Application section ────────────────────────────────────────
            _section(context, s.applicationSection, [
              const _NotificationsTile(),
              // ── Language tile ──────────────────────────────────────────
              ListTile(
                onTap: () => _showLanguageSheet(context, lp),
                contentPadding: const EdgeInsets.only(left: 16),
                leading: Icon(
                  Icons.language,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  size: 20,
                ),
                title: Text(
                  s.language,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 14,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppTheme.accent.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        lp.isRu ? 'RU' : 'EN',
                        style: GoogleFonts.nunito(
                          color: AppTheme.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.3),
                      size: 18,
                    ),
                  ],
                ),
                dense: true,
              ),
              // ── Dark mode ──────────────────────────────────────────────
              ListTile(
                contentPadding: const EdgeInsets.only(left: 16),
                leading: Icon(
                  context.watch<ThemeProvider>().isDark
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  size: 20,
                ),
                title: Text(
                  s.darkMode,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 14,
                  ),
                ),
                trailing: Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: context.watch<ThemeProvider>().isDark,
                    onChanged: (_) =>
                        context.read<ThemeProvider>().toggle(),
                    activeThumbColor: AppTheme.accent,
                  ),
                ),
                dense: true,
              ),
            ]),

            const SizedBox(height: 16),
            _section(context, s.support, [
              _tile(Icons.help_outline, s.references, context,
                  onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => FaqScreen(isRu: lp.isRu)),
                      )),
              _tile(Icons.phone_outlined, s.contactUs, context,
                  onTap: () => _showContactSheet(context, s)),
              _tile(Icons.policy_outlined, s.privacyPolicy, context,
                  onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                PrivacyPolicyScreen(isRu: lp.isRu)),
                      )),
            ]),
            const SizedBox(height: 16),
            _section(context, s.aboutApp, [
              _infoTile(context, s.version, '1.0.0'),
              _infoTile(context, s.developer, 'rustaamov'),
            ]),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _section(
      BuildContext context, String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            title,
            style: GoogleFonts.nunito(
              color: AppTheme.accent,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color ??
                Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(children: tiles),
        ),
      ],
    );
  }

  Widget _tile(
    IconData icon,
    String label,
    BuildContext context, {
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: Theme.of(context)
            .colorScheme
            .onSurface
            .withValues(alpha: 0.6),
        size: 20,
      ),
      title: Text(
        label,
        style: GoogleFonts.nunito(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 14,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: Theme.of(context)
            .colorScheme
            .onSurface
            .withValues(alpha: 0.3),
        size: 18,
      ),
      dense: true,
      contentPadding: const EdgeInsets.only(left: 16),
    );
  }

  Widget _infoTile(BuildContext context, String label, String value) {
    return ListTile(
      leading: Icon(
        Icons.info_outline,
        color: Theme.of(context)
            .colorScheme
            .onSurface
            .withValues(alpha: 0.6),
        size: 20,
      ),
      title: Text(
        label,
        style: GoogleFonts.nunito(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 14,
        ),
      ),
      trailing: Text(
        value,
        style: GoogleFonts.nunito(
          color: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: 0.6),
          fontSize: 13,
        ),
      ),
      dense: true,
    );
  }

  void _showContactSheet(BuildContext context, AppStrings s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ContactSheet(s: s),
    );
  }

  void _showLanguageSheet(BuildContext context, LocaleProvider lp) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Дескриптор
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Language / Язык',
                style: GoogleFonts.nunito(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              // English
              _langTile(
                context: context,
                flag: '🇺🇸',
                title: 'English',
                subtitle: 'English',
                isSelected: !lp.isRu,
                onTap: () {
                  lp.setLocale(const Locale('en'));
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 10),
              // Русский
              _langTile(
                context: context,
                flag: '🇷🇺',
                title: 'Русский',
                subtitle: 'Russian',
                isSelected: lp.isRu,
                onTap: () {
                  lp.setLocale(const Locale('ru'));
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _langTile({
    required BuildContext context,
    required String flag,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accent.withValues(alpha: 0.1)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppTheme.accent.withValues(alpha: 0.6)
                : Theme.of(context).dividerColor,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.nunito(
                      color: isSelected
                          ? AppTheme.accent
                          : Theme.of(context).colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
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
            ),
            if (isSelected)
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check,
                    color: Colors.white, size: 14),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Notifications toggle tile ─────────────────────────────────────────────────

class _NotificationsTile extends StatefulWidget {
  const _NotificationsTile();

  @override
  State<_NotificationsTile> createState() => _NotificationsTileState();
}

class _NotificationsTileState extends State<_NotificationsTile> {
  static const _prefKey = 'notifications_enabled';
  bool _enabled = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _enabled = prefs.getBool(_prefKey) ?? true);
  }

  Future<void> _toggle(bool value) async {
    setState(() => _enabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, value);
    if (!mounted) return;
    final s = context.read<LocaleProvider>().s;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value ? s.notificationsEnabled : s.notificationsDisabled,
          style: GoogleFonts.nunito(
              color: Theme.of(context).colorScheme.onSurface),
        ),
        backgroundColor: Theme.of(context).cardTheme.color ??
            Theme.of(context).colorScheme.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().s;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16),
      leading: Icon(
        Icons.notifications_outlined,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        size: 20,
      ),
      title: Text(
        s.notifications,
        style: GoogleFonts.nunito(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 14,
        ),
      ),
      trailing: Transform.scale(
        scale: 0.8,
        child: Switch(
          value: _enabled,
          onChanged: _toggle,
          activeThumbColor: AppTheme.accent,
        ),
      ),
      dense: true,
    );
  }
}

// ── Contact bottom sheet ──────────────────────────────────────────────────────

class _ContactSheet extends StatelessWidget {
  final AppStrings s;

  static const _phoneNumber = '+998771777712';
  static const _phoneDisplay = '+998 77 177 77 12';
  static const _telegramUsername = 'russtaamov7';

  const _ContactSheet({required this.s});

  Future<void> _callPhone(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: _phoneNumber);
    Navigator.pop(context);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openTelegram(BuildContext context) async {
    Navigator.pop(context);

    // Сначала пробуем открыть напрямую в приложении Telegram (tg://)
    final tgApp = Uri.parse('tg://resolve?domain=$_telegramUsername');
    if (await canLaunchUrl(tgApp)) {
      await launchUrl(tgApp);
      return;
    }

    // Если Telegram не установлен — открываем в браузере (t.me)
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
          // Дескриптор
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 28),

          // Иконка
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
            child: const Icon(Icons.headset_mic_rounded, color: Colors.white, size: 32),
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
            s.contactUs,
            style: GoogleFonts.nunito(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),

          // ── Телефон ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.accent.withValues(alpha: 0.08)
                  : AppTheme.accent.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.phone_outlined, color: AppTheme.accent, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _phoneDisplay,
                    style: GoogleFonts.nunito(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── Кнопка позвонить ───────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _callPhone(context),
              icon: const Icon(Icons.phone_rounded, size: 20),
              label: Text(
                s.callNow,
                style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),

          // ── Разделитель "или" ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Divider(
                    color: Theme.of(context).dividerColor,
                    thickness: 1,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    s.orDivider,
                    style: GoogleFonts.nunito(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.35),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(
                    color: Theme.of(context).dividerColor,
                    thickness: 1,
                  ),
                ),
              ],
            ),
          ),

          // ── Telegram ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF2AABEE).withValues(alpha: 0.08)
                  : const Color(0xFF2AABEE).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF2AABEE).withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2AABEE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.telegram, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '@$_telegramUsername',
                    style: GoogleFonts.nunito(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── Кнопка Telegram ────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openTelegram(context),
              icon: const Icon(Icons.telegram, size: 20),
              label: Text(
                s.writeOnTelegram,
                style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2AABEE),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Отмена ─────────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                s.cancel,
                style: GoogleFonts.nunito(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.45),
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
