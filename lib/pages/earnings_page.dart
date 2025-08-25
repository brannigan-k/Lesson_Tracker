import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../ui/styles.dart';

class EarningsPage extends StatefulWidget {
  const EarningsPage({super.key});
  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  late DateTime _cursor; // any day in selected month
  String get _monthShort => DateFormat('MMM yyyy').format(_cursor);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _cursor = DateTime(now.year, now.month, 1);
  }

  // Month + Year only (2 wheels)
  Future<void> _pickMonthYear() async {
    final months = List<String>.generate(
      12,
          (i) => DateFormat('MMMM').format(DateTime(2000, i + 1, 1)),
    );
    final years = List<int>.generate(15, (i) => DateTime.now().year - 5 + i);

    int selMonth = _cursor.month - 1;
    int selYearIndex = years.indexOf(_cursor.year);

    await showCupertinoModalPopup(
      context: context,
      builder: (ctx) => SafeArea(
        top: false,
        child: Container(
          height: 300,
          color: CupertinoColors.systemGroupedBackground.resolveFrom(ctx),
          child: Column(
            children: [
              SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      onPressed: () {
                        final year =
                        years[selYearIndex.clamp(0, years.length - 1)];
                        setState(() => _cursor = DateTime(year, selMonth + 1, 1));
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: CupertinoPicker(
                        scrollController:
                        FixedExtentScrollController(initialItem: selMonth),
                        itemExtent: 34,
                        onSelectedItemChanged: (i) => selMonth = i,
                        children: [for (final m in months) Center(child: Text(m))],
                      ),
                    ),
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                            initialItem: selYearIndex),
                        itemExtent: 34,
                        onSelectedItemChanged: (i) => selYearIndex = i,
                        children: [for (final y in years) Center(child: Text('$y'))],
                      ),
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

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    // Month totals
    double monthTotal = 0;
    double monthHours = 0;
    for (final s in app.schools) {
      final ls = app
          .lessonsFor(s.id)
          .where((l) => l.date.year == _cursor.year && l.date.month == _cursor.month)
          .toList();
      monthHours += ls.fold<double>(0, (a, b) => a + b.hours);
      monthTotal += ls.fold<double>(0, (a, b) => a + (b.hours * s.hourlyRate));
    }

    // All-time totals
    double allTimeTotal = 0;
    for (final s in app.schools) {
      final ls = app.lessonsFor(s.id);
      allTimeTotal += ls.fold<double>(0, (a, b) => a + (b.hours * s.hourlyRate));
    }

    return CupertinoPageScaffold(
      backgroundColor: kPageBg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Simple header with month button aligned right
          CupertinoSliverNavigationBar(
            largeTitle: Row(
              children: [
                const Text('Earnings'),
                const Spacer(),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  minSize: 30,
                  onPressed: _pickMonthYear,
                  child: Text(
                    _monthShort,
                    style: TextStyle(
                      fontSize: 17,
                      color: CupertinoColors.activeGreen.resolveFrom(context),
                    ),
                  ),
                ),
              ],
            ),
            border: null,
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month card
                  Container(
                    decoration: kCardDecoration(context),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(CupertinoIcons.money_dollar_circle,
                                size: 24, color: CupertinoColors.activeGreen),
                            SizedBox(width: 10),
                            Text('Total Earnings (Month)',
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('\$${monthTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 44, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(
                          '${monthHours.toStringAsFixed(1)} hours • $_monthShort',
                          style: kSecondaryTextStyle(context),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // All-time card
                  Container(
                    decoration: kCardDecoration(context),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(CupertinoIcons.money_dollar_circle,
                                size: 24, color: CupertinoColors.activeGreen),
                            SizedBox(width: 10),
                            Text('Total Earnings (All-Time)',
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('\$${allTimeTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 44, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
