import 'package:material_ui/material_ui.dart';

import '../../core/data.dart';
import '../../core/store.dart';
import '../../l10n/strings.dart';

class PatternsPage extends StatefulWidget {
  const PatternsPage({super.key});

  @override
  State<PatternsPage> createState() => _PatternsPageState();
}

class _PatternsPageState extends State<PatternsPage> {
  List<LogEntry> _log = [];
  List<Food> _foods = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final l = await LogStore.load();
    final f = await Data.foods();
    if (mounted) {
      setState(() {
        _log = l;
        _foods = f;
      });
    }
  }

  Widget _row(String label, Stat s) => Card(
        child: ListTile(
          title: Text(label),
          subtitle: LinearProgressIndicator(value: s.rate, minHeight: 6),
          trailing: Text('${s.withSymptoms}/${s.total}', textDirection: TextDirection.ltr),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cats = Patterns.byCat(_log, _foods);
    final foods = Patterns.byFood(_log);
    final names = {for (final f in _foods) f.id: f.name};
    return Scaffold(
      appBar: AppBar(title: Text(S.t('patTitle'))),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Text(S.t('patIntro'), style: t.bodySmall),
        const SizedBox(height: 8),
        Text('${S.t('patTotal')}: ${_log.length}', key: const Key('pat_total'), style: t.titleSmall),
        if (cats.isEmpty && foods.isEmpty)
          Padding(padding: const EdgeInsets.all(24), child: Text(S.t('patEmpty'), textAlign: TextAlign.center)),
        if (cats.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.only(top: 12, bottom: 4), child: Text(S.t('patGroups'), style: t.titleMedium)),
          for (final s in cats) _row(S.t('cat_${s.key}'), s),
        ],
        if (foods.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.only(top: 12, bottom: 4), child: Text(S.t('patFoods'), style: t.titleMedium)),
          for (final s in foods) _row(names[s.key] ?? s.key, s),
        ],
        Padding(padding: const EdgeInsets.all(8), child: Text(S.t('medicalNote'), style: t.bodySmall)),
      ]),
    );
  }
}
