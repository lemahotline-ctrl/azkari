import 'package:flutter/material.dart';

import '../settings/app_settings.dart';
import '../theme/azkar_theme.dart';
import '../widgets/app_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppSettingsController settings = SettingsScope.of(context);
    final AzkarColors colors = AzkarColors.of(context);
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 20, 0),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(Icons.arrow_forward_rounded, color: colors.text),
                      tooltip: 'رجوع',
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'الإعدادات',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                  children: <Widget>[
                    _SectionLabel(text: 'الخلفية', colors: colors),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.72,
                      children: <Widget>[
                        for (final BackgroundChoice option in BackgroundChoice.values)
                          _BackgroundTile(
                            option: option,
                            selected: settings.background == option,
                            onTap: () => settings.setBackground(option),
                          ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    _SectionLabel(text: 'حجم الخط', colors: colors),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        for (final FontSizeOption option in FontSizeOption.values) ...<Widget>[
                          Expanded(
                            child: _SizeChip(
                              label: option.label,
                              selected: settings.fontSize == option,
                              onTap: () => settings.setFontScale(option.scale),
                            ),
                          ),
                          if (option != FontSizeOption.values.last) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    const SizedBox(height: 26),
                    _SectionLabel(text: 'الاهتزاز', colors: colors),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 6, 12, 6),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.cardBorder),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'اهتزاز خفيف عند الانتقال من ذكر إلى ذكر',
                              style: TextStyle(fontSize: 15, color: colors.text, height: 1.6),
                            ),
                          ),
                          Switch(
                            value: settings.transitionHaptic,
                            activeColor: colors.gold,
                            onChanged: (bool value) => settings.setTransitionHaptic(value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.cardBorder),
                      ),
                      child: Column(
                        children: <Widget>[
                          Text(
                            'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 21,
                              color: colors.text,
                              height: 1.95,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'معاينة حجم الخط',
                            style: TextStyle(fontSize: 12, color: colors.muted, height: 1.6),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'يُحفظ اختيارك على الجهاز، ويبقى في كل مرة تفتح التطبيق.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: colors.muted, height: 1.7),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text, required this.colors});

  final String text;
  final AzkarColors colors;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.gold, height: 1.5),
    );
  }
}

class _BackgroundTile extends StatelessWidget {
  const _BackgroundTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final BackgroundChoice option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    final AzkarColors preview = AzkarColors.forBackground(option);
    return Semantics(
      button: true,
      selected: selected,
      label: 'خلفية ${option.label}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? colors.gold : colors.cardBorder,
              width: selected ? 2 : 1,
            ),
          ),
          padding: EdgeInsets.all(selected ? 2 : 3),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: preview.backgroundColors,
                    ),
                  ),
                ),
                if (option.asset != null)
                  Image.asset(option.asset!, fit: BoxFit.cover, filterQuality: FilterQuality.low),
                if (option.asset != null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          for (final Color c in preview.scrim)
                            c.withValues(alpha: c.a * 0.45),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: const BoxDecoration(color: Color(0xA6000000)),
                    child: Text(
                      option.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFF7F2E6),
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                if (selected)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.gold,
                      ),
                      child: const Icon(Icons.check_rounded, size: 14, color: Color(0xFF14201C)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? colors.gold : colors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? colors.gold : colors.cardBorder),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? const Color(0xFF14201C) : colors.text,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
