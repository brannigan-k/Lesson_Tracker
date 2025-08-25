import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../models/lesson.dart';
import '../models/school.dart';
import '../utils/pdf_generator.dart';
import '../ui/styles.dart';

class ExportPage extends StatefulWidget {
  const ExportPage({super.key});
  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  late DateTime _cursor;
  @override
  void initState() {
    super.initState();
    _cursor = DateTime(DateTime.now().year, DateTime.now().month, 1);
  }

  String get _monthShort => DateFormat('MMM yyyy').format(_cursor);
  String get _monthLong => DateFormat('MMMM').format(_cursor);
  int get _year => _cursor.year;

  Future<void> _pickMonthYear() async {
    final months = List<String>.generate(
        12, (i) => DateFormat('MMMM').format(DateTime(2000, i + 1, 1)));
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

  Future<void> _editInstructorName() async {
    final app = context.read<AppState>();
    final ctrl = TextEditingController(text: app.instructorName);

    await showCupertinoModalPopup(
      context: context,
      builder: (ctx) {
        final bg = CupertinoColors.systemGroupedBackground.resolveFrom(ctx);
        return SafeArea(
          top: false,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom, // lift on keyboard
            ),
            child: CupertinoPopupSurface(
              isSurfacePainted: true,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 8),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 44, height: 5,
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey3.resolveFrom(ctx),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Instructor's Name",
                      style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700,
                        color: CupertinoColors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    CupertinoFormSection.insetGrouped(
                      backgroundColor: bg,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      children: [
                        CupertinoFormRow(
                          prefix: const Text('Name  '),
                          child: CupertinoTextField(
                            controller: ctrl,
                            placeholder: 'Enter name',
                            textCapitalization: TextCapitalization.words,
                            clearButtonMode: OverlayVisibilityMode.editing,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) {
                              app.setInstructorName(ctrl.text.trim());
                              Navigator.of(ctx).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: CupertinoButton(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CupertinoButton.filled(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              onPressed: () {
                                app.setInstructorName(ctrl.text.trim());
                                Navigator.of(ctx).pop();
                              },
                              child: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final schools = app.schools;

    final lessonsBySchool = <String, List<Lesson>>{};
    double monthHours = 0;
    for (final s in schools) {
      final ls = app
          .lessonsFor(s.id)
          .where((l) => l.date.year == _year && l.date.month == _cursor.month)
          .toList();
      lessonsBySchool[s.id] = ls;
      monthHours += ls.fold<double>(0, (a, b) => a + b.hours);
    }
    final hasData = monthHours > 0;

    return CupertinoPageScaffold(
      backgroundColor: kPageBg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Padding(
              padding: const EdgeInsets.only(right: 16), // align to cards
              child: Row(
                children: [
                  const Text('Export'),
                  const Spacer(),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minSize: 30,
                    onPressed: _pickMonthYear,
                    child: Text(
                      _monthShort,
                      style: const TextStyle(
                        fontSize: 17,
                        color: CupertinoColors.activeOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            border: null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Instructor row
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: kCardDecoration(context),
                    child: GestureDetector(
                      onTap: _editInstructorName,
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          const Icon(CupertinoIcons.person_crop_circle,
                              size: 22, color: CupertinoColors.activeOrange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              app.instructorName.isEmpty
                                  ? 'Tap to set instructor'
                                  : app.instructorName,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Orange full-width Export button (same width as row above)
                  GestureDetector(
                    onTap: hasData
                        ? () async {
                      final pdf =
                      await PdfGenerator.generateMonthlyWorkOrders(
                        enterpriseName: 'Alunan Enterprise',
                        instructorName: app.instructorName,
                        monthLabel: _monthLong,
                        year: _year,
                        schools: schools,
                        lessonsBySchool: lessonsBySchool,
                      );
                      await Printing.sharePdf(
                        bytes: await pdf.save(),
                        filename:
                        'WorkOrders_${_monthShort.replaceAll(' ', '_')}.pdf',
                      );
                    }
                        : null,
                    child: Opacity(
                      opacity: hasData ? 1 : 0.5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: CupertinoColors.activeOrange,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Export to PDF',
                          style: TextStyle(
                              color: CupertinoColors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Text('Included Schools', style: kSecondaryTextStyle(context)),
                  const SizedBox(height: 10),

                  // List format with separators, orange text
                  Container(
                    decoration: kCardDecoration(context),
                    child: Column(
                      children: [
                        for (int i = 0; i < schools.length; i++) ...[
                          _SchoolRow(
                            name: schools[i].name,
                            count:
                            (lessonsBySchool[schools[i].id] ?? const []).length,
                          ),
                          if (i != schools.length - 1)
                            Container(
                              height: 1,
                              color: CupertinoColors.separator
                                  .resolveFrom(context)
                                  .withOpacity(0.4),
                            ),
                        ],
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

class _SchoolRow extends StatelessWidget {
  final String name;
  final int count;
  const _SchoolRow({required this.name, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(name,
              style: const TextStyle(
                  color: CupertinoColors.activeOrange, fontSize: 17)),
          const Spacer(),
          Text(
            '$count lesson(s)',
            style: const TextStyle(
                color: CupertinoColors.activeOrange, fontSize: 17),
          ),
        ],
      ),
    );
  }
}
