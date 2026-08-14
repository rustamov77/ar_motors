import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/app_theme.dart';

// ── FAQ / Справочник ──────────────────────────────────────────────────────────

class FaqScreen extends StatelessWidget {
  final bool isRu;
  const FaqScreen({super.key, required this.isRu});

  List<(String, String)> get _items => isRu
      ? const [
          (
            'Как купить автомобиль?',
            'Выберите авто в каталоге, откройте карточку и нажмите «Оставить '
                'заявку». Также можно связаться с нами по телефону или в Telegram — '
                'менеджер свяжется с вами в ближайшее время.',
          ),
          (
            'Есть ли гарантия на автомобили?',
            'Да, на автомобили предоставляется гарантия. Точные условия по каждой '
                'модели уточняйте у менеджера отдела продаж.',
          ),
          (
            'Можно ли купить авто в кредит или рассрочку?',
            'Да, мы работаем с банками-партнёрами и предлагаем кредит и рассрочку. '
                'Свяжитесь с нами, чтобы рассчитать удобные условия.',
          ),
          (
            'Можно ли осмотреть авто и пройти тест-драйв?',
            'Конечно. Запишитесь на осмотр и тест-драйв, связавшись с нашим '
                'отделом продаж по телефону или в Telegram.',
          ),
          (
            'Принимаете ли вы автомобиль в trade-in?',
            'Да, мы рассматриваем обмен старого автомобиля на новый. Оставьте '
                'заявку с описанием вашего авто, и мы оценим его.',
          ),
        ]
      : const [
          (
            'How do I buy a car?',
            'Pick a car in the catalog, open its page and tap "Leave a request". '
                'You can also contact us by phone or Telegram — a manager will get '
                'back to you shortly.',
          ),
          (
            'Do the cars come with a warranty?',
            'Yes, our cars come with a warranty. Ask the sales manager for the '
                'exact terms for each specific model.',
          ),
          (
            'Can I buy a car on credit or in installments?',
            'Yes, we work with partner banks and offer credit and installment '
                'plans. Contact us to calculate convenient terms.',
          ),
          (
            'Can I inspect the car and take a test drive?',
            'Of course. Book an inspection and a test drive by contacting our '
                'sales department by phone or Telegram.',
          ),
          (
            'Do you accept trade-ins?',
            'Yes, we consider trading in your old car. Leave a request with a '
                'description of your vehicle and we will appraise it.',
          ),
        ];

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(isRu ? 'Справочник' : 'References',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w800)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        separatorBuilder: (ctx, i) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          final item = items[i];
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color ??
                  Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                iconColor: AppTheme.accent,
                collapsedIconColor: AppTheme.accent,
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                title: Text(
                  item.$1,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                children: [
                  Text(
                    item.$2,
                    style: GoogleFonts.nunito(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.65),
                      fontSize: 13.5,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Политика конфиденциальности ───────────────────────────────────────────────

class PrivacyPolicyScreen extends StatelessWidget {
  final bool isRu;
  const PrivacyPolicyScreen({super.key, required this.isRu});

  List<(String, String)> get _sections => isRu
      ? const [
          (
            'Общие положения',
            'AR MOTORS уважает вашу конфиденциальность. Настоящая политика '
                'описывает, какие данные мы собираем и как их используем при '
                'использовании приложения.',
          ),
          (
            'Какие данные мы собираем',
            'Мы собираем только те данные, которые вы добровольно указываете при '
                'оформлении заявки: имя, номер телефона и текст сообщения.',
          ),
          (
            'Как мы используем данные',
            'Ваши данные используются исключительно для обработки заявок и связи '
                'с вами по вопросам покупки автомобиля. Мы не используем их для '
                'рассылки рекламы без вашего согласия.',
          ),
          (
            'Передача третьим лицам',
            'Мы не продаём и не передаём ваши персональные данные третьим лицам, '
                'за исключением случаев, предусмотренных законодательством.',
          ),
          (
            'Хранение данных',
            'Данные заявок хранятся в защищённой базе данных и доступны только '
                'администраторам AR MOTORS.',
          ),
          (
            'Контакты',
            'По вопросам, связанным с обработкой персональных данных, свяжитесь '
                'с нами в Telegram: @russtaamov7.',
          ),
        ]
      : const [
          (
            'General provisions',
            'AR MOTORS respects your privacy. This policy describes what data we '
                'collect and how we use it while you use the app.',
          ),
          (
            'What data we collect',
            'We only collect the data you voluntarily provide when submitting a '
                'request: your name, phone number and the message text.',
          ),
          (
            'How we use the data',
            'Your data is used solely to process requests and to contact you '
                'regarding a car purchase. We do not use it for advertising without '
                'your consent.',
          ),
          (
            'Sharing with third parties',
            'We do not sell or share your personal data with third parties, '
                'except as required by law.',
          ),
          (
            'Data storage',
            'Request data is stored in a secure database and is accessible only '
                'to AR MOTORS administrators.',
          ),
          (
            'Contacts',
            'For any questions regarding the processing of personal data, contact '
                'us on Telegram: @russtaamov7.',
          ),
        ];

  @override
  Widget build(BuildContext context) {
    final sections = _sections;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          isRu ? 'Политика конфиденциальности' : 'Privacy Policy',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            isRu ? 'Последнее обновление: 15.06.2026' : 'Last updated: 15.06.2026',
            style: GoogleFonts.nunito(
              color: onSurface.withValues(alpha: 0.4),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          for (final sec in sections) ...[
            Text(
              sec.$1,
              style: GoogleFonts.nunito(
                color: onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              sec.$2,
              style: GoogleFonts.nunito(
                color: onSurface.withValues(alpha: 0.65),
                fontSize: 14,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 22),
          ],
        ],
      ),
    );
  }
}
