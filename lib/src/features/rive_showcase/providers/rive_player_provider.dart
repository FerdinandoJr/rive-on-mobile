import 'package:flutter_riverpod/flutter_riverpod.dart';

class RivePlayerState {
  const RivePlayerState({
    this.isLoaded = false,
    this.isPlaying = true,
    this.isDark = true,
  });

  final bool isLoaded;
  final bool isPlaying;
  final bool isDark;

  RivePlayerState copyWith({
    bool? isLoaded,
    bool? isPlaying,
    bool? isDark,
  }) {
    return RivePlayerState(
      isLoaded: isLoaded ?? this.isLoaded,
      isPlaying: isPlaying ?? this.isPlaying,
      isDark: isDark ?? this.isDark,
    );
  }
}

class RivePlayerNotifier extends Notifier<RivePlayerState> {
  @override
  RivePlayerState build() => const RivePlayerState();

  void markLoaded() {
    state = state.copyWith(isLoaded: true);
  }

  void togglePlayPause() {
    state = state.copyWith(isPlaying: !state.isPlaying);
  }

  void toggleDark() {
    state = state.copyWith(isDark: !state.isDark);
  }
}

final rivePlayerProvider =
    NotifierProvider<RivePlayerNotifier, RivePlayerState>(
  RivePlayerNotifier.new,
);
