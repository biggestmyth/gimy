import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/app_controller.dart';
import 'core/storage.dart';
import 'core/widgets.dart';
import 'features/history/history_page.dart';
import 'features/insights/insights_page.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/setup_page.dart';
import 'features/settings/settings_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final controller = GimyController(SqliteGimyRepository());
  runApp(GimyApp(controller: controller));
  await controller.load();
}

class GimyApp extends StatelessWidget {
  const GimyApp({super.key, required this.controller});
  final GimyController controller;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Gimy',
    debugShowCheckedModeBanner: false,
    theme: gimyTheme(),
    locale: Locale(controller.state.settings.languageCode),
    builder: (context, child) {
      if (MediaQuery.viewInsetsOf(context).bottom > 0) {
        return child ?? const SizedBox.shrink();
      }
      return ColoredBox(
        color: canvas,
        child: Column(
          children: [
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
            const SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 4, 12, 6),
                child: Text(
                  'A.H and M.S',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1,
                    color: subdued,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
    home: AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        if (!controller.loaded) {
          return Scaffold(
            body: Center(
              child: controller.error == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(controller.error!),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: controller.load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
            ),
          );
        }
        return Directionality(
          textDirection: controller.state.settings.languageCode == 'fa'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: controller.state.workouts.isEmpty
              ? SetupPage(controller: controller)
              : GimyShell(controller: controller),
        );
      },
    ),
  );
}

class GimyShell extends StatefulWidget {
  const GimyShell({super.key, required this.controller});
  final GimyController controller;
  @override
  State<GimyShell> createState() => _GimyShellState();
}

class _GimyShellState extends State<GimyShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: switch (tab) {
        1 => HistoryPage(sessions: widget.controller.state.history),
        2 => InsightsPage(sessions: widget.controller.state.history),
        3 => SettingsPage(controller: widget.controller),
        _ => HomePage(controller: widget.controller),
      },
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (value) => setState(() => tab = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.history_rounded),
          label: 'History',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights_rounded),
          label: 'Insights',
        ),
        NavigationDestination(
          icon: Icon(Icons.tune_rounded),
          label: 'Settings',
        ),
      ],
    ),
  );
}
