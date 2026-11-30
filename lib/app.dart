import 'package:material_ui/material_ui.dart';

import 'features/foods/foods_page.dart';
import 'features/log/log_page.dart';
import 'features/patterns/patterns_page.dart';
import 'features/timing/timing_page.dart';
import 'features/settings/settings_page.dart';
import 'l10n/strings.dart';

const kBrand = Color(0xFF7A3B8F);
const kAccent = Color(0xFFE9A23B);

class AcidRefluxDietApp extends StatefulWidget {
  const AcidRefluxDietApp({super.key, this.initialLocale});

  final Locale? initialLocale;

  @override
  State<AcidRefluxDietApp> createState() => _AcidRefluxDietAppState();
}

class _AcidRefluxDietAppState extends State<AcidRefluxDietApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale ?? const Locale('en');
    S.lang = _locale.languageCode;
  }

  void _cycleLanguage() {
    setState(() {
      final next = _locale.languageCode == 'ar' ? 'en' : 'ar';
      _locale = Locale(next);
      S.lang = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Acid Reflux Diet Tracker',
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kBrand,
          secondary: kAccent,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F4FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: kBrand,
          foregroundColor: Colors.white,
        ),
      ),
      home: HomeShell(onToggleLanguage: _cycleLanguage),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.onToggleLanguage});

  final VoidCallback onToggleLanguage;

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int _tab = 0;
  int _ver = 0; // bumps when the Patterns tab opens so it re-reads the log

  @override
  Widget build(BuildContext context) {
    final pages = [
      const FoodsPage(),
      const LogPage(),
      const PatternsPage(),
      const TimingPage(),
      SettingsPage(onToggleLanguage: widget.onToggleLanguage),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: [for (final p in pages) KeyedSubtree(key: ValueKey('${S.lang}-${p.runtimeType}-${p is PatternsPage ? _ver : 0}'), child: p)]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() {
          _tab = i;
          if (i == 2) _ver++;
        }),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.restaurant), label: S.t('tabFoods')),
          NavigationDestination(icon: const Icon(Icons.edit_note), label: S.t('tabLog')),
          NavigationDestination(icon: const Icon(Icons.insights), label: S.t('tabPatterns')),
          NavigationDestination(icon: const Icon(Icons.bedtime), label: S.t('tabTiming')),
          NavigationDestination(icon: const Icon(Icons.settings), label: S.t('tabMore')),
        ],
      ),
    );
  }
}
