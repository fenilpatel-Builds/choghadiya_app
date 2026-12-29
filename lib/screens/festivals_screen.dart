import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_data.dart';
import '../utils/panchang_calculator.dart';

class FestivalsView extends StatelessWidget {
  final AppLanguage language;

  const FestivalsView({super.key, required this.language});

  String _daysAwayLabel(int days, AppLanguage lang) {
    if (days == 0) {
      return switch (lang) {
        AppLanguage.en => 'Today',
        AppLanguage.gu => 'આજે',
        AppLanguage.hi => 'आज',
      };
    }
    if (days == 1) {
      return switch (lang) {
        AppLanguage.en => 'Tomorrow',
        AppLanguage.gu => 'કાલે',
        AppLanguage.hi => 'कल',
      };
    }
    return switch (lang) {
      AppLanguage.en => 'In $days days',
      AppLanguage.gu => '$days દિવસમાં',
      AppLanguage.hi => '$days दिन में',
    };
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final festivals = PanchangCalculator.getUpcomingFestivals(
      today,
      language,
      daysAhead: 365,
    );

    if (festivals.isEmpty) {
      return const Center(child: Text('No upcoming festivals found.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: festivals.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final f = festivals[index];
        final daysAway = f.date.difference(today).inDays;
        final isSoon = daysAway <= 7;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSoon
                  ? const Color(0xFF7C3AED)
                  : Theme.of(context).colorScheme.outlineVariant,
              width: isSoon ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('dd').format(f.date),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                    Text(
                      DateFormat('MMM').format(f.date).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateFormat('EEE, yyyy').format(f.date)} • ${f.tithiLabel}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSoon
                      ? const Color(0xFF7C3AED)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _daysAwayLabel(daysAway, language),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSoon ? Colors.white : null,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
