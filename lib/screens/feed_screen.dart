import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/hisn.dart';
import '../theme/azkar_theme.dart';
import '../widgets/app_background.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({
    super.key,
    required this.category,
    required this.title,
    this.openSourceOnStart = false,
  });

  final AdhkarCategory category;
  final String title;

  /// Screenshot support: open the source sheet right after the first frame.
  final bool openSourceOnStart;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> with TickerProviderStateMixin {
  late final List<Dhikr> _items;
  late final PageController _controller;
  final Map<int, int> _counted = <int, int>{};
  final List<_Bubble> _bubbles = <_Bubble>[];
  final List<_Bubble> _milestones = <_Bubble>[];
  static const List<String> _milestoneEmoji = <String>['❤️', '💪', '✨', '🌿', '🤲', '⭐', '💚', '🌙', '🌟'];
  int _page = 0;
  int _bubbleId = 0;

  @override
  void initState() {
    super.initState();
    _items = widget.category.items;
    _controller = PageController();
    if (widget.openSourceOnStart && _items.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showSource(_items.first);
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    for (final _Bubble b in _bubbles) {
      b.controller.dispose();
    }
    for (final _Bubble b in _milestones) {
      b.controller.dispose();
    }
    super.dispose();
  }

  int get _doneCount => _counted.entries
      .where((MapEntry<int, int> e) => e.key < _items.length && e.value >= _items[e.key].count)
      .length;

  bool get _isDonePage => _page >= _items.length;

  void _handleTap(TapDownDetails details, int index) {
    final Dhikr item = _items[index];
    final int done = _counted[index] ?? 0;
    if (done >= item.count) {
      return;
    }
    final int next = done + 1;
    _counted[index] = next;

    _spawnBubble(details.localPosition);
    if (item.count >= 100 && next % 10 == 0 && next < 100) {
      _spawnMilestone(_milestoneEmoji[next ~/ 10 - 1]);
    }
    if (next >= item.count) {
      HapticFeedback.mediumImpact();
      Future<void>.delayed(const Duration(milliseconds: 650), () {
        if (!mounted) {
          return;
        }
        if (index + 1 <= _items.length) {
          _controller.nextPage(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
          );
        }
      });
    } else {
      HapticFeedback.selectionClick();
    }
    setState(() {});
  }

  void _spawnBubble(Offset position) {
    final int id = _bubbleId++;
    final AnimationController controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    final _Bubble bubble = _Bubble(id: id, position: position, controller: controller);
    _bubbles.add(bubble);
    controller.forward().whenComplete(() {
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _bubbles.removeWhere((_Bubble b) => b.id == id);
      });
      controller.dispose();
    });
  }

  void _spawnMilestone(String emoji) {
    final int id = _bubbleId++;
    final AnimationController controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    final _Bubble milestone = _Bubble(
      id: id,
      position: Offset.zero,
      controller: controller,
      emoji: emoji,
    );
    // One emoji at a time: a new milestone replaces any that is still showing.
    _milestones
      ..clear()
      ..add(milestone);
    HapticFeedback.lightImpact();
    controller.forward().whenComplete(() {
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _milestones.removeWhere((_Bubble b) => b.id == id);
      });
      controller.dispose();
    });
  }

  void _showSource(Dhikr item) {
    final AzkarColors colors = AzkarColors.of(context);
    AnimationController? instant;
    if (widget.openSourceOnStart) {
      instant = AnimationController(
          vsync: this, duration: Duration.zero, value: 1.0);
    }
    showModalBottomSheet<void>(
      transitionAnimationController: instant,
      context: context,
      backgroundColor: colors.card,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'المصدر',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: colors.gold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.reference.isEmpty ? 'حصن المسلم' : item.reference,
                    style: TextStyle(fontSize: 15, color: colors.text, height: 1.9),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'من كتاب حصن المسلم للقحطاني',
                    style: TextStyle(fontSize: 13, color: colors.muted, height: 1.7),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    final double progress = _items.isEmpty ? 0 : _doneCount / _items.length;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(Icons.arrow_forward_rounded, color: colors.text),
                      tooltip: 'رجوع',
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: colors.text,
                              height: 1.4,
                            ),
                          ),
                          Text(
                            _isDonePage
                                ? 'انتهت'
                                : '${math.min(_page + 1, _items.length)} من ${_items.length}',
                            style: TextStyle(fontSize: 13, color: colors.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _counted.clear();
                          _page = 0;
                        });
                        _controller.jumpToPage(0);
                      },
                      icon: Icon(Icons.refresh_rounded, color: colors.muted),
                      tooltip: 'من جديد',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(colors.gold),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  scrollDirection: Axis.vertical,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _items.length + 1,
                  onPageChanged: (int index) => setState(() => _page = index),
                  itemBuilder: (BuildContext context, int index) {
                    if (index >= _items.length) {
                      return _FinishPage(
                        total: _items.length,
                        onRestart: () {
                          setState(() {
                            _counted.clear();
                            _page = 0;
                          });
                          _controller.jumpToPage(0);
                        },
                        onClose: () => Navigator.of(context).maybePop(),
                      );
                    }
                    return _buildItemPage(index);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemPage(int index) {
    final AzkarColors colors = AzkarColors.of(context);
    final Dhikr item = _items[index];
    final int done = math.min(_counted[index] ?? 0, item.count);
    final bool complete = done >= item.count;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (TapDownDetails d) => _handleTap(d, index),
      child: Stack(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: <Widget>[
                          Text(
                            item.text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: _fontSizeFor(item.text.length),
                              color: colors.text,
                              height: 1.95,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Icon(
                            complete ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                            size: 18,
                            color: complete ? colors.gold : Colors.white.withValues(alpha: 0.18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _CounterRing(done: done, total: item.count),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => _showSource(item),
                  child: Text(
                    'المصدر',
                    style: TextStyle(fontSize: 13, color: colors.muted),
                  ),
                ),
              ],
            ),
          ),
          for (final _Bubble bubble in _bubbles)
            AnimatedBuilder(
              animation: bubble.controller,
              builder: (BuildContext context, Widget? child) {
                final double t = bubble.controller.value;
                return Positioned(
                  left: bubble.position.dx - 70,
                  top: bubble.position.dy - 26 - 90 * Curves.easeOut.transform(t),
                  child: IgnorePointer(
                    child: Opacity(opacity: (1 - t).clamp(0.0, 1.0), child: child),
                  ),
                );
              },
              child: SizedBox(
                width: 140,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: colors.gold.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'تقبل الله',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF14201C),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          for (final _Bubble milestone in _milestones)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: milestone.controller,
                  builder: (BuildContext context, Widget? child) {
                    final double t = milestone.controller.value;
                    final double scale = 0.6 + 0.7 * Curves.easeOutBack.transform(math.min(t * 2.5, 1.0));
                    final double opacity = t < 0.65 ? 1.0 : (1 - (t - 0.65) / 0.35).clamp(0.0, 1.0);
                    return Opacity(
                      opacity: opacity,
                      child: Transform.scale(scale: scale, child: child),
                    );
                  },
                  child: Center(
                    child: Text(milestone.emoji ?? '', style: const TextStyle(fontSize: 96)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _fontSizeFor(int length) {
    if (length < 90) {
      return 30;
    }
    if (length < 200) {
      return 26;
    }
    if (length < 380) {
      return 23;
    }
    return 20;
  }
}

class _CounterRing extends StatelessWidget {
  const _CounterRing({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    final bool complete = done >= total;
    return SizedBox(
      width: 78,
      height: 78,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox(
            width: 78,
            height: 78,
            child: CircularProgressIndicator(
              value: total == 0 ? 0 : done / total,
              strokeWidth: 2.4,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(
                complete ? colors.gold : colors.gold.withValues(alpha: 0.75),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                complete ? 'تم' : '${total - done}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: colors.gold,
                  height: 1.1,
                ),
              ),
              if (!complete && total > 1)
                Text(
                  'باقي',
                  style: TextStyle(fontSize: 10, color: colors.muted, height: 1.2),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinishPage extends StatelessWidget {
  const _FinishPage({required this.total, required this.onRestart, required this.onClose});

  final int total;
  final VoidCallback onRestart;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.auto_awesome_rounded, size: 44, color: colors.gold),
          const SizedBox(height: 20),
          Text(
            'تمّت الأذكار',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: colors.gold, height: 1.4),
          ),
          const SizedBox(height: 10),
          Text(
            'أتممت $total ذكرًا. تقبّل الله منك.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, color: colors.text, height: 1.9),
          ),
          const SizedBox(height: 8),
          Text(
            '﴿فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ﴾',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: colors.goldSoft, height: 1.9),
          ),
          const SizedBox(height: 34),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: onRestart,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.gold,
                    side: BorderSide(color: colors.gold.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('من جديد', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: onClose,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.gold,
                    foregroundColor: const Color(0xFF14201C),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('رجوع', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bubble {
  _Bubble({required this.id, required this.position, required this.controller, this.emoji});

  final String? emoji;
  final int id;
  final Offset position;
  final AnimationController controller;
}
