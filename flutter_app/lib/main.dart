import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_controller.dart';
import 'core/storage.dart';
import 'core/widgets.dart';
import 'features/history/history_page.dart';
import 'features/insights/insights_page.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/setup_page.dart';
import 'features/settings/settings_page.dart';
import 'l10n/l10n.dart';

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
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final locale = Locale(controller.state.settings.languageCode);
      return MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: gimyTheme(locale),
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
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 6),
                    child: Text(
                      context.l10n.creatorCredit,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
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
        home: Builder(
          builder: (context) {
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
                                child: Text(context.l10n.retry),
                              ),
                            ],
                          ),
                        ),
                ),
              );
            }
            return controller.state.workouts.isEmpty
                ? SetupPage(controller: controller)
                : GimyShell(controller: controller);
          },
        ),
      );
    },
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
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: context.l10n.home,
        ),
        NavigationDestination(
          icon: const Icon(Icons.history_rounded),
          label: context.l10n.history,
        ),
        NavigationDestination(
          icon: const Icon(Icons.insights_outlined),
          selectedIcon: const Icon(Icons.insights_rounded),
          label: context.l10n.insights,
        ),
        NavigationDestination(
          icon: const Icon(Icons.tune_rounded),
          label: context.l10n.settings,
        ),
      ],
    ),
  );
}
