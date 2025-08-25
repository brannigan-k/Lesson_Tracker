import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../pages/lessons_page.dart';
import '../models/school.dart';
import '../providers/app_state.dart';
import '../ui/styles.dart';

class SchoolsPage extends StatefulWidget {
  const SchoolsPage({super.key});
  @override
  State<SchoolsPage> createState() => _SchoolsPageState();
}

class _SchoolsPageState extends State<SchoolsPage> {
  /* ------------ Add ------------ */
  Future<void> _showAddSchoolSheet() async {
    final nameCtrl = TextEditingController();
    final activityCtrl = TextEditingController();
    final rateCtrl = TextEditingController();

    await showCupertinoModalPopup(
      context: context,
      builder: (ctx) {
        final bg = CupertinoColors.systemGroupedBackground.resolveFrom(ctx);
        return SafeArea(
          top: false,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            // lift when keyboard shows
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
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
                    const Text('Add School',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: CupertinoColors.white)),
                    const SizedBox(height: 10),
                    CupertinoFormSection.insetGrouped(
                      backgroundColor: bg,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      children: [
                        CupertinoFormRow(
                          prefix: const Text('School:  '),
                          child: CupertinoTextField(
                            controller: nameCtrl,
                            placeholder: 'OEPS',
                            textCapitalization: TextCapitalization.words,
                            clearButtonMode: OverlayVisibilityMode.editing,
                            autofillHints: const [AutofillHints.organizationName],
                          ),
                        ),
                        CupertinoFormRow(
                          prefix: const Text('Activity: '),
                          child: CupertinoTextField(
                            controller: activityCtrl,
                            placeholder: 'CCA',
                            textCapitalization: TextCapitalization.words,
                            clearButtonMode: OverlayVisibilityMode.editing,
                          ),
                        ),
                        CupertinoFormRow(
                          prefix: const Text('Rate:      '),
                          child: CupertinoTextField(
                            controller: rateCtrl,
                            placeholder: '60',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            clearButtonMode: OverlayVisibilityMode.editing,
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
                                final app = context.read<AppState>();
                                final rate = double.tryParse(rateCtrl.text.trim()) ?? 0;
                                final school = School(
                                  id: const Uuid().v4(),
                                  name: nameCtrl.text.trim(),
                                  activity: activityCtrl.text.trim(),
                                  hourlyRate: rate,
                                );
                                app.addSchool(school);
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

  /* ------------ Edit ------------ */
  Future<void> _showEditSchoolSheet(School school) async {
    final nameCtrl = TextEditingController(text: school.name);
    final activityCtrl = TextEditingController(text: school.activity);
    final rateCtrl = TextEditingController(text: school.hourlyRate.toStringAsFixed(2));

    await showCupertinoModalPopup(
      context: context,
      builder: (ctx) {
        final bg = CupertinoColors.systemGroupedBackground.resolveFrom(ctx);
        return SafeArea(
          top: false,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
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
                    const Text('Edit School',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: CupertinoColors.white)),
                    const SizedBox(height: 10),
                    CupertinoFormSection.insetGrouped(
                      backgroundColor: bg,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      children: [
                        CupertinoFormRow(
                          prefix: const Text('School:  '),
                          child: CupertinoTextField(
                            controller: nameCtrl,
                            placeholder: 'OEPS',
                            textCapitalization: TextCapitalization.words,
                            clearButtonMode: OverlayVisibilityMode.editing,
                          ),
                        ),
                        CupertinoFormRow(
                          prefix: const Text('Activity: '),
                          child: CupertinoTextField(
                            controller: activityCtrl,
                            placeholder: 'CCA',
                            textCapitalization: TextCapitalization.words,
                            clearButtonMode: OverlayVisibilityMode.editing,
                          ),
                        ),
                        CupertinoFormRow(
                          prefix: const Text('Rate:      '),
                          child: CupertinoTextField(
                            controller: rateCtrl,
                            placeholder: '60',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            clearButtonMode: OverlayVisibilityMode.editing,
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
                                final app = context.read<AppState>();
                                final updated = School(
                                  id: school.id,
                                  name: nameCtrl.text.trim(),
                                  activity: activityCtrl.text.trim(),
                                  hourlyRate: double.tryParse(rateCtrl.text.trim()) ?? 0,
                                );
                                // AppState should update and call notifyListeners()
                                app.updateSchool(updated);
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

  /* ------------ Card menu (Edit/Delete) ------------ */
  Future<void> _showSchoolMenu(BuildContext context, School school) async {
    await showCupertinoModalPopup(
      context: context,
      builder: (sheetCtx) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.of(sheetCtx).pop(); // close the sheet
              await _showEditSchoolSheet(school);
            },
            child: const Text('Edit'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              // 1) Close the sheet first (prevents “frozen” screen)
              Navigator.of(sheetCtx).pop();

              // 2) Confirm on root navigator
              final confirmed = await showCupertinoDialog<bool>(
                context: context,
                useRootNavigator: true,
                barrierDismissible: true,
                builder: (dlgCtx) => CupertinoAlertDialog(
                  title: const Text('Delete School?'),
                  content: const Text(
                    'This will remove the school and its lessons. '
                        'This action cannot be undone.',
                  ),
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
              ).then((v) => v ?? false);

              // 3) Delete after dialog is gone
              if (confirmed) {
                context.read<AppState>().deleteSchool(school.id);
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

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final schools = app.schools;

    return CupertinoPageScaffold(
      backgroundColor: kPageBg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          CupertinoSliverNavigationBar(
            // Keep the "+" where you wanted it, aligned with right card edge
            largeTitle: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  const Text('Jobs'),
                  const Spacer(),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minSize: 36,
                    onPressed: _showAddSchoolSheet,
                    child: const Icon(CupertinoIcons.plus_circle_fill, size: 26),
                  ),
                ],
              ),
            ),
            border: null,
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList.separated(
              itemCount: schools.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _SchoolCard(
                school: schools[i],
                // ✅ pass context + school
                onMenu: () => _showSchoolMenu(context, schools[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ------------ Card ------------ */

class _SchoolCard extends StatelessWidget {
  final School school;
  final VoidCallback onMenu;
  const _SchoolCard({required this.school, required this.onMenu});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        CupertinoPageRoute(builder: (_) => LessonsPage(school: school)),
      ),
      child: Container(
        decoration: kCardDecoration(context),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const Icon(CupertinoIcons.briefcase_fill,
                size: 24, color: CupertinoColors.activeBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(school.name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    '${school.activity} • \$${school.hourlyRate.toStringAsFixed(2)}/hr',
                    style: kSecondaryTextStyle(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            CupertinoButton(
              padding: EdgeInsets.zero,
              minSize: 32,
              onPressed: onMenu,
              child: const Icon(CupertinoIcons.ellipsis_vertical, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
