import 'package:material_ui/material_ui.dart';

import '../../core/data.dart';
import '../../core/store.dart';
import '../../l10n/strings.dart';

class TimingPage extends StatefulWidget {
  const TimingPage({super.key});

  @override
  State<TimingPage> createState() => _TimingPageState();
}

class _TimingPageState extends State<TimingPage> {
  int _last = 19 * 60 + 30; // 19:30
  int _bed = 23 * 60;

  Future<int?> _pick(int current) async {
    final r = await showTimePicker(context: context, initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60));
    return r == null ? null : r.hour * 60 + r.minute;
  }

  Widget _card(String title, String setKey, int value, String resultLabel, String resultKey, String result, ValueChanged<int> set) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: t.titleSmall),
          Row(children: [
            Text(Data.fmtTime(value), key: Key('${setKey}_val'), style: t.headlineSmall, textDirection: TextDirection.ltr),
            const SizedBox(width: 12),
            OutlinedButton(
                key: Key(setKey),
                onPressed: () async {
                  final v = await _pick(value);
                  if (v != null) set(v);
                },
                child: Text(S.t('timeSet'))),
          ]),
          const Divider(),
          Text(resultLabel, style: t.bodySmall),
          Text(result, key: Key(resultKey), style: t.headlineSmall, textDirection: TextDirection.ltr),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final e = Timing.earliestLieDown(_last);
    final l = Timing.latestLastMeal(_bed);
    return Scaffold(
      appBar: AppBar(title: Text(S.t('timeTitle'))),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Text(S.t('timeIntro')),
        const SizedBox(height: 8),
        _card(S.t('timeLast'), 'last_set', _last, S.t('timeEarliest'), 'earliest',
            Data.fmtTime(e.$1) + (e.$2 ? '  (${S.t('timeNextDay')})' : ''), (v) => setState(() => _last = v)),
        _card(S.t('timeBed'), 'bed_set', _bed, S.t('timeLatest'), 'latest', Data.fmtTime(l.$1), (v) => setState(() => _bed = v)),
        Padding(padding: const EdgeInsets.all(8), child: Text(S.t('timeNote'), style: t.bodySmall)),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(S.t('bedTitle'), style: t.titleSmall),
              const SizedBox(height: 4),
              Text(S.t('bedBody')),
            ]),
          ),
        ),
        Padding(padding: const EdgeInsets.all(8), child: Text(S.t('medicalNote'), style: t.bodySmall)),
      ]),
    );
  }
}
