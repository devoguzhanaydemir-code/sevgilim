import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/game_config.dart';

/// Kaydı okur/yazar. Biçim bilgisi (sürüm) burada; oyun mantığı GameState'te.
class SaveRepository {
  SaveRepository(this._prefs);

  static Future<SaveRepository> open() async =>
      SaveRepository(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;
  Timer? _timer;

  /// Kayıt yoksa ya da okunamıyorsa null.
  Map<String, dynamic>? read() {
    final raw = _prefs.getString(GameConfig.saveKey);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final version = j['version'] as int? ?? 0;
      if (version > GameConfig.saveVersion) return null;
      return j;
    } catch (_) {
      return null;
    }
  }

  /// Sık değişikliklerde yazmayı geciktirir; son anlık görüntü yazılır.
  void scheduleWrite(Map<String, dynamic> Function() snapshot) {
    _timer?.cancel();
    _timer = Timer(
      const Duration(milliseconds: GameConfig.saveDebounceMs),
      () => _prefs.setString(
        GameConfig.saveKey,
        jsonEncode({...snapshot(), 'version': GameConfig.saveVersion}),
      ),
    );
  }

  void dispose() => _timer?.cancel();
}
