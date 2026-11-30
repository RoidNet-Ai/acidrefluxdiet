import 'package:material_ui/material_ui.dart';

import '../../core/data.dart';
import '../../core/services/pro_service.dart';
import '../../core/store.dart';
import '../../l10n/strings.dart';
import '../paywall/paywall_page.dart';

class LogPage extends StatefulWidget {
  const LogPage({super.key});

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  List<LogEntry> _all = [];
  List<Food> _foods = [];
  bool _isPro = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final l = await LogStore.load();
    final f = await Data.foods();
    final pro = await ProService.isPro();
    if (!mounted) return;
    setState(() {
      _all = l;
      _foods = f;
      _isPro = pro;
      _loaded = true;
    });
  }

  String _label(LogEntry e) {
    final names = {for (final f in _foods) f.id: f.name};
    final parts = [for (final id in e.foods) names[id] ?? id, if (e.free.isNotEmpty) e.free];
    return parts.join(', ');
  }

  Future<void> _add() async {
    final picked = <String>{};
    final free = TextEditingController();
    var sev = 0;
    String? err;
    final e = await showDialog<LogEntry>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(S.t('logAdd')),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(S.t('logWhat')),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 2, children: [
                  for (final f in _foods)
                    FilterChip(
                      key: Key('pick_${f.id}'),
                      label: Text(f.name),
                      selected: picked.contains(f.id),
                      onSelected: (v) => setD(() => v ? picked.add(f.id) : picked.remove(f.id)),
                    ),
                ]),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('log_free'),
                  controller: free,
                  maxLength: 80,
                  decoration: InputDecoration(labelText: S.t('logFree'), border: const OutlineInputBorder()),
                ),
                Text(S.t('logSymptom')),
                const SizedBox(height: 6),
                Wrap(spacing: 6, children: [
                  for (var i = 0; i < 4; i++)
                    ChoiceChip(
                        key: Key('sev_$i'),
                        label: Text(S.t('sev$i')),
                        selected: sev == i,
                        onSelected: (_) => setD(() => sev = i)),
                ]),
                if (err != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(err!, style: TextStyle(color: Colors.red.shade700)),
                  ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(S.t('cancel'))),
            FilledButton(
              key: const Key('log_save'),
              onPressed: () {
                final v = LogStore.build(picked.toList(), free.text, sev, DateTime.now());
                if (v == null) {
                  setD(() => err = S.t('errLog'));
                } else {
                  Navigator.pop(ctx, v);
                }
              },
              child: Text(S.t('save')),
            ),
          ],
        ),
      ),
    );
    if (e == null) return;
    await LogStore.add(e);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final shown = LogStore.visible(_all, _isPro);
    final t = Theme.of(context).textTheme;
    final colors = [Colors.green.shade700, Colors.amber.shade800, Colors.orange.shade800, Colors.red.shade700];
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
          key: const Key('log_add'), onPressed: _add, icon: const Icon(Icons.add), label: Text(S.t('logAdd'))),
      appBar: AppBar(title: Text(S.t('logTitle')), actions: [
        if (_all.isNotEmpty)
          IconButton(
              tooltip: S.t('logClear'),
              icon: const Icon(Icons.delete_sweep),
              onPressed: () async {
                await LogStore.clear();
                _reload();
              }),
      ]),
      body: !_loaded
          ? const SizedBox.shrink()
          : ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 88), children: [
              if (_all.isEmpty)
                Padding(padding: const EdgeInsets.all(24), child: Text(S.t('logEmpty'), textAlign: TextAlign.center)),
              for (var i = 0; i < shown.length; i++)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: colors[shown[i].severity],
                        child: Text('${shown[i].severity}', style: const TextStyle(color: Colors.white))),
                    title: Text(_label(shown[i])),
                    subtitle: Text('${Data.fmt(shown[i].date)}  |  ${S.t('sev${shown[i].severity}')}'),
                    trailing: IconButton(
                        tooltip: S.t('logDelete'),
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await LogStore.removeAt(i);
                          _reload();
                        }),
                  ),
                ),
              if (!_isPro && _all.length > LogStore.freeLimit)
                ListTile(
                  leading: const Icon(Icons.workspace_premium),
                  title: Text(S.t('logFreeNote')),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PaywallPage())),
                ),
              Padding(padding: const EdgeInsets.all(8), child: Text(S.t('logNote'), style: t.bodySmall)),
            ]),
    );
  }
}
