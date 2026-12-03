import 'package:flutter/material.dart';

import '../../core/scope.dart';
import '../../data/api.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../widgets/common.dart';
import '../widgets/search_picker.dart';
import 'league_screen.dart';

/// Searchable league list, with followed competitions on top.
class LeaguesScreen extends StatefulWidget {
  const LeaguesScreen({super.key});
  @override
  State<LeaguesScreen> createState() => _LeaguesScreenState();
}

class _LeaguesScreenState extends State<LeaguesScreen> {
  late Future<List<League>> _f = ScoresApi.instance.popularLeagues();
  final _c = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final s = Surfaces.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Leagues')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: TextField(
            controller: _c,
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Find leagues',
              prefixIcon: const Icon(Icons.search, size: 22),
              filled: true,
              fillColor: s.chip,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: Loader<List<League>>(
            future: _f,
            onRetry: () => setState(() => _f = ScoresApi.instance.popularLeagues()),
            builder: (c, all) {
              final top = all.take(60).where((l) => !store.isLeague(l.id) && (_q.isEmpty || l.name.toLowerCase().contains(_q))).toList();
              final mine = store.leagues.values.where((l) => _q.isEmpty || l.name.toLowerCase().contains(_q)).toList();
              Widget row(League l) => InkWell(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LeagueScreen(league: l))),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 4, 8, 4),
                      child: Row(children: [
                        SizedBox(width: 30, height: 30, child: Center(child: Logo.league(l.id, l.name, size: 24))),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(l.name,
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500)),
                        ),
                        StarButton(on: store.isLeague(l.id), onTap: () => store.toggleLeague(l), size: 20),
                        Icon(Icons.chevron_right_rounded, size: 20, color: s.secondary),
                      ]),
                    ),
                  );
              return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
                if (mine.isNotEmpty)
                  SectionCard(
                    header: _Head('Following', trailing: TextButton(onPressed: () => showSearchPicker(context), child: const Text('Edit'))),
                    children: [for (final l in mine) row(l)],
                  ),
                SectionCard(
                  header: _Head('Popular', trailing: IconButton(onPressed: () => showSearchPicker(context), icon: const Icon(Icons.add, size: 20))),
                  children: [
                    if (top.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('No league matches that name')),
                    for (final l in top) row(l),
                  ],
                ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

/// Card header: title on the start side, an action on the end side.
class _Head extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const _Head(this.title, {this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 6, 2),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          if (trailing != null) trailing!,
        ]),
      );
}
