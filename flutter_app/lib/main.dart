import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_controller.dart';
import 'core/coach_mark_tour.dart';
import 'core/design_system.dart';
import 'core/localization.dart';
import 'core/rest_alerts.dart';
import 'core/storage.dart';
import 'core/widgets.dart';
import 'features/history/history_page.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/language_picker_page.dart';
import 'features/onboarding/setup_page.dart';
import 'features/settings/settings_page.dart';
import 'features/stats/stats_page.dart';
import 'features/workout_session/session_page.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final navigatorKey = GlobalKey<NavigatorState>();
  final routeObserver = _ActiveSessionRouteObserver();
  final alerts = LocalRestAlertService();
  final controller = GimyController(SqliteGimyRepository(), restAlerts: alerts);
  void openActiveSession(String? restId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = navigatorKey.currentState;
      if (restId == null ||
          navigator == null ||
          controller.state.draft == null ||
          controller.state.draft!.restId != restId ||
          routeObserver.activeSessionVisible) {
        return;
      }
      navigator.push(
        GimyPageRoute<void>(
          settings: const RouteSettings(name: activeSessionRouteName),
          builder: (_) => SessionPage(controller: controller),
        ),
      );
    });
  }

  try {
    await alerts.initialize(onOpenActiveSession: openActiveSession);
  } catch (_) {
    // The in-app timer remains fully usable if notifications are unavailable.
  }
  runApp(
    GimyApp(
      controller: controller,
      navigatorKey: navigatorKey,
      navigatorObservers: [routeObserver],
    ),
  );
  await controller.load();
  alerts.handlePendingLaunch();
}

class GimyApp extends StatelessWidget {
  const GimyApp({
    super.key,
    required this.controller,
    this.navigatorKey,
    this.navigatorObservers = const [],
  });
  final GimyController controller;
  final GlobalKey<NavigatorState>? navigatorKey;
  final List<NavigatorObserver> navigatorObservers;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final locale = Locale(controller.state.settings.languageCode);
      return MaterialApp(
        navigatorKey: navigatorKey,
        navigatorObservers: navigatorObservers,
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
        theme: gimyTheme(locale, Brightness.light),
        darkTheme: gimyTheme(locale, Brightness.dark),
        themeMode: ThemeMode.system,
        builder: (context, child) {
          if (MediaQuery.viewInsetsOf(context).bottom > 0) {
            return GimyBackground(child: child ?? const SizedBox.shrink());
          }
          return GimyBackground(
            child: Column(
              children: [
                Expanded(child: child ?? const SizedBox.shrink()),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 6),
                    child: Text(
                      context.l10n.creatorCredit,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: context.tokens.muted,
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
            if (!controller.state.settings.hasChosenLanguage) {
              return LanguagePickerPage(controller: controller);
            }
            return controller.state.programs.every(
                  (program) => program.workouts.isEmpty,
                )
                ? SetupPage(controller: controller)
                : GimyShell(controller: controller);
          },
        ),
      );
    },
  );
}

class _ActiveSessionRouteObserver extends NavigatorObserver {
  bool activeSessionVisible = false;

  void _setCurrent(Route<dynamic>? route) {
    activeSessionVisible = route?.settings.name == activeSessionRouteName;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _setCurrent(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _setCurrent(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _setCurrent(newRoute);
  }
}

class GimyShell extends StatefulWidget {
  const GimyShell({super.key, required this.controller});
  final GimyController controller;
  @override
  State<GimyShell> createState() => _GimyShellState();
}

class _GimyShellState extends State<GimyShell> {
  int tab = 0;
  final homeTargets = HomeTourTargets();
  final historyTarget = GlobalKey();
  final statsTarget = GlobalKey();
  final settingsTarget = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CoachMarkTour(
      enabled: tab == 0 && !widget.controller.state.settings.hasSeenHomeTour,
      steps: [
        CoachMarkStep(
          targetKey: homeTargets.nextWorkout,
          title: l10n.homeTourNextTitle,
          body: l10n.homeTourNextBody,
        ),
        CoachMarkStep(
          targetKey: homeTargets.startWorkout,
          title: l10n.homeTourStartTitle,
          body: l10n.homeTourStartBody,
        ),
        CoachMarkStep(
          targetKey: homeTargets.skipWorkout,
          title: l10n.homeTourSkipTitle,
          body: l10n.homeTourSkipBody,
        ),
        CoachMarkStep(
          targetKey: homeTargets.chooseWorkout,
          title: l10n.homeTourChooseTitle,
          body: l10n.homeTourChooseBody,
        ),
        CoachMarkStep(
          targetKey: historyTarget,
          title: l10n.homeTourHistoryTitle,
          body: l10n.homeTourHistoryBody,
        ),
        CoachMarkStep(
          targetKey: statsTarget,
          title: l10n.homeTourStatsTitle,
          body: l10n.homeTourStatsBody,
        ),
        CoachMarkStep(
          targetKey: settingsTarget,
          title: l10n.homeTourSettingsTitle,
          body: l10n.homeTourSettingsBody,
        ),
      ],
      nextLabel: l10n.next,
      backLabel: l10n.back,
      skipLabel: l10n.skipTutorial,
      doneLabel: l10n.done,
      stepLabel: (current, total) => l10n.tutorialStep(
        context.numbers.integer(current),
        context.numbers.integer(total),
      ),
      onFinished: () async {
        await widget.controller.completeHomeTour();
      },
      child: Scaffold(
        body: SafeArea(
          child: switch (tab) {
            1 => HistoryPage(controller: widget.controller),
            2 => StatsPage(sessions: widget.controller.state.history),
            3 => SettingsPage(controller: widget.controller),
            _ => HomePage(
              controller: widget.controller,
              tourTargets: homeTargets,
            ),
          },
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: GlassSurface(
            strong: true,
            radius: GimyRadius.modal,
            child: NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (value) => setState(() => tab = value),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: l10n.home,
                ),
                NavigationDestination(
                  key: historyTarget,
                  icon: const Icon(Icons.history_rounded),
                  label: l10n.history,
                ),
                NavigationDestination(
                  key: statsTarget,
                  icon: const Icon(Icons.insights_outlined),
                  selectedIcon: const Icon(Icons.insights_rounded),
                  label: l10n.stats,
                ),
                NavigationDestination(
                  key: settingsTarget,
                  icon: const Icon(Icons.tune_rounded),
                  label: l10n.settings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
