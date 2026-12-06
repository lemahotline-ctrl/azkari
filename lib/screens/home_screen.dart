import 'package:flutter/material.dart';

import '../data/hisn.dart';
import '../theme/azkar_theme.dart';
import '../widgets/app_background.dart';
import 'feed_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                      ),
                      icon: Icon(Icons.settings_outlined, color: colors.muted),
                      tooltip: 'الإعدادات',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Center(
                  child: Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset('assets/icon/icon_1024.png'),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'أذكار ريلز',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: colors.gold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'من حصن المسلم · بالعدد والمصدر',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: colors.muted, height: 1.6),
                ),
                const Spacer(),
                _SessionCard(
                  title: 'أذكار الصباح',
                  subtitle: '${morningAdhkar.items.length} ذكرًا',
                  icon: Icons.wb_twilight_rounded,
                  onTap: () => _open(context, morningAdhkar, 'أذكار الصباح'),
                ),
                const SizedBox(height: 14),
                _SessionCard(
                  title: 'أذكار المساء',
                  subtitle: '${eveningAdhkar.items.length} ذكرًا',
                  icon: Icons.nightlight_round,
                  onTap: () => _open(context, eveningAdhkar, 'أذكار المساء'),
                ),
                const Spacer(),
                Text(
                  '﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: colors.goldSoft, height: 1.9),
                ),
                const SizedBox(height: 8),
                Text(
                  'اسحب لأعلى للذكر التالي · اضغط في أي مكان للعدّ',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: colors.muted, height: 1.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, AdhkarCategory category, String title) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FeedScreen(category: category, title: title),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: <Color>[
                colors.card,
                colors.card.withValues(alpha: 0.75),
              ],
            ),
            border: Border.all(color: colors.cardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.gold.withValues(alpha: 0.12),
                    border: Border.all(color: colors.gold.withValues(alpha: 0.35)),
                  ),
                  child: Icon(icon, color: colors.gold, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 14, color: colors.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: colors.gold.withValues(alpha: 0.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
