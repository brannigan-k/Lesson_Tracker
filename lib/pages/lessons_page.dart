import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../providers/app_state.dart';
import '../models/school.dart';
import '../models/lesson.dart';
import '../ui/styles.dart';

class LessonsPage extends StatelessWidget {
  final School school;
  const LessonsPage({super.key, required this.school});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: kPageBg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Row(
              children: [
                Text(school.name),
                const Spacer(),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  minSize: 30,
                  onPressed: () => _editLesson(context, school, null),
                  child: const Icon(CupertinoIcons.plus_circle_fill, size: 26),
                ),
              ],
            ),
            border: null,
          ),
          SliverToBoxAdapter(child: _Header(school: school)),
          const SliverPadding(padding: EdgeInsets.only(top: 8)),
          _LessonsList(school: school),
        ],
      ),
    );
  }

  Future<void> _editLesson(
      BuildContext context,
      School school,
      Lesson? lesson,
      ) async {
    final app = context.read<AppState>();
    final isEdit = lesson != null;

    DateTime date = lesson?.date ?? DateTime.now();
    String timeIn = lesson?.timeIn ?? '1500';
    String timeOut = lesson?.timeOut ?? '1700';
    final descCtrl = TextEditingController(text: lesson?.description ?? '');
    double hours = _calcHours(timeIn, timeOut);

    // Will be provided by the StatefulBuilder that wraps the sheet.
    void Function(void Function()) sheetSetState = (_) {};

    Future<void> pickDate() async {
      DateTime temp = date;
      await showCupertinoModalPopup(
        context: context,
        builder: (ctx) => _PickerSheet(
          child: CupertinoDatePicker(
            backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(ctx),
            initialDateTime: date,
            mode: CupertinoDatePickerMode.date,
            onDateTimeChanged: (d) => temp = d,
          ),
          onDone: () {
            date = DateTime(temp.year, temp.month, temp.day);
            sheetSetState(() {}); // refresh rows in the sheet
            Navigator.of(ctx).pop();
          },
        ),
      );
    }

    Future<void> pickTime({required bool isIn}) async {
      final base = _toDate(date, isIn ? timeIn : timeOut);
      DateTime temp = base;
      await showCupertinoModalPopup(
        context: context,
        builder: (ctx) => _PickerSheet(
          child: CupertinoDatePicker(
            backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(ctx),
            initialDateTime: base,
            mode: CupertinoDatePickerMode.time,
            use24hFormat: true,
            onDateTimeChanged: (d) => temp = d,
          ),
          onDone: () {
            final v = DateFormat('HHmm').format(temp);
            if (isIn) {
              timeIn = v;
            } else {
              timeOut = v;
            }
            hours = _calcHours(timeIn, timeOut);
            sheetSetState(() {}); // refresh rows + hours label
            Navigator.of(ctx).pop();
          },
        ),
      );
    }

    await showCupertinoModalPopup(
      context: context,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setStateSheet) {
          sheetSetState = setStateSheet;
          return _CupertinoFormSheet(
            title: isEdit ? 'Edit Lesson' : 'Add Lesson',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RowButton(label: 'Date', value: DateFormat('d/M/yy').format(date), onTap: pickDate),
                _RowButton(label: 'Time In', value: _dispTime(timeIn), onTap: () => pickTime(isIn: true)),
                _RowButton(label: 'Time Out', value: _dispTime(timeOut), onTap: () => pickTime(isIn: false)),
                const SizedBox(height: 8),

                Row(
                  children: [
                    const Text('Description',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: CupertinoColors.white)),
                    const Spacer(),
                    Text('Hours: ${hours.toStringAsFixed(2)}', style: kSecondaryTextStyle(sheetCtx)),
                  ],
                ),
                const SizedBox(height: 6),

                CupertinoTextField(
                  controller: descCtrl,
                  placeholder: 'Assist, Preparation...',
                  clearButtonMode: OverlayVisibilityMode.editing,
                  decoration: BoxDecoration(
                    color: CupertinoColors.secondarySystemFill.resolveFrom(sheetCtx),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: CupertinoButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CupertinoButton.filled(
                        onPressed: () {
                          final l = Lesson(
                            id: isEdit ? lesson!.id : const Uuid().v4(),
                            schoolId: school.id,
                            date: date,
                            timeIn: timeIn,
                            timeOut: timeOut,
                            description: descCtrl.text.trim(),
                            hours: double.parse(hours.toStringAsFixed(2)),
                          );
                          if (isEdit) {
                            app.updateLesson(l);
                          } else {
                            app.addLesson(l);
                          }
                          Navigator.of(sheetCtx).pop();
                        },
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final School school;
  const _Header({required this.school});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final lessons = app.lessonsFor(school.id);
    final totalHours = lessons.fold<double>(0, (a, b) => a + b.hours).toStringAsFixed(2);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Row(
        children: [
          Text(school.activity, style: kSecondaryTextStyle(context)),
          Text('  •  ', style: kSecondaryTextStyle(context)),
          Text('Rate \$${school.hourlyRate.toStringAsFixed(2)}/hr', style: kSecondaryTextStyle(context)),
          Text('  •  ', style: kSecondaryTextStyle(context)),
          Text('Total $totalHours hrs', style: kSecondaryTextStyle(context)),
        ],
      ),
    );
  }
}

class _LessonsList extends StatelessWidget {
  final School school;
  const _LessonsList({required this.school});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final items = app.lessonsFor(school.id);

    if (items.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text('No lessons yet. Tap + to add.', style: TextStyle(color: CupertinoColors.inactiveGray)),
        ),
      );
    }

    return SliverList.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final l = items[i];
        return _LessonCell(
          title: l.description.isEmpty ? 'Lesson' : l.description,
          subtitle:
          '${DateFormat('d/M/yy').format(l.date)}  •  ${_dispTime(l.timeIn)} - ${_dispTime(l.timeOut)}  •  ${l.hours.toStringAsFixed(2)} hrs',
          onMore: () => _showActions(context, school, l),
        );
      },
    );
  }

  void _showActions(BuildContext context, School s, Lesson l) {
    final app = context.read<AppState>();
    showCupertinoModalPopup(
      context: context,
      builder: (sheetCtx) => CupertinoActionSheet(
        title: const Text('Lesson'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(sheetCtx).pop();
              LessonsPage(school: s)._editLesson(context, s, l);
            },
            child: const Text('Edit'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.of(sheetCtx).pop();

              final confirmed = await showCupertinoDialog<bool>(
                context: context,
                useRootNavigator: true,
                barrierDismissible: true,
                builder: (dlgCtx) => CupertinoAlertDialog(
                  title: const Text('Delete lesson?'),
                  content: const Text('This cannot be undone.'),
                  actions: [
                    CupertinoDialogAction(
                      onPressed: () => Navigator.of(dlgCtx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    CupertinoDialogAction(
                      isDestructiveAction: true,
                      onPressed: () => Navigator.of(dlgCtx).pop(true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ) ?? false;

              if (confirmed) {
                app.deleteLesson(l.id); // stays on page and list refreshes
              }
            },
            child: const Text('Delete'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetCtx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }
}

class _LessonCell extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onMore;
  const _LessonCell({required this.title, required this.subtitle, required this.onMore});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(subtitle, style: kSecondaryTextStyle(context)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onMore,
            child: const Icon(CupertinoIcons.ellipsis_vertical, size: 22),
          ),
        ],
      ),
    );
  }
}

/* ------------ shared sheet widgets ------------- */

class _PickerSheet extends StatelessWidget {
  final Widget child;
  final VoidCallback onDone;
  const _PickerSheet({required this.child, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 300,
        color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onPressed: onDone,
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _CupertinoFormSheet extends StatelessWidget {
  final String title;
  final Widget child;
  const _CupertinoFormSheet({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        ),
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 5,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey3.resolveFrom(context),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 10),
              child: Text('', style: TextStyle(fontSize: 1)),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: CupertinoColors.white),
              ),
            ),
            Expanded(child: SingleChildScrollView(child: child)),
          ],
        ),
      ),
    );
  }
}

/* ------------ helpers ------------- */

String _dispTime(String hhmm) {
  if (hhmm.length != 4) return hhmm;
  final h = hhmm.substring(0, 2);
  final m = hhmm.substring(2, 4);
  return m == '00' ? '$h$m' : '$h:$m';
}

DateTime _toDate(DateTime d, String hhmm) {
  final h = int.tryParse(hhmm.substring(0, 2)) ?? 0;
  final m = int.tryParse(hhmm.substring(2)) ?? 0;
  return DateTime(d.year, d.month, d.day, h, m);
}

double _calcHours(String tin, String tout) {
  final now = DateTime.now();
  final a = _toDate(now, tin);
  var b = _toDate(now, tout);
  if (b.isBefore(a)) b = b.add(const Duration(days: 1));
  final mins = b.difference(a).inMinutes;
  return mins <= 0 ? 0 : mins / 60.0;
}

class _RowButton extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _RowButton({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: CupertinoColors.secondarySystemFill.resolveFrom(context),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(label, style: TextStyle(color: secondary)),
            const Spacer(),
            Text(value),
            const SizedBox(width: 6),
            const Icon(CupertinoIcons.chevron_right, size: 16),
          ],
        ),
      ),
    );
  }
}
