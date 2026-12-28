import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/data/content.dart';
import 'package:portfolio/main.dart';
import 'package:portfolio/theme/loadout.dart';

Future<void> _loadFonts() async {
  const fonts = {
    'SairaExtraCondensed': ['SairaExtraCondensed-ExtraBold.ttf'],
    'Barlow': ['Barlow-Regular.ttf', 'Barlow-SemiBold.ttf'],
  };
  for (final MapEntry(key: family, value: files) in fonts.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }
}

Future<void> _open(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const PortfolioApp());
  await tester.pump(const Duration(milliseconds: 100));
}

/// The page loops some animations forever, so tests step time by hand.
Future<void> _wait(WidgetTester tester, [int ms = 2000]) async {
  for (var i = 0; i < ms; i += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

ScrollPosition _page(WidgetTester tester) => tester
    .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
    .controller!
    .position;

void main() {
  setUpAll(_loadFonts);

  for (final size in const [
    Size(320, 640),
    Size(390, 844),
    Size(820, 1180),
    Size(900, 700),
    Size(1280, 720),
    Size(1920, 1080),
  ]) {
    testWidgets('lays out from top to bottom at ${size.width}', (tester) async {
      await _open(tester, size);
      final page = _page(tester);
      for (var y = 0.0; y < page.maxScrollExtent; y += size.height / 2) {
        page.jumpTo(y);
        await _wait(tester, 300);
      }
      // A layout overflow anywhere fails the test by itself.
      expect(find.textContaining('Need a Flutter developer'), findsOneWidget);
    });

    testWidgets('every project opens at ${size.width}', (tester) async {
      await _open(tester, size);
      for (final project in projects.skip(1)) {
        final tile = find.bySemanticsLabel('Show ${project.name}');
        await tester.ensureVisible(tile);
        await _wait(tester, 300);
        await tester.tap(tile);
        await _wait(tester, 800);
        expect(find.bySemanticsLabel('Show ${project.name}'), findsNothing);
      }
    });
  }

  testWidgets('ability keys play their demos', (tester) async {
    await _open(tester, const Size(1280, 720));
    for (final (key, caption) in [
      (LogicalKeyboardKey.keyQ, 'The card scanner I built'),
      (LogicalKeyboardKey.keyE, 'brings your device contacts straight'),
      (LogicalKeyboardKey.keyX, 'Valozone, my wallpaper app'),
    ]) {
      await tester.sendKeyEvent(key);
      await _wait(tester);
      expect(find.textContaining(caption), findsOneWidget);
    }
  });

  testWidgets('C recolours the site and Ctrl+C does not', (tester) async {
    await _open(tester, const Size(1280, 720));
    Color hero() =>
        LoadoutScope.of(tester.element(find.text('Experience').first)).hero;

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _wait(tester);
    expect(hero(), loadouts[0].hero);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await _wait(tester);
    expect(hero(), loadouts[1].hero);
  });

  testWidgets('nothing keeps moving with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(tester, const Size(1280, 720));
    await tester.pumpAndSettle();
  });
}
