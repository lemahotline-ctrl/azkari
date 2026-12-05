import 'package:flutter/material.dart';

import '../data/adhkar.dart';
import '../theme/palette.dart';
import '../widgets/gradient_background.dart';
import 'feed_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final int morning = adhkarFor(Session.morning).length;
    final int evening = adhkarFor(Session.evening).length;
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 18),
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
                const Text(
                  'أذكار ريلز',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Palette.gold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'أذكار الصباح والمساء',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, color: Palette.muted, height: 1.6),
                ),
                const Spacer(),
                _SessionCard(
                  title: 'أذكار الصباح',
                  subtitle: '$morning ذكرًا',
                  icon: Icons.wb_twilight_rounded,
                  onTap: () => _open(context, Session.morning, 'أذكار الصباح'),
                ),
                const SizedBox(height: 14),
                _SessionCard(
                  title: 'أذكار المساء',
                  subtitle: '$evening ذكرًا',
                  icon: Icons.nightlight_round,
                  onTap: () => _open(context, Session.evening, 'أذكار المساء'),
                ),
                const Spacer(),
                const Text(
                  '﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Palette.goldSoft, height: 1.9),
                ),
                const SizedBox(height: 8),
                const Text(
                  'اسحب لأعلى للذكر التالي · اضغط في أي مكان للعدّ',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Palette.muted, height: 1.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Session session, String title) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FeedScreen(session: session, title: title),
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
                Palette.card.withValues(alpha: 0.95),
                Palette.card.withValues(alpha: 0.6),
              ],
            ),
            border: Border.all(color: Palette.gold.withValues(alpha: 0.22)),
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
                    color: Palette.gold.withValues(alpha: 0.12),
                    border: Border.all(color: Palette.gold.withValues(alpha: 0.35)),
                  ),
                  child: Icon(icon, color: Palette.gold, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Palette.text,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 14, color: Palette.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: Palette.gold.withValues(alpha: 0.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
