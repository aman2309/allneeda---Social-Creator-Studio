import 'effects_bottom_sheet.dart';

class RecentEffectsManager {
  RecentEffectsManager._();

  static final RecentEffectsManager instance =
  RecentEffectsManager._();

  final List<EffectItem> _recent = [];

  List<EffectItem> get items => List.unmodifiable(_recent);

  void add(EffectItem effect) {
    _recent.removeWhere((e) => e.id == effect.id);

    _recent.insert(0, effect);

    if (_recent.length > 20) {
      _recent.removeLast();
    }
  }

  void clear() {
    _recent.clear();
  }

  bool get isEmpty => _recent.isEmpty;
}