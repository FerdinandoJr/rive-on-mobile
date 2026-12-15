import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rive/rive.dart';

import '../providers/rive_player_provider.dart';

class RiveHomePage extends ConsumerStatefulWidget {
  const RiveHomePage({
    super.key,
    this.riveBuilder,
  });

  final Widget Function(void Function(Artboard) onInit)? riveBuilder;

  @override
  ConsumerState<RiveHomePage> createState() => _RiveHomePageState();
}

class _RiveHomePageState extends ConsumerState<RiveHomePage> {
  static const _assetPath = 'assets/animations/ronin.riv';

  RiveAnimationController? _controller;
  SMIBool? _isDarkInput;

  void _onRiveInit(Artboard artboard) {
    // Rive 0.13 supports only nonZero (0) and evenOdd (1); clamp newer rules
    // such as clockwise (2) so paint() does not throw a RangeError.
    artboard.forEachComponent((component) {
      if (component is Fill &&
          (component.fillRule < 0 ||
              component.fillRule >= PathFillType.values.length)) {
        component.fillRule = PathFillType.nonZero.index;
      }
    });

    final stateMachineName = artboard.stateMachines.isNotEmpty
        ? artboard.stateMachines.first.name
        : null;

    if (stateMachineName != null) {
      final smController = StateMachineController.fromArtboard(
        artboard,
        stateMachineName,
      );
      if (smController != null) {
        artboard.addController(smController);
        _controller = smController;
        _isDarkInput = smController.getBoolInput('isDark');
        if (_isDarkInput != null) {
          _isDarkInput!.value = ref.read(rivePlayerProvider).isDark;
        }
      }
    } else if (artboard.animations.isNotEmpty) {
      final simple = SimpleAnimation(artboard.animations.first.name);
      artboard.addController(simple);
      _controller = simple;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(rivePlayerProvider.notifier).markLoaded();
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(rivePlayerProvider);
    final notifier = ref.read(rivePlayerProvider.notifier);

    ref.listen<RivePlayerState>(rivePlayerProvider, (previous, next) {
      if (previous?.isPlaying != next.isPlaying) {
        _controller?.isActive = next.isPlaying;
      }
      if (previous?.isDark != next.isDark && _isDarkInput != null) {
        _isDarkInput!.value = next.isDark;
      }
    });

    final isDark = playerState.isDark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111111) : Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: widget.riveBuilder != null
                ? widget.riveBuilder!(_onRiveInit)
                : RiveAnimation.asset(
                    _assetPath,
                    fit: BoxFit.cover,
                    // Anchor the Ronin character toward the left side of the screen.
                    alignment: const Alignment(0.35, 0.0),
                    onInit: _onRiveInit,
                  ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, left: 16),
                child: FilledButton.icon(
                  key: const Key('theme-toggle-button'),
                  onPressed: notifier.toggleDark,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        isDark ? const Color(0xFF1F1F1F) : Colors.white,
                    foregroundColor: isDark ? Colors.white : Colors.black87,
                    elevation: 4,
                    side: BorderSide(
                      color: isDark ? Colors.white24 : Colors.black26,
                    ),
                  ),
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                  label: Text(isDark ? 'Light' : 'Dark'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
