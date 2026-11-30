import 'package:material_ui/material_ui.dart';

import '../../core/data.dart';
import '../../l10n/strings.dart';

class FoodsPage extends StatefulWidget {
  const FoodsPage({super.key});

  @override
  State<FoodsPage> createState() => _FoodsPageState();
}

class _FoodsPageState extends State<FoodsPage> {
  List<Food> _all = [];
  String? _cat;

  @override
  void initState() {
    super.initState();
    Data.foods().then((v) {
      if (mounted) setState(() => _all = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final f in _all)
        if (_cat == null || f.cats.contains(_cat)) f
    ];
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(S.t('foodsTitle'))),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Text(S.t('foodsIntro'), style: t.bodySmall),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 4, children: [
          ChoiceChip(
              key: const Key('cat_all'),
              label: Text(S.t('all')),
              selected: _cat == null,
              onSelected: (_) => setState(() => _cat = null)),
          for (final c in kCats)
            ChoiceChip(
                key: Key('cat_$c'),
                label: Text(S.t('cat_$c')),
                selected: _cat == c,
                onSelected: (_) => setState(() => _cat = c)),
        ]),
        const SizedBox(height: 8),
        for (final f in shown)
          Card(
            child: ListTile(
              key: Key('food_${f.id}'),
              title: Text(f.name),
              subtitle: Text([for (final c in f.cats) S.t('cat_$c')].join(' | ')),
            ),
          ),
        Padding(padding: const EdgeInsets.all(8), child: Text(S.t('foodNote'), style: t.bodySmall)),
        Padding(padding: const EdgeInsets.all(8), child: Text(S.t('medicalNote'), style: t.bodySmall)),
      ]),
    );
  }
}
