import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lottery_atlas/services/state_scratch_catalog_feed_service.dart';
import 'package:lottery_atlas/services/state_scratch_catalog_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  setUp(() async {
    await SharedPreferencesAsync().clear();
  });

  String feed({String date = '2099-01-01T00:00:00Z'}) => jsonEncode({
    'updatedAt': date,
    'catalogs': [
      {
        'state': 'Wisconsin',
        'source': 'https://www.wilottery.com/games/instant-games/scratch-games',
        'games': [
          {
            'id': 'test-current',
            'name': 'Updated official catalog',
            'cost': 5,
            'topPrize': 50000,
            'topPrizeLabel': r'$50,000 instant prize',
            'inventoryNote':
                'Remaining count unavailable; verification date unpublished.',
          },
        ],
      },
    ],
  });

  test(
    'published catalog preserves Wisconsin unknown counts and Washington labels',
    () async {
      final raw = File('docs/state_scratch_catalogs.json').readAsStringSync();
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response(raw, 200)),
      );
      final wi = StateScratchCatalogRegistry.gamesFor('Wisconsin');
      expect(wi, isNotEmpty);
      expect(wi.where((g) => g.topPrizesRemaining == null), isNotEmpty);
      expect(
        wi.every(
          (g) =>
              g.inventoryNote?.contains('verification date unpublished') ??
              false,
        ),
        isTrue,
      );
      final wa = StateScratchCatalogRegistry.gamesFor('Washington');
      expect(
        wa.firstWhere((g) => g.id == '1780').topPrizeLabel,
        r'$40,000/yr/25 years',
      );
      expect(wa.firstWhere((g) => g.id == '2004').topPrizeLabel, 'BRONCO');
    },
  );

  test('Kansas inventory is available offline with coverage caveats', () async {
    await StateScratchCatalogFeedService.loadConfiguredFeed(
      client: MockClient((_) async => http.Response('offline', 503)),
    );
    final games = StateScratchCatalogRegistry.gamesFor('Kansas');
    expect(games, hasLength(45));
    expect(games.every((g) => g.topPrizesRemaining != null), isTrue);
    expect(
      games.every(
        (g) => g.inventoryNote?.contains('launch dates conflict') ?? false,
      ),
      isTrue,
    );
  });

  test(
    'Nebraska offline inventory preserves dated and unknown counts',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('Nebraska');
      expect(games, hasLength(24));
      expect(
        games.firstWhere((g) => g.id == '1403').topPrizesRemaining,
        isNull,
      );
      expect(games.any((g) => g.name == 'Black Diamond Blowout'), isFalse);
      final dated = games.firstWhere((g) => g.id == '1308');
      expect(dated.topPrizesRemaining, 1);
      expect(dated.inventoryNote, contains('2026-09-13'));
    },
  );

  test('South Dakota offline catalog discloses subset coverage', () async {
    await StateScratchCatalogFeedService.loadConfiguredFeed(
      client: MockClient((_) async => http.Response('offline', 503)),
    );
    final games = StateScratchCatalogRegistry.gamesFor('South Dakota');
    expect(games, hasLength(32));
    expect(games.firstWhere((g) => g.id == '1197').topPrize, 75000);
    expect(
      games.every((g) => g.inventoryNote?.contains('subset') ?? false),
      isTrue,
    );
  });

  test(
    'New Mexico offline catalog excludes expired games and labels estimates',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('New Mexico');
      expect(games, hasLength(54));
      expect(games.where((g) => g.id == '639'), isEmpty);
      expect(
        games.firstWhere((g) => g.id == '581').inventoryNote,
        contains('redeem by 2026-11-19'),
      );
      expect(
        games.every((g) => g.inventoryNote?.contains('Estimated') ?? false),
        isTrue,
      );
    },
  );

  test(
    'Oklahoma offline inventory uses printed identifiers and scope labels',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('Oklahoma');
      expect(games, hasLength(44));
      expect(games.firstWhere((g) => g.id == '842').topPrize, 200000);
      expect(
        games.every((g) => g.inventoryNote?.contains('no-end-date') ?? false),
        isTrue,
      );
    },
  );

  test(
    'Maine offline catalog preserves unknown counts and exclusions',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('Maine');
      expect(games, hasLength(36));
      expect(games.where((g) => g.id == '725'), isEmpty);
      expect(games.firstWhere((g) => g.id == '721').topPrizesRemaining, isNull);
      expect(games.firstWhere((g) => g.id == '714').topPrizesRemaining, isNull);
      expect(
        games.every(
          (g) => g.inventoryNote!.contains('current price-category subset'),
        ),
        isTrue,
      );
    },
  );

  test(
    'Connecticut offline catalog excludes disputed cash and labels annuities',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('Connecticut');
      expect(games, hasLength(73));
      expect(games.where((g) => g.id == '1725'), isEmpty);
      final annuity = games.firstWhere((g) => g.id == '1860');
      expect(annuity.topPrizeLabel, r'$2,000,000 annuity');
      expect(annuity.topPrize, 1500000);
      expect(
        games.firstWhere((g) => g.id == '1866').inventoryNote,
        contains('Sales ended'),
      );
      expect(
        games.every((g) => g.inventoryNote!.contains('excludes game 1725')),
        isTrue,
      );
    },
  );

  test(
    'disputed CT download preserves cached state while other states advance',
    () async {
      final store = SharedPreferencesAsync();
      const key = 'lottery_atlas.state_scratch_catalogs.v1';
      Future<void> load(String body) =>
          StateScratchCatalogFeedService.loadConfiguredFeed(
            client: MockClient((_) async => http.Response(body, 200)),
          );
      Future<Map> cached(String state) async {
        final payload = jsonDecode((await store.getString(key))!);
        return (payload['catalogs'] as List).singleWhere(
              (c) => c['state'] == state,
            )
            as Map;
      }

      await load(
        File(
          'data/connecticut_scratch_catalog.generated.json',
        ).readAsStringSync(),
      );
      final before = await cached('Connecticut');
      final invalid = {
        ...before,
        'updatedAt': '2099-01-01T00:00:00Z',
        'games': [
          before['games'].first,
          {...before['games'].first as Map, 'id': '1725'},
        ],
      };
      await load(
        jsonEncode({
          'catalogs': [
            invalid,
            {
              'state': 'Pennsylvania',
              'source': 'https://example.org/pa',
              'timestampScope': 'state',
              'updatedAt': '2099-01-01T00:00:00Z',
              'games': [
                {
                  'id': '1725',
                  'name': 'Test game',
                  'cost': 5,
                  'topPrize': 200000,
                },
              ],
            },
          ],
        }),
      );
      expect(await cached('Connecticut'), before);
      expect((await cached('Pennsylvania'))['games'].single['id'], '1725');

      // Simulate an older client having cached the disputed row.
      await store.setString(
        key,
        jsonEncode({
          'catalogs': [invalid],
        }),
      );
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final restored = await cached('Connecticut');
      expect(restored['games'], [before['games'].first]);
      expect(
        StateScratchCatalogRegistry.gamesFor('Connecticut').single.id,
        before['games'].first['id'],
      );
    },
  );

  test(
    'Maryland offline catalog retains BIG SPIN and claim deadlines',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('Maryland');
      expect(games, hasLength(95));
      final spin = games.firstWhere((g) => g.id == '791');
      expect(spin.topPrizeLabel, 'BIG SPIN');
      expect(spin.topPrize, 50000);
      expect(spin.inventoryNote, contains('highest fixed cash prize'));
      expect(
        games.firstWhere((g) => g.id == '731').inventoryNote,
        contains('Last day to claim: 2026-09-21'),
      );
      expect(
        games.every((g) => g.inventoryNote!.contains('Inventory as of')),
        isTrue,
      );
    },
  );

  test(
    'Louisiana offline inventory preserves timestamps and excludes expired game',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('Louisiana');
      expect(games, hasLength(39));
      expect(games.where((g) => g.id == '1605'), isEmpty);
      expect(
        games.every(
          (g) => g.inventoryNote?.contains('Inventory as of') ?? false,
        ),
        isTrue,
      );
    },
  );

  test('newer downloaded catalog survives an offline reload', () async {
    await StateScratchCatalogFeedService.loadConfiguredFeed(
      client: MockClient((_) async => http.Response(feed(), 200)),
    );
    await StateScratchCatalogFeedService.loadConfiguredFeed(
      client: MockClient((_) async => http.Response('offline', 503)),
    );
    final wi = StateScratchCatalogRegistry.gamesFor('Wisconsin');
    expect(wi.single.id, 'test-current');
    expect(wi.single.topPrizesRemaining, isNull);
    expect(wi.single.inventoryNote, contains('unavailable'));
  });

  test('older cached catalog cannot replace a newer bundled catalog', () async {
    await SharedPreferencesAsync().setString(
      'lottery_atlas.state_scratch_catalogs.v1',
      feed(date: '2000-01-01T00:00:00Z'),
    );
    await StateScratchCatalogFeedService.loadConfiguredFeed(
      client: MockClient((_) async => http.Response('offline', 503)),
    );
    expect(
      StateScratchCatalogRegistry.gamesFor(
        'Wisconsin',
      ).any((g) => g.id == 'test-current'),
      isFalse,
    );
  });

  test(
    'older network response cannot roll back a newer cached catalog',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response(feed(), 200)),
      );
      final old = File(
        'data/wisconsin_scratch_catalog.initial.json',
      ).readAsStringSync();
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response(old, 200)),
      );
      expect(
        StateScratchCatalogRegistry.gamesFor('Wisconsin').single.id,
        'test-current',
      );
    },
  );
  test(
    'Vermont offline catalog preserves zeroes and unknown inventory date',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('Vermont');
      expect(games, hasLength(82));
      final bank = games.singleWhere((g) => g.id == '1824');
      expect(bank.topPrizesRemaining, 0);
      expect(bank.inventoryNote, contains('not published'));
      expect(bank.inventoryNote, contains('2027-04-10'));
    },
  );
  test('Michigan missing inventory remains unknown offline', () async {
    await StateScratchCatalogFeedService.loadConfiguredFeed(
      client: MockClient((_) async => http.Response('offline', 503)),
    );
    final games = StateScratchCatalogRegistry.gamesFor('Michigan');
    expect(games, hasLength(106));
    final missing = games.singleWhere((g) => g.id == '630');
    expect(missing.topPrize, 6000000);
    expect(missing.cost, 50);
    expect(missing.topPrizesRemaining, isNull);
    expect(missing.inventoryNote, contains('unknown, not zero'));
    expect(games.where((g) => g.topPrizesRemaining != null), hasLength(105));
  });
  test(
    'Idaho offline catalog preserves the lower-tier coverage limit',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('Idaho');
      expect(games, hasLength(32));
      final mega = games.singleWhere((g) => g.id == '1919');
      expect(mega.topPrize, 1000000);
      expect(mega.topPrizesRemaining, 2);
      expect(mega.inventoryNote, contains('prizes \$25 or more'));
      expect(mega.inventoryNote, contains('not zero'));
      expect(mega.inventoryNote, contains('does not publish an inventory'));
    },
  );
  test('Delaware offline catalog counts shared ticket designs once', () async {
    await StateScratchCatalogFeedService.loadConfiguredFeed(
      client: MockClient((_) async => http.Response('offline', 503)),
    );
    final games = StateScratchCatalogRegistry.gamesFor('Delaware');
    expect(games, hasLength(35));
    final shared = games.singleWhere((g) => g.id == '528');
    expect(shared.topPrizesRemaining, 3);
    expect(shared.inventoryNote, contains('not once per design'));
    expect(shared.inventoryNote, contains('timezone unspecified'));
    expect(games.any((g) => g.id == '410'), isFalse);
  });
  test(
    'New Hampshire offline catalog preserves annuity and missing-game limits',
    () async {
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      final games = StateScratchCatalogRegistry.gamesFor('New Hampshire');
      expect(games, hasLength(58));
      expect(games.any((g) => g.id == '1698'), isFalse);
      final diamond = games.singleWhere((g) => g.id == '1621');
      expect(diamond.topPrizesRemaining, 0);
      expect(diamond.topPrize, 1350000);
      expect(diamond.topPrizeLabel, contains('30 years'));
      expect(diamond.inventoryNote, contains('1698'));
      expect(
        games.singleWhere((g) => g.id == '1608').inventoryNote,
        contains('Source dates disagree'),
      );
    },
  );
  test(
    'state-scoped download repairs inflated legacy cache without losing offline data',
    () async {
      final legacy = jsonDecode(feed()) as Map<String, dynamic>;
      final catalog =
          (legacy['catalogs'] as List).single as Map<String, dynamic>;
      catalog['updatedAt'] = legacy.remove('updatedAt');
      await SharedPreferencesAsync().setString(
        'lottery_atlas.state_scratch_catalogs.v1',
        jsonEncode(legacy),
      );
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      expect(
        StateScratchCatalogRegistry.gamesFor('Wisconsin').single.id,
        'test-current',
      );
      final fresh =
          jsonDecode(feed(date: '2098-09-20T00:00:00Z'))
              as Map<String, dynamic>;
      final current =
          (fresh['catalogs'] as List).single as Map<String, dynamic>;
      current['updatedAt'] = fresh.remove('updatedAt');
      current['timestampScope'] = 'state';
      (current['games'] as List).single['id'] = 'repaired-state';
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response(jsonEncode(fresh), 200)),
      );
      expect(
        StateScratchCatalogRegistry.gamesFor('Wisconsin').single.id,
        'repaired-state',
      );
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      expect(
        StateScratchCatalogRegistry.gamesFor('Wisconsin').single.id,
        'repaired-state',
      );
    },
  );
  test(
    'legacy timestamp repair still chooses a newer bundled snapshot',
    () async {
      final legacy = jsonDecode(feed()) as Map<String, dynamic>;
      final catalog =
          (legacy['catalogs'] as List).single as Map<String, dynamic>;
      catalog['updatedAt'] = legacy.remove('updatedAt');
      await SharedPreferencesAsync().setString(
        'lottery_atlas.state_scratch_catalogs.v1',
        jsonEncode(legacy),
      );
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient(
          (_) async => http.Response(feed(date: '2000-01-01T00:00:00Z'), 200),
        ),
      );
      expect(
        StateScratchCatalogRegistry.gamesFor(
          'Wisconsin',
        ).any((g) => g.id == 'test-current'),
        isFalse,
      );
    },
  );
  test(
    'legacy combined downloads remain usable until their publisher upgrades',
    () async {
      final legacy = jsonDecode(feed()) as Map<String, dynamic>;
      final catalogs = legacy['catalogs'] as List;
      catalogs.add({
        ...catalogs.single as Map<String, dynamic>,
        'state': 'Vermont',
      });
      await StateScratchCatalogFeedService.loadConfiguredFeed(
        client: MockClient((_) async => http.Response(jsonEncode(legacy), 200)),
      );
      expect(
        StateScratchCatalogRegistry.gamesFor('Wisconsin').single.id,
        'test-current',
      );
      expect(
        StateScratchCatalogRegistry.gamesFor('Vermont').single.id,
        'test-current',
      );
    },
  );
}
