import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottery_atlas/services/connecticut_coverage_loader.dart';
import 'package:lottery_atlas/widgets/map/connecticut_scratch_catalog_sheet.dart';

void main() {
  testWidgets(
    'Connecticut Scratch retains the selected game after source failure and rotation',
    (tester) async {
      final release = ConnecticutCoverageLoader.published().decode(
        File('data/connecticut_coverage.generated.json').readAsStringSync(),
      );
      final catalog = release['scratchCatalog'] as Map<String, dynamic>;
      final game = (catalog['games'] as List).lastWhere(
        (row) => row['topPrizeLabel'].toString().contains('annuity'),
      );
      final attempts = <Uri>[];
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: ConnecticutScratchCatalogSheet(
            catalog: catalog,
            openSource: (uri) async {
              attempts.add(uri);
              if (attempts.length == 1) throw StateError('test launch failure');
              return true;
            },
          ),
        ),
      );
      final item = find.text("${game['name']} · ${game['id']}");
      await tester.scrollUntilVisible(item, 320);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
      final date = find.text("Source inventory date: ${game['sourceDate']}");
      expect(date, findsOneWidget);
      final link = find.text('Official game source');
      await tester.scrollUntilVisible(link, 160);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(
        find.text('Could not open the official game source.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.binding.setSurfaceSize(const Size(844, 390));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(link, -100);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      final expected = Uri.parse(game['sourceUrl'] as String);
      expect(attempts, [expected, expected]);
      await tester.scrollUntilVisible(date, -150);
      await tester.pumpAndSettle();
      expect(date, findsOneWidget);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(item.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
