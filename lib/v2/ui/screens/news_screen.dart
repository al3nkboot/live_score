import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/clock.dart';
import '../../core/scope.dart';
import '../../core/theme.dart';
import '../../data/api.dart';
import '../../data/models.dart';
import '../widgets/common.dart';

/// Headlines from the public 365scores /news/ endpoint (opens in browser).
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> with SingleTickerProviderStateMixin {
  late Future<List<NewsItem>> _f = ScoresApi.instance.news();
  late final TabController _tabs = TabController(length: 4, vsync: this);

  static const _transfers = [
    'transfer', 'signs', 'signed', 'signing', 'loan', 'deal', 'joins', 'joined', 'move to',
    'contract', 'bid', 'fee', 'unveil', 'release', 'swap', 'agree',
  ];
  static const _leagues = [
    'premier league', 'la liga', 'laliga', 'serie a', 'bundesliga', 'ligue 1', 'champions league',
    'europa league', 'world cup', 'copa', 'cup', 'league', 'derby', 'saudi', 'afc',
  ];

  static String ago(DateTime d) {
    final m = Clock.now().difference(d).inMinutes;
    if (m < 60) return '${m.clamp(1, 59)} minutes ago';
    if (m < 60 * 24) return '${m ~/ 60} hours ago';
    return '${m ~/ (60 * 24)} days ago';
  }

  void _reload() => setState(() => _f = ScoresApi.instance.news());

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  List<NewsItem> _filter(List<NewsItem> items, int tab, List<String> teams) {
    bool has(NewsItem n, List<String> words) {
      final t = n.title.toLowerCase();
      return words.any(t.contains);
    }

    switch (tab) {
      case 0:
        final mine = items.where((n) => has(n, teams)).toList();
        return mine.isEmpty ? items : mine;
      case 2:
        return items.where((n) => has(n, _transfers)).toList();
      case 3:
        return items.where((n) => has(n, _leagues)).toList();
      default:
        return items;
    }
  }

  @override
  Widget build(BuildContext context) {
    final teams = AppScope.of(context).teams.values.map((t) => t.name.toLowerCase()).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('News'),
        actions: [IconButton(onPressed: _reload, icon: const Icon(Icons.tune_rounded)), const SizedBox(width: 4)],
      ),
      body: Column(children: [
        TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelPadding: const EdgeInsets.symmetric(horizontal: 16),
          tabs: const [Tab(text: 'For you'), Tab(text: 'Latest'), Tab(text: 'Transfers'), Tab(text: 'Leagues')],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              for (var t = 0; t < 4; t++) _Feed(future: _f, onReload: _reload, filter: (items) => _filter(items, t, teams)),
            ],
          ),
        ),
      ]),
    );
  }
}

class _Feed extends StatelessWidget {
  final Future<List<NewsItem>> future;
  final VoidCallback onReload;
  final List<NewsItem> Function(List<NewsItem>) filter;
  const _Feed({required this.future, required this.onReload, required this.filter});

  @override
  Widget build(BuildContext context) {
    final s = Surfaces.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        onReload();
        await future;
      },
      child: Loader<List<NewsItem>>(
        future: future,
        onRetry: onReload,
        builder: (c, all) {
          final items = filter(all);
          if (items.isEmpty) {
            return ListView(children: const [EmptyNote('No stories in this tab right now', icon: Icons.article_outlined)]);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
            children: [
              Row(children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(color: AppPalette.accent, shape: BoxShape.circle),
                  child: const Icon(Icons.monitor_heart_rounded, size: 17, color: Colors.black),
                ),
                const SizedBox(width: 10),
                Text('Trending', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
              ]),
              const SizedBox(height: 12),
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 18),
                i == 0 ? _Hero(items[i]) : _Row(items[i]),
              ],
              const SizedBox(height: 18),
              Text('Headlines via 365scores', textAlign: TextAlign.center, style: TextStyle(color: s.secondary, fontSize: 12)),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final NewsItem n;
  const _Hero(this.n);
  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: () => launchUrl(Uri.parse(n.url), mode: LaunchMode.externalApplication),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(aspectRatio: 16 / 9, child: NewsImage(n)),
        ),
        const SizedBox(height: 12),
        Text(n.title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, height: 1.3, color: fg)),
        const SizedBox(height: 8),
        _Meta(n),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final NewsItem n;
  const _Row(this.n);
  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: () => launchUrl(Uri.parse(n.url), mode: LaunchMode.externalApplication),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.3, color: fg)),
            const SizedBox(height: 10),
            _Meta(n),
          ]),
        ),
        const SizedBox(width: 12),
        ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 104, height: 78, child: NewsImage(n))),
      ]),
    );
  }
}

class _Meta extends StatelessWidget {
  final NewsItem n;
  const _Meta(this.n);
  @override
  Widget build(BuildContext context) {
    final s = Surfaces.of(context);
    return Row(children: [
      Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(color: AppPalette.accent.withValues(alpha: .16), shape: BoxShape.circle),
        child: const Icon(Icons.bolt_rounded, size: 12, color: AppPalette.accent),
      ),
      const SizedBox(width: 7),
      Flexible(
        child: Text('${n.source.isEmpty ? '365scores' : n.source} · ${_NewsScreenState.ago(n.published)}',
            maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: s.secondary, fontSize: 12.5)),
      ),
    ]);
  }
}

/// Story photo with a soft placeholder; a flat grey box when it cannot load.
class NewsImage extends StatelessWidget {
  final NewsItem n;
  const NewsImage(this.n, {super.key});

  Widget _empty(BuildContext c) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF24303A), Color(0xFF141A1F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: const Center(child: Icon(Icons.sports_soccer_rounded, size: 28, color: Colors.white24)),
      );

  @override
  Widget build(BuildContext context) {
    if (n.image.isEmpty) return _empty(context);
    if (Logo.offline) {
      final b = Logo.testBytes?.call('news:${n.id}');
      return b == null ? _empty(context) : Image.memory(b, fit: BoxFit.cover);
    }
    return CachedNetworkImage(
      imageUrl: n.image,
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (c, _) => _empty(c),
      errorWidget: (c, _, _) => _empty(c),
    );
  }
}
