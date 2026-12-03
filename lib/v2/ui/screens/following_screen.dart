import 'package:flutter/material.dart';

import '../../core/prefs.dart';
import '../../core/scope.dart';
import '../../data/api.dart';
import '../../data/models.dart';
import '../widgets/common.dart';
import '../widgets/search_picker.dart';
import 'team_screen.dart';

/// Followed teams as colour cards with their next fixture, players as a tab.
class FollowingScreen extends StatefulWidget {
  const FollowingScreen({super.key});
  @override
  State<FollowingScreen> createState() => _FollowingScreenState();
}

class _FollowingScreenState extends State<FollowingScreen> with SingleTickerProviderStateMixin {
  late Future<List<Game>> _f;
  Set<int> _loadedFor = {};
  late final TabController _tabs = TabController(length: 2, vsync: this);

  Future<List<Game>> _load(Set<int> teams) async {
    final out = <int, Game>{};
    for (final id in teams.take(12)) {
      try {
        for (final g in (await ScoresApi.instance.teamFixtures(id)).games.where((g) => !g.isEnded).take(1)) {
          out[g.id] = g;
        }
      } catch (_) {}
    }
    return out.values.toList()..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _pick() => showSearchPicker(context);

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final ids = store.teams.keys.toSet();
    if (ids.length != _loadedFor.length || !ids.containsAll(_loadedFor)) {
      _loadedFor = ids;
      _f = _load(ids);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Following'),
        actions: [
          TextButton(onPressed: _pick, child: const Text('Edit', style: TextStyle(fontWeight: FontWeight.w600))),
          IconButton(onPressed: _pick, icon: const Icon(Icons.add_circle_outline_rounded)),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(children: [
        TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelPadding: const EdgeInsets.symmetric(horizontal: 18),
          tabs: const [Tab(text: 'Teams'), Tab(text: 'Players')],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _teams(store),
              const _Players(),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _teams(FavoritesStore store) {
    final s = store.teams.values.toList();
    if (s.isEmpty) {
      return ListView(children: [
        const EmptyNote('Follow teams to see their next match here', icon: Icons.star_outline_rounded),
        Center(child: FilledButton.icon(onPressed: _pick, icon: const Icon(Icons.search), label: const Text('Find teams'))),
      ]);
    }
    return Loader<List<Game>>(
      future: _f,
      builder: (c, games) {
        final next = <int, Game>{};
        for (final g in games) {
          next.putIfAbsent(g.home.id, () => g);
          next.putIfAbsent(g.away.id, () => g);
        }
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: .93,
          ),
          itemCount: s.length,
          itemBuilder: (c, i) => _TeamCard(team: s[i], next: next[s[i].id]),
        );
      },
    );
  }
}

class _TeamCard extends StatelessWidget {
  final Team team;
  final Game? next;
  const _TeamCard({required this.team, this.next});

  @override
  Widget build(BuildContext context) {
    final tint = teamTint(team);
    final fg = onTeamTint(tint);
    final g = next;
    final atHome = g != null && g.home.id == team.id;
    final opponent = g == null ? '' : (atHome ? g.away : g.home).name;
    return Material(
      color: tint,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TeamScreen(team: team))),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Logo.team(team, size: 38),
            const SizedBox(height: 12),
            Text(team.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: fg, fontSize: 18.5, fontWeight: FontWeight.w700, height: 1.15)),
            const Spacer(),
            if (g == null)
              Text('No upcoming match', style: TextStyle(color: fg.withValues(alpha: .75), fontSize: 12.5))
            else ...[
              Row(children: [
                Icon(atHome ? Icons.flight_land_rounded : Icons.flight_takeoff_rounded, size: 15, color: fg.withValues(alpha: .9)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(opponent,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: 13.5, fontWeight: FontWeight.w500)),
                ),
              ]),
              const SizedBox(height: 3),
              Text(matchDayTime(g.startTime), style: TextStyle(color: fg.withValues(alpha: .85), fontSize: 12.5)),
            ],
          ]),
        ),
      ),
    );
  }
}

class _Players extends StatelessWidget {
  const _Players();
  @override
  Widget build(BuildContext context) => ListView(children: const [
        EmptyNote(
          'Following players is not in this build yet — teams and leagues only.',
          icon: Icons.person_outline_rounded,
        ),
      ]);
}
