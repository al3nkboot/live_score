import 'package:flutter_test/flutter_test.dart';
import 'package:live_score/v2/data/models.dart';

void main() {
  test('games JSON: string ids, scores, red cards, non-football filtered', () {
    final r = parseGames({
      'countries': [{'id': 1, 'name': 'England'}],
      'competitions': [{'id': '7', 'name': 'Premier League', 'countryId': 1}],
      'games': [
        {'id': '42', 'sportId': 1, 'competitionId': 7, 'statusGroup': 3, 'shortStatusText': 'HT', 'startTime': '2026-10-22T15:00:00+00:00',
          'homeCompetitor': {'id': 1, 'name': 'Arsenal', 'score': 2, 'redCards': 1}, 'awayCompetitor': {'id': 2, 'name': 'Chelsea', 'score': '1'}},
        {'id': 43, 'sportId': 2, 'homeCompetitor': {}, 'awayCompetitor': {}},
      ],
    });
    final g = r.games.single;
    expect([g.id, g.competitionId], [42, 7]);
    expect(g.scoreText, '2 - 1');
    expect([g.redHome, g.redAway], [1, null]);
    expect(g.liveBadge, 'HT');
    expect(g.startTime.isUtc, isFalse);
    expect(r.leagues[7]!.name, 'Premier League');
  });

  test('scheduled game with missing fields does not throw', () {
    final g = Game.fromJson({'statusGroup': 2, 'homeCompetitor': {'name': 'A', 'score': -1}});
    expect(g.isScheduled, isTrue);
    expect(g.hasScore, isFalse);
    expect(g.away.name, '');
    expect(g.gameTime, -1);
  });
}
