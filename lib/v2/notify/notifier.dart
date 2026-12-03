import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../core/prefs.dart';
import '../data/api.dart';
import '../data/models.dart';
import 'diff.dart';

const _task = 'livescore.poll';
const _kSnap = 'v2.notif.snapshots';
final _plugin = FlutterLocalNotificationsPlugin();

/// Background entry point for WorkManager (runs in a separate isolate).
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, input) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Notifier.initPlugin();
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      await Notifier.poll(FavoritesStore(prefs), prefs);
    } catch (e) {
      debugPrint('poll failed: $e');
    }
    return true;
  });
}

/// On-device polling notifications (no push backend).
class Notifier {
  static Timer? _fg;
  static int _tick = 0;

  static Future<void> initPlugin() async {
    await _plugin.initialize(settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/launcher_icon')));
  }

  static Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await initPlugin();
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(_task, _task,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep);
  }

  static Future<bool> requestPermission() async {
    final a = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await a?.requestNotificationsPermission() ?? false;
  }

  /// While the app is open, poll every 60s if a followed match is live/near.
  static void startForeground(FavoritesStore store) {
    _fg?.cancel();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    _fg = Timer.periodic(const Duration(seconds: 60), (_) => poll(store, store.prefs, onlyIfLive: true));
  }

  static void stopForeground() => _fg?.cancel();

  static Future<void> poll(FavoritesStore store, SharedPreferences prefs, {bool onlyIfLive = false}) async {
    if (store.teams.isEmpty && store.matches.isEmpty) return;
    final snaps = decodeSnapshots(prefs.getString(_kSnap));
    // Foreground: poll every minute while something is live, otherwise every 5 minutes.
    if (onlyIfLive && !snaps.values.any((s) => s.statusGroup == 3) && (_tick++ % 5 != 0)) return;
    ScoresApi.instance.langId = store.dataLang == 'ar' ? 27 : 1;
    final now = DateTime.now();
    final games = <Game>[];
    for (final d in [now.subtract(const Duration(hours: 6)), now]) {
      try {
        games.addAll((await ScoresApi.instance.gamesOn(d)).games);
      } catch (_) {}
    }
    final r = pollStep(snaps, games, store.wantsNotifs, store.notifTypes, lang: store.dataLang);
    for (final a in r.alerts) {
      await _show(a);
    }
    await prefs.setString(_kSnap, jsonEncode(r.next.map((e) => e.toJson()).toList()));
  }

  static Map<int, GameSnapshot> decodeSnapshots(String? raw) => {
        if (raw != null)
          for (final e in (jsonDecode(raw) as List)) ...{
            for (final s in [GameSnapshot.fromJson(Map<String, dynamic>.from(e))]) s.id: s
          }
      };

  /// Pure core of [poll]: alerts to show and the snapshots to persist. Unit tested.
  static ({List<MatchAlert> alerts, List<GameSnapshot> next}) pollStep(
      Map<int, GameSnapshot> snaps, Iterable<Game> games, bool Function(Game) wants, Iterable<String> types, {String lang = 'en'}) {
    final mine = {for (final g in games.where(wants)) g.id: g};
    final alerts = <MatchAlert>[];
    final next = <GameSnapshot>[];
    for (final g in mine.values) {
      alerts.addAll(diffGame(snaps[g.id], g, lang: lang).where((a) => types.contains(a.key)));
      next.add(GameSnapshot.of(g));
    }
    return (alerts: alerts, next: next);
  }

  static Future<void> _show(MatchAlert a) => _plugin.show(
        id: a.game.id * 10 + a.kind.index,
        title: a.title,
        body: a.body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('match_events', 'Match events',
              channelDescription: 'Goals, kick-off, half-time, full-time and red cards', importance: Importance.high, priority: Priority.high),
        ),
      );
}
