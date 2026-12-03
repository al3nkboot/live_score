import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_score/v2/app.dart';
import 'package:live_score/v2/core/clock.dart';
import 'package:live_score/v2/core/prefs.dart';
import 'package:live_score/v2/core/scope.dart';
import 'package:live_score/v2/core/theme.dart';
import 'package:live_score/v2/data/api.dart';
import 'package:live_score/v2/data/models.dart';
import 'package:live_score/v2/ui/widgets/common.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

/// Guards the dense rows against a large system font scale: a RenderFlex
/// overflow here fails the test, and a name column too narrow to hold a single
/// word would make Flutter break the word in half (the reported bug).
void main() {
  late FavoritesStore store;
  setUpAll(() async {
    await loadFonts();
    Logo.offline = true;
    Logo.testBytes = fixtureImage;
    ScoresApi.instance = fixtureApi();
    Clock.now = () => DateTime(2026, 10, 12, 13, 23, 5);
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = FavoritesStore(await SharedPreferences.getInstance());
  });

  Game game(String home, String away) => Game(
      id: 1, competitionId: 7, competitionName: 'PL', startTime: DateTime(2026, 12, 3, 20),
      statusGroup: 4, statusText: 'Ended', shortStatus: 'FT', gameTime: 90, gameTimeDisplay: "90'",
      home: Team(id: 1, name: home, score: 2), away: Team(id: 2, name: away, score: 1));

  Future<void> pump(WidgetTester t, Widget child, double scale) async {
    t.view.physicalSize = const Size(1080, 2392);
    t.view.devicePixelRatio = 2.625;
    t.view.padding = const FakeViewPadding(top: 140, bottom: 50);
    t.view.viewPadding = const FakeViewPadding(top: 140, bottom: 50);
    addTearDown(t.view.reset);
    await t.pumpWidget(AppScope(
      store: store,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.dark),
        builder: (c, jelly) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: jelly!),
        home: child,
      ),
    ));
    await t.pump(const Duration(milliseconds: 200));
  }

  for (final scale in [1.0, 1.15, 1.3, 1.5]) {
    testWidgets('match rows hold at text scale $scale', (t) async {
      await pump(
        t,
        Scaffold(
          body: ListView(children: [
            for (final p in [
              ['Newcastle Utd', 'Man Utd'],
              ['AFC Bournemouth', 'Brighton'],
              ['FC Barcelona', 'Atletico Madrid'],
              ['Nottingham Forest', 'Crystal Palace'],
              ['Borussia Dortmund', 'Bayer Leverkusen'],
            ])
              MatchTile(game(p[0], p[1])),
          ]),
        ),
        scale,
      );
      expect(t.takeException(), isNull);
    });

    testWidgets('home header holds at text scale $scale', (t) async {
      await pump(t, const HomeShell(), scale);
      expect(t.takeException(), isNull);
    });
  }

  test('compact name drops a bare club prefix instead of truncating', () {
    expect(const Team(id: 1, name: 'FC Barcelona').compact, 'Barcelona');
    expect(const Team(id: 1, name: 'AFC Bournemouth').compact, 'Bournemouth');
    expect(const Team(id: 1, name: 'Al Nassr FC').compact, 'Al Nassr');
    expect(const Team(id: 1, name: 'Inter').compact, 'Inter');
    expect(const Team(id: 1, name: 'Man Utd').compact, 'Man Utd');
  });
}
