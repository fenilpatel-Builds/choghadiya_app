import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/choghadiya_model.dart';
import 'screens/festivals_screen.dart';
import 'screens/tithi_calendar_screen.dart';
import 'utils/app_data.dart';
import 'utils/panchang_calculator.dart';

void main() {
  runApp(const ChoghadiyaApp());
}

class ChoghadiyaApp extends StatefulWidget {
  const ChoghadiyaApp({super.key});

  @override
  State<ChoghadiyaApp> createState() => _ChoghadiyaAppState();
}

class _ChoghadiyaAppState extends State<ChoghadiyaApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Current Choghadiya',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFE65100),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFFE65100),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: ChoghadiyaHomeScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class ChoghadiyaHomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const ChoghadiyaHomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<ChoghadiyaHomeScreen> createState() => _ChoghadiyaHomeScreenState();
}

class _ChoghadiyaHomeScreenState extends State<ChoghadiyaHomeScreen> {
  late Timer _timer;

  int _navIndex = 0; // 0 = Choghadiya, 1 = Tithi Calendar, 2 = Festivals
  bool _showDaySlots = true;
  AppLanguage _lang = AppLanguage.gu; // Default: Gujarati
  DateTime _now = DateTime.now();
  DateTime? _customDate;

  // Fixed standard Gujarat coordinates (Ahmedabad)
  static const double _latitude = 23.0225;
  static const double _longitude = 72.5714;

  late ChoghadiyaDayData _data;

