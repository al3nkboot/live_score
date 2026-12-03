import 'package:flutter_test/flutter_test.dart';
import 'package:live_score/v2/data/models.dart';
import 'package:live_score/v2/notify/diff.dart';
import 'package:live_score/v2/notify/notifier.dart';

Game g(int id, {int status = 3, double h = 0, double a = 0}) => Game(
    id: id, competitionId: 7, competitionName: 'PL', startTime: DateTime(2026), statusGroup: status, statusText: '', shortStatus: '1st Half',
    gameTime: 10, gameTimeDisplay: "10'", home: Team(id: 1, name: 'Home', score: h), away: Team(id: 2, name: 'Away', score: a));

const all = {'goal', 'kickoff', 'halftime', 'fulltime', 'red'};

void main() {
  test('goal detected against stored snapshot, snapshots updated', () {
    final snaps = Notifier.decodeSnapshots('[{"i":1,"g":3,"s":"1st Half","h":0,"a":0}]');
    final r = Notifier.pollStep(snaps, [g(1, h: 1)], (_) => true, all);
    expect(r.alerts.single.kind, AlertKind.goal);
    expect(r.alerts.single.body, 'Home 1 - 0 Away');
    expect(r.next.single.home, 1);
  });

  test('no repeat alert on next poll with same score', () {
    final first = Notifier.pollStep({}, [g(1, h: 1)], (_) => true, all);
    final r = Notifier.pollStep({for (final s in first.next) s.id: s}, [g(1, h: 1)], (_) => true, all);
    expect(first.alerts, isEmpty);
    expect(r.alerts, isEmpty);
  });

  test('unfollowed games and disabled types are filtered', () {
    final snaps = Notifier.decodeSnapshots('[{"i":1,"g":3,"s":"x","h":0,"a":0},{"i":2,"g":3,"s":"x","h":0,"a":0}]');
    final r = Notifier.pollStep(snaps, [g(1, h: 1), g(2, a: 1)], (x) => x.id == 2, {'kickoff'});
    expect(r.alerts, isEmpty);
    expect(r.next.map((s) => s.id), [2]);
  });

  test('duplicate games from overlapping days alert once', () {
    final snaps = Notifier.decodeSnapshots('[{"i":1,"g":3,"s":"x","h":0,"a":0}]');
    expect(Notifier.pollStep(snaps, [g(1, h: 1), g(1, h: 1)], (_) => true, all).alerts, hasLength(1));
  });

  test('empty/absent snapshot storage', () => expect(Notifier.decodeSnapshots(null), isEmpty));

  test('pollStep localizes alerts with the passed language', () {
    final snaps = Notifier.decodeSnapshots('[{"i":1,"g":3,"s":"1st Half","h":0,"a":0}]');
    final ar = Notifier.pollStep(snaps, [g(1, h: 1)], (_) => true, all, lang: 'ar');
    expect(ar.alerts.single.title, 'هدف! Home');
    expect(ar.alerts.single.body, 'Home 1 - 0 Away');
    final en = Notifier.pollStep(snaps, [g(1, h: 1)], (_) => true, all);
    expect(en.alerts.single.title, 'GOAL! Home');
  });
}
