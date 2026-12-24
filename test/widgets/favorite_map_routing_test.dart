import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lottery_atlas/main.dart';
import 'package:lottery_atlas/models/lottery_activity.dart';
import 'package:lottery_atlas/services/lottery_activity_repository.dart';
import 'package:lottery_atlas/widgets/map/map_filter_state.dart';
import 'package:lottery_atlas/models/favorite_lottery_game.dart';
import 'package:lottery_atlas/services/favorite_games_service.dart';
import 'package:lottery_atlas/services/map_focus_service.dart';
import 'package:lottery_atlas/services/map_ranking_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  testWidgets(
    'saved games change the actual map state across repeated visits',
    (tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('lottery_atlas/magic_mouse'),
        (_) async => null,
      );
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const LotteryAtlasApp());
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      const draw = FavoriteLotteryGame(
        key: 'state-draw:north-carolina:pick-3',
        gameId: 'Pick 3',
        name: 'Pick 3',
        subtitle: 'North Carolina draw game',
        kind: FavoriteLotteryGameKind.stateDraw,
      );
      const scratch = FavoriteLotteryGame(
        key: 'texas-scratch:42',
        gameId: '42',
        name: 'Synthetic scratch fixture',
        subtitle: 'Texas Scratch-Off',
        kind: FavoriteLotteryGameKind.scratchOff,
      );
      await FavoriteGamesService.toggle(draw);
      await FavoriteGamesService.toggle(scratch);
      MapFocusService.focusState('South Carolina');
      await tester.pumpAndSettle();
      expect(MapRankingService.snapshot.value.stateName, 'South Carolina');
      // In-memory fixtures only. Both states contain both games and a decoy
      // of each kind so neither a state-only nor category-only filter passes.
      final day = MapRankingService.snapshot.value.dateRangeStart;
      LotteryActivityRepository.usePublishedActivity([
        for (final state in ['NC', 'TX'])
          for (final name in [
            draw.name,
            'Pick 4',
            scratch.name,
            'Other scratch',
          ])
            LotteryActivity(
              id: 'fixture-$state-$name',
              location: state == 'NC'
                  ? const LatLng(35.78, -78.64)
                  : const LatLng(30.27, -97.74),
              city: state == 'NC' ? 'Raleigh' : 'Austin',
              county: state == 'NC' ? 'Wake' : 'Travis',
              state: state,
              game: name.startsWith('Pick')
                  ? LotteryGame.stateDraw
                  : LotteryGame.scratchOff,
              gameName: name,
              drawDate: day,
              winningTickets: 1,
              prizeAmount: 100,
              retailerName: 'Test fixture',
              retailerAddress: 'Test fixture',
            ),
      ], sourceLabel: 'Widget test');
      await tester.pump();
      for (final favorite in [draw, scratch, draw]) {
        await tester.tap(find.text('Favorites'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(favorite.subtitle));
        await tester.pumpAndSettle();
        final snapshot = MapRankingService.snapshot.value;
        expect(
          snapshot.stateName,
          favorite == draw ? 'North Carolina' : 'Texas',
        );
        expect(MapFocusService.requestedFocus.value, isNull);
        expect(snapshot.records.map((record) => record.id), [
          'fixture-${favorite == draw ? "NC" : "TX"}-${favorite.name}',
        ]);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
