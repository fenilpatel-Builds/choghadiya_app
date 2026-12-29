import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_data.dart';
import '../utils/panchang_calculator.dart';
import '../utils/sun_calculator.dart';

class TithiCalendarView extends StatefulWidget {
  final AppLanguage language;
  final double latitude;
  final double longitude;

  const TithiCalendarView({
    super.key,
    required this.language,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<TithiCalendarView> createState() => _TithiCalendarViewState();
}

class _TithiCalendarViewState extends State<TithiCalendarView> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(
        _focusedMonth.year,
        _focusedMonth.month + delta,
        1,
      );
    });
  }

  List<String> _weekdays(AppLanguage lang) => switch (lang) {
    AppLanguage.en => ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    AppLanguage.gu => ['રવિ', 'સોમ', 'મંગળ', 'બુધ', 'ગુરુ', 'શુક્ર', 'શનિ'],
    AppLanguage.hi => ['रवि', 'सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि'],
  };

  @override
  Widget build(BuildContext context) {
    final lang = widget.language;
    final timeFmt = DateFormat('hh:mm a');
    final daysInMonth = DateUtils.getDaysInMonth(
      _focusedMonth.year,
      _focusedMonth.month,
    );
    final firstWeekdayOffset = _focusedMonth.weekday % 7;
    final totalCells = firstWeekdayOffset + daysInMonth;

    final selectedInfo = PanchangCalculator.calculate(_selectedDate);
    final selectedSun = SunCalculator.calculate(
      _selectedDate,
      widget.latitude,
      widget.longitude,
    );
    final selectedFestival = selectedInfo.festivalName(lang);
    final today = DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month Navigation Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeMonth(-1),
                ),
                Column(
                  children: [
                    Text(
                      DateFormat('MMMM yyyy').format(_focusedMonth),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${selectedInfo.monthName(lang)} • ${selectedInfo.vikramSamvat}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Today',
                      icon: const Icon(Icons.today),
                      onPressed: () {
                        setState(() {
                          _focusedMonth = DateTime(today.year, today.month, 1);
                          _selectedDate = DateTime(
                            today.year,
                            today.month,
                            today.day,
                          );
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _changeMonth(1),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Weekday Headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: _weekdays(lang).map((day) {
                return Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),

          // Calendar Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.78,
              mainAxisSpacing: 5,
              crossAxisSpacing: 5,
            ),
            itemCount: totalCells,
            itemBuilder: (context, index) {
              if (index < firstWeekdayOffset) return const SizedBox.shrink();

              final dayNum = index - firstWeekdayOffset + 1;
              final cellDate = DateTime(
                _focusedMonth.year,
                _focusedMonth.month,
                dayNum,
              );
              final info = PanchangCalculator.calculate(cellDate);
              final hasFestival = info.festivalName(lang) != null;

              final isSelected =
                  cellDate.year == _selectedDate.year &&
                  cellDate.month == _selectedDate.month &&
                  cellDate.day == _selectedDate.day;
              final isToday =
                  cellDate.year == today.year &&
                  cellDate.month == today.month &&
                  cellDate.day == today.day;

              Color? highlightColor;
              if (hasFestival) {
                highlightColor = const Color(0xFF7C3AED);
              } else if (info.isPoonam) {
                highlightColor = const Color(0xFFD97706);
              } else if (info.isAmas) {
                highlightColor = const Color(0xFFDC2626);
              } else if (info.isEkadashi) {
                highlightColor = const Color(0xFF1B8A5A);
              }

              return InkWell(
                onTap: () => setState(() => _selectedDate = cellDate),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : (highlightColor?.withValues(alpha: 0.12) ??
                              Theme.of(
                                context,
                              ).colorScheme.surfaceContainerLowest),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isToday
                          ? Theme.of(context).colorScheme.primary
                          : (highlightColor ??
                                Theme.of(context).colorScheme.outlineVariant),
                      width: isToday ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : null,
                            ),
                          ),
                          if (hasFestival)
                            Text(
                              '★',
                              style: TextStyle(
                                fontSize: 8,
                                color: isSelected
                                    ? Colors.amberAccent
                                    : const Color(0xFF7C3AED),
                              ),
                            ),
                        ],
                      ),
                      Text(
                        info.shortCellLabel(lang),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.9)
                              : (highlightColor ?? Colors.grey.shade600),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Legend Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Wrap(
              spacing: 14,
              alignment: WrapAlignment.center,
              children: [
                _legendDot(
                  const Color(0xFF7C3AED),
                  lang == AppLanguage.gu
                      ? 'તહેવાર'
                      : lang == AppLanguage.hi
                      ? 'त्योहार'
                      : 'Festival',
                ),
                _legendDot(
                  const Color(0xFF1B8A5A),
                  lang == AppLanguage.gu
                      ? 'અગિયારસ'
                      : lang == AppLanguage.hi
                      ? 'एकादशी'
                      : 'Ekadashi',
                ),
                _legendDot(
                  const Color(0xFFD97706),
                  lang == AppLanguage.gu
                      ? 'પૂનમ'
                      : lang == AppLanguage.hi
                      ? 'पूर्णिमा'
                      : 'Poonam',
                ),
                _legendDot(
                  const Color(0xFFDC2626),
                  lang == AppLanguage.gu
                      ? 'અમાસ'
                      : lang == AppLanguage.hi
                      ? 'अमावस्या'
                      : 'Amas',
                ),
              ],
            ),
          ),

          // Selected Day Detail Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('EEE, dd MMM yyyy').format(_selectedDate),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '☀ ${timeFmt.format(selectedSun.sunrise)} • ☾ ${timeFmt.format(selectedSun.sunset)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      selectedInfo.moonEmoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${selectedInfo.monthName(lang)} ${selectedInfo.pakshaLabel(lang)} ${selectedInfo.tithiName(lang)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _miniTag(
                      '${lang == AppLanguage.gu
                          ? "રાશિ"
                          : lang == AppLanguage.hi
                          ? "राशि"
                          : "Rashi"}: ${selectedInfo.rashiName(lang)}',
                      Colors.indigo,
                    ),
                    _miniTag(
                      '${lang == AppLanguage.gu
                          ? "નક્ષત્ર"
                          : lang == AppLanguage.hi
                          ? "नक्षत्र"
                          : "Nakshatra"}: ${selectedInfo.nakshatraName(lang)}',
                      Colors.teal,
                    ),
                    if (selectedInfo.isVinchhudo)
                      _miniTag(
                        lang == AppLanguage.gu
                            ? '⚠ વિંછુડો'
                            : lang == AppLanguage.hi
                            ? '⚠ विंछुड़ो'
                            : '⚠ Vinchhudo',
                        Colors.red,
                      ),
                    if (selectedInfo.isPanchak)
                      _miniTag(
                        lang == AppLanguage.gu
                            ? '⚠ પંચક'
                            : lang == AppLanguage.hi
                            ? '⚠ पंचक'
                            : '⚠ Panchak',
                        Colors.deepOrange,
                      ),
                  ],
                ),
                if (selectedFestival != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '🎉 $selectedFestival',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _miniTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
