import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/profile/profile_store.dart';
import 'providers.dart';

/// Parent setting: how much English Elsa speaks. The voice picks changes up immediately.
final englishLevelProvider = AsyncNotifierProvider<EnglishLevelController, EnglishLevel>(EnglishLevelController.new);

class EnglishLevelController extends AsyncNotifier<EnglishLevel> {
  @override
  Future<EnglishLevel> build() => ref.watch(profileStoreProvider).englishLevel();

  /// Saves to the database and applies to the voice right away.
  Future<void> set(EnglishLevel level) async {
    state = AsyncData(level);
    ref.read(voiceProvider).englishLevel = level;
    await ref.read(profileStoreProvider).setEnglishLevel(level);
  }
}
