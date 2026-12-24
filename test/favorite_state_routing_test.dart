import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottery_atlas/models/favorite_lottery_game.dart';
import 'package:lottery_atlas/screens/favorites/favorites_screen.dart';
import 'package:lottery_atlas/services/map_focus_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

FavoriteLotteryGame saved(String key, String name, {bool scratch = false}) =>
    FavoriteLotteryGame(
      key: key,
      gameId: scratch ? '42' : name,
      name: name,
      subtitle: 'Synthetic game',
      kind: scratch
          ? FavoriteLotteryGameKind.scratchOff
          : FavoriteLotteryGameKind.stateDraw,
    );

void main() {
  test('legacy aliases and full keys resolve without reading subtitles', () {
    for (final key in [
      'state-draw:sc:pick-3',
      'state-draw:south-carolina:pick-3',
    ]) {
      expect(saved(key, 'Pick 3').stateName, 'South Carolina');
    }
    expect(
      saved('sc-scratch:42', 'Example', scratch: true).stateName,
      'South Carolina',
    );
    expect(
      saved('nc-scratch:42', 'Example', scratch: true).stateName,
      'North Carolina',
    );
    expect(
      saved('unknown-scratch:42', 'Example', scratch: true).stateName,
      isNull,
    );
  });

  testWidgets(
    'opening saved games keeps state identity across shared names and IDs',
    (tester) async {
      final games = [
        saved('state-draw:north-carolina:pick-3', 'Pick 3'),
        saved('texas-scratch:42', 'Texas example', scratch: true),
        saved('nc-scratch:42', 'Carolina example', scratch: true),
        saved('unknown-scratch:42', 'Unknown', scratch: true),
      ];
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'lottery_atlas.favorite_games.v1': games
                .map((g) => g.encode())
                .toList(),
          });
      addTearDown(MapFocusService.clear);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      for (final game in games) {
        MapFocusService.clear();
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(game.name));
        await tester.pumpAndSettle();
        final request = MapFocusService.requestedFocus.value;
        if (game.name == 'Unknown') {
          expect(request, isNull);
          expect(
            find.text('This saved game has no recognized state.'),
            findsOneWidget,
          );
        } else {
          expect(find.text('Open'), findsOneWidget);
          expect(
            request?.stateName,
            game.name == 'Texas example' ? 'Texas' : 'North Carolina',
          );
          expect(request?.game, (
            name: game.name,
            scratch: game.name != 'Pick 3',
          ));
        }
      }
    },
  );
}
