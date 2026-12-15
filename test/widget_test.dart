import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rive_on_mobile/src/features/rive_showcase/presentation/rive_home_page.dart';
import 'package:rive_on_mobile/src/features/rive_showcase/providers/rive_player_provider.dart';

void main() {
  test('RivePlayerNotifier gerencia estado de reprodução e tema', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(rivePlayerProvider.notifier);
    expect(container.read(rivePlayerProvider).isLoaded, isFalse);
    expect(container.read(rivePlayerProvider).isPlaying, isTrue);
    expect(container.read(rivePlayerProvider).isDark, isTrue);

    notifier.markLoaded();
    expect(container.read(rivePlayerProvider).isLoaded, isTrue);

    notifier.togglePlayPause();
    expect(container.read(rivePlayerProvider).isPlaying, isFalse);

    notifier.toggleDark();
    expect(container.read(rivePlayerProvider).isDark, isFalse);
  });

  testWidgets('Renders full-screen Rive home page', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: RiveHomePage(
            riveBuilder: (_) => const SizedBox.expand(
              key: Key('rive-placeholder'),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('rive-placeholder')), findsOneWidget);
    expect(find.byKey(const Key('theme-toggle-button')), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);

    await tester.tap(find.byKey(const Key('theme-toggle-button')));
    await tester.pump();

    expect(find.text('Dark'), findsOneWidget);
  });
}
