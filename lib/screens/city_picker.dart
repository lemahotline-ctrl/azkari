import 'package:flutter/material.dart';

import '../cities.dart';
import '../theme/azkar_theme.dart';

/// نافذة اختيار المدينة: بحث بالاسم العربي، والمدن مجموعة حسب الدولة.
Future<AzkarCity?> showCityPicker(
  BuildContext context, {
  required AzkarCity selected,
}) {
  return showModalBottomSheet<AzkarCity>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _CityPickerSheet(selected: selected),
  );
}

class _CityPickerSheet extends StatefulWidget {
  const _CityPickerSheet({required this.selected});

  final AzkarCity selected;

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// عناصر القائمة: عنوان دولة ثم مدنها، بعد تصفية البحث.
  List<Object> _entries() {
    final List<Object> entries = <Object>[];
    for (final AzkarCountry country in AzkarCountry.values) {
      final List<AzkarCity> cities = <AzkarCity>[
        for (final AzkarCity city in citiesOf(country))
          if (cityMatches(city, _query)) city,
      ];
      if (cities.isEmpty) {
        continue;
      }
      entries.add(country);
      entries.addAll(cities);
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final AzkarColors colors = AzkarColors.of(context);
    final List<Object> entries = _entries();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.86,
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Column(
          children: <Widget>[
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: colors.muted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'اختر المدينة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                        height: 1.4,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: colors.muted),
                    tooltip: 'إغلاق',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _controller,
                onChanged: (String value) => setState(() => _query = value),
                style: TextStyle(fontSize: 15, color: colors.text),
                cursorColor: colors.gold,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'ابحث باسم المدينة أو الدولة',
                  hintStyle: TextStyle(fontSize: 14, color: colors.muted),
                  prefixIcon: Icon(Icons.search_rounded, color: colors.muted, size: 22),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
                          icon: Icon(Icons.cancel_rounded, color: colors.muted, size: 20),
                          tooltip: 'مسح',
                        ),
                  filled: true,
                  fillColor: colors.cardBorder.withValues(alpha: 0.18),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'لا توجد مدينة بهذا الاسم. جرّب اسمًا أقرب، أو اختر أقرب مدينة كبيرة.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: colors.muted, height: 1.7),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      itemCount: entries.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Object entry = entries[index];
                        if (entry is AzkarCountry) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
                            child: Text(
                              entry.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: colors.gold,
                                height: 1.4,
                              ),
                            ),
                          );
                        }
                        final AzkarCity city = entry as AzkarCity;
                        final bool isSelected = city.id == widget.selected.id;
                        return Material(
                          color: isSelected
                              ? colors.gold.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => Navigator.of(context).pop(city),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      city.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: colors.text,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(Icons.check_rounded, size: 18, color: colors.gold),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