  @override
  void initState() {
    super.initState();
    _recalculate();

    final active = _data.getActiveSlot(_now);
    if (active != null && !active.isDay) {
      _showDaySlots = false;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _now = DateTime.now();
        if (_customDate == null) {
          _recalculate();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _recalculate() {
    _data = ChoghadiyaEngine.generate(
      referenceTime: _customDate ?? _now,
      latitude: _latitude,
      longitude: _longitude,
      respectVedicMidnight: _customDate == null,
    );
  }

  ChoghadiyaSlot? _getNextGoodSlot(DateTime now) {
    final all = [..._data.daySlots, ..._data.nightSlots];
    for (final s in all) {
      if (s.startTime.isAfter(now) &&
          s.quality == ChoghadiyaQuality.auspicious) {
        return s;
      }
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate ?? _now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        final isToday =
            picked.year == _now.year &&
            picked.month == _now.month &&
            picked.day == _now.day;
        _customDate = isToday ? null : picked;
        _recalculate();
      });
    }
  }

  String _formatCountdown(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _calendarTitle(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Tithi Calendar',
    AppLanguage.gu => 'તિથિ કેલેન્ડર',
    AppLanguage.hi => 'तिथि कैलेंडर',
  };

  String _choghadiyaNavLabel(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Choghadiya',
    AppLanguage.gu => 'ચોઘડિયા',
    AppLanguage.hi => 'चौघड़िया',
  };

  String _festivalsTitle(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Festivals',
    AppLanguage.gu => 'તહેવારો',
    AppLanguage.hi => 'त्योहार',
  };

  String _nextGoodLabel(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Next Good',
    AppLanguage.gu => 'આગામી શુભ',
    AppLanguage.hi => 'अगला शुभ',
  };

  @override
  Widget build(BuildContext context) {
    final appBarTitle = switch (_navIndex) {
      0 => AppStrings.appTitle(_lang),
      1 => _calendarTitle(_lang),
      _ => _festivalsTitle(_lang),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        actions: [
          PopupMenuButton<AppLanguage>(
            tooltip: 'Language',
            icon: const Icon(Icons.translate),
            onSelected: (lang) => setState(() => _lang = lang),
            itemBuilder: (_) => const [
              PopupMenuItem(value: AppLanguage.gu, child: Text('ગુજરાતી')),
              PopupMenuItem(value: AppLanguage.hi, child: Text('हिंदी')),
              PopupMenuItem(value: AppLanguage.en, child: Text('English')),
            ],
          ),
          IconButton(
            tooltip: 'Toggle Dark Mode',
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: switch (_navIndex) {
        0 => _buildChoghadiyaBody(),
        1 => TithiCalendarView(
          language: _lang,
          latitude: _latitude,
          longitude: _longitude,
        ),
        _ => FestivalsView(language: _lang),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (idx) => setState(() => _navIndex = idx),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.access_time_outlined),
            selectedIcon: const Icon(Icons.access_time_filled),
            label: _choghadiyaNavLabel(_lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: _calendarTitle(_lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.celebration_outlined),
            selectedIcon: const Icon(Icons.celebration),
            label: _festivalsTitle(_lang),
          ),
        ],
      ),
    );
  }

  Widget _buildChoghadiyaBody() {
    final timeFmt = DateFormat('hh:mm a');
    final dateFmt = DateFormat('EEE, dd MMM yyyy');
    final activeSlot = _customDate == null ? _data.getActiveSlot(_now) : null;
    final nextGood =
        (activeSlot != null &&
            activeSlot.quality == ChoghadiyaQuality.inauspicious)
        ? _getNextGoodSlot(_now)
        : null;
    final panchang = PanchangCalculator.calculate(_data.vedicDate);
    final slots = _showDaySlots ? _data.daySlots : _data.nightSlots;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Date + Sunrise/Sunset Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dateFmt.format(_data.vedicDate),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit_calendar, size: 14),
                      ],
                    ),
                    Text(
                      '${panchang.monthName(_lang)} ${panchang.pakshaLabel(_lang)} ${panchang.tithiName(_lang)}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '☀ ${timeFmt.format(_data.sunrise)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    '☾ ${timeFmt.format(_data.sunset)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 2. Minimal Compact Live Banner
          if (activeSlot != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: activeSlot.color.withValues(alpha: 0.11),
                border: Border.all(color: activeSlot.color, width: 1.3),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            AppStrings.slotName(activeSlot.name, _lang),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: activeSlot.color,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: activeSlot.color,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              AppStrings.qualityLabel(
                                activeSlot.quality,
                                _lang,
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _formatCountdown(activeSlot.endTime.difference(_now)),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: activeSlot.color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${timeFmt.format(activeSlot.startTime)} – ${timeFmt.format(activeSlot.endTime)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: activeSlot.progressAt(_now),
                      minHeight: 5,
                      backgroundColor: activeSlot.color.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(activeSlot.color),
                    ),
                  ),
                  if (nextGood != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B8A5A).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${_nextGoodLabel(_lang)}: ${AppStrings.slotName(nextGood.name, _lang)} • ${timeFmt.format(nextGood.startTime)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B8A5A),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )
          else
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _customDate = null;
                    _recalculate();
                  });
                },
                icon: const Icon(Icons.restore, size: 18),
                label: Text(AppStrings.backToToday(_lang)),
              ),
            ),

          const SizedBox(height: 8),

          // 3. Today's Rashi, Nakshatra, Vinchhudo & Panchak Pills
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _infoPill(
                '${_lang == AppLanguage.gu
                    ? "રાશિ"
                    : _lang == AppLanguage.hi
                    ? "राशि"
                    : "Rashi"}: ${panchang.rashiName(_lang)}',
                Colors.indigo,
              ),
              _infoPill(
                '${_lang == AppLanguage.gu
                    ? "નક્ષત્ર"
                    : _lang == AppLanguage.hi
                    ? "नक्षत्र"
                    : "Nakshatra"}: ${panchang.nakshatraName(_lang)}',
                Colors.teal,
              ),
              if (panchang.isVinchhudo)
                _infoPill(
                  _lang == AppLanguage.gu
                      ? '⚠ વિંછુડો'
                      : _lang == AppLanguage.hi
                      ? '⚠ विंछुड़ो'
                      : '⚠ Vinchhudo',
                  Colors.red,
                ),
              if (panchang.isPanchak)
                _infoPill(
                  _lang == AppLanguage.gu
                      ? '⚠ પંચક'
                      : _lang == AppLanguage.hi
                      ? '⚠ पंचक'
                      : '⚠ Panchak',
                  Colors.deepOrange,
                ),
            ],
          ),

          const SizedBox(height: 8),

          // 4. Abhijit Muhurat & Rahu Kaal Row
          Row(
            children: [
              Expanded(
                child: _buildMuhuratChip(
                  title: AppStrings.abhijitMuhurat(_lang),
                  window: _data.abhijitMuhurat,
                  color: const Color(0xFF1B8A5A),
                  timeFmt: timeFmt,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMuhuratChip(
                  title: AppStrings.rahuKaal(_lang),
                  window: _data.rahuKaal,
                  color: const Color(0xFFDC2626),
                  timeFmt: timeFmt,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 5. Day / Night Segmented Switch
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.wb_sunny_outlined, size: 18),
                  label: Text(AppStrings.dayTab(_lang)),
                ),
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.nights_stay_outlined, size: 18),
                  label: Text(AppStrings.nightTab(_lang)),
                ),
              ],
              selected: {_showDaySlots},
              onSelectionChanged: (sel) =>
                  setState(() => _showDaySlots = sel.first),
            ),
          ),

          const SizedBox(height: 12),

          // 6. Scrollable Slot List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slots.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final slot = slots[index];
              final isActive = _customDate == null && slot.isActiveAt(_now);

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? slot.color.withValues(alpha: 0.14)
                      : Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive
                        ? slot.color
                        : Theme.of(context).colorScheme.outlineVariant,
                    width: isActive ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 38,
                      decoration: BoxDecoration(
                        color: slot.color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                AppStrings.slotName(slot.name, _lang),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isActive ? slot.color : null,
                                ),
                              ),
                              if (isActive) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: slot.color,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    AppStrings.now(_lang),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            AppStrings.qualityLabel(slot.quality, _lang),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: slot.color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${timeFmt.format(slot.startTime)}\n${timeFmt.format(slot.endTime)}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _infoPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildMuhuratChip({
    required String title,
    required TimeWindow window,
    required Color color,
    required DateFormat timeFmt,
  }) {
    final isActive = _customDate == null && window.isActiveAt(_now);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isActive ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? color : color.withValues(alpha: 0.35),
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${timeFmt.format(window.startTime)} – ${timeFmt.format(window.endTime)}',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
