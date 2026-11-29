import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

/// Home-screen shortcut the app was opened from ('quran', 'prayer', 'adhkar', 'tasbih'); the shell acts on it.
final shortcutRequests = ValueNotifier<String?>(null);

/// Long-press shortcuts on the app icon (Android app shortcuts / iOS quick actions).
Future<void> setUpShortcuts({required Map<String, String> labels}) async {
  try {
    const actions = QuickActions();
    await actions.initialize((type) => shortcutRequests.value = type);
    await actions.setShortcutItems([
      for (final e in labels.entries) ShortcutItem(type: e.key, localizedTitle: e.value),
    ]);
  } catch (_) {
    // no plugin (tests) or an old launcher: the app works without shortcuts
  }
}

/// A tap on one of the home-screen widgets, as a [shortcutRequests] value: the URI's `to` (ayah, mushaf,
/// adhkar, hisn, tasbih, khatma, prayer) with its arguments, e.g. 'ayah:2:255', 'adhkar:morning',
/// 'hisn:sleep'. Null for a URI that is not ours (then the app just opens).
String? widgetRequest(Uri? uri) {
  if (uri == null) return null;
  final q = uri.queryParameters;
  final to = q['to'];
  switch (to) {
    case 'ayah' || 'mushaf':
      final s = int.tryParse(q['s'] ?? '');
      final a = int.tryParse(q['a'] ?? '');
      return s == null || a == null ? 'quran' : 'ayah:$s:$a';
    case 'adhkar':
      return q['session'] == 'evening' ? 'adhkar:evening' : 'adhkar:morning';
    case 'hisn':
      final id = q['id'];
      return id == null || !RegExp(r'^[a-zA-Z]+$').hasMatch(id) ? 'adhkar' : 'hisn:$id';
    case 'tasbih' || 'khatma' || 'prayer' || 'quran':
      return to;
  }
  return null;
}
