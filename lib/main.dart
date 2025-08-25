import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'ui/styles.dart';
import 'providers/app_state.dart';
import 'pages/schools_page.dart';
import 'pages/earnings_page.dart';
import 'pages/export_page.dart';

void main() => runApp(const AlunanApp());

class AlunanApp extends StatelessWidget {
  const AlunanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..loadFromDisk(),
      child: const CupertinoApp(
        debugShowCheckedModeBanner: false,
        theme: CupertinoThemeData(
          brightness: Brightness.dark,
          primaryColor: CupertinoColors.systemBlue,
          barBackgroundColor: CupertinoColors.black,
        ),
        home: HomeScaffold(),
      ),
    );
  }
}

class HomeScaffold extends StatelessWidget {
  const HomeScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        // IG-style: icons only, no labels, no border
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.briefcase_fill,
                color: CupertinoColors.activeBlue),
            label: '', // required, keep empty to hide
          ),
          BottomNavigationBarItem(
            // icon: Icon(CupertinoIcons.money_dollar_circle),
            icon: Icon(CupertinoIcons.money_dollar_circle,
                color: CupertinoColors.activeGreen),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.doc_richtext,
                color: CupertinoColors.activeOrange),
            label: '',
          ),
        ],
        backgroundColor: CupertinoColors.black,
        activeColor: CupertinoColors.systemBlue,
        inactiveColor: CupertinoColors.systemGrey3,
        border: null, // remove the top hairline like Instagram
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return CupertinoTabView(builder: (_) => const SchoolsPage());
          case 1:
            return CupertinoTabView(builder: (_) => const EarningsPage());
          default:
            return CupertinoTabView(builder: (_) => const ExportPage());
        }
      },

    );
  }
}
