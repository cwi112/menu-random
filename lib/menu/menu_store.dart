import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AddResult { added, empty, duplicate }

/// 메뉴 목록과 뽑기 규칙. 목록은 기기 안(shared_preferences)에만 저장한다.
class MenuStore extends ChangeNotifier {
  MenuStore(this._prefs, {Random? random})
    : _random = random ?? Random(),
      _items = [...?_prefs.getStringList(_key)];

  static const _key = 'menus';
  static const int maxNameLength = 20;

  /// 처음 쓰는 사람을 위한 기본 메뉴.
  static const List<String> samples = [
    '김치찌개',
    '된장찌개',
    '제육볶음',
    '돈까스',
    '짜장면',
    '쌀국수',
    '비빔밥',
    '초밥',
    '햄버거',
    '칼국수',
  ];

  final SharedPreferences _prefs;
  final Random _random;
  final List<String> _items;

  List<String> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;

  /// 마지막으로 뽑힌 메뉴. 아직 안 뽑았으면 null.
  String? lastPick;

  AddResult add(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return AddResult.empty;
    if (_items.contains(name)) return AddResult.duplicate;
    _items.add(name);
    _changed();
    return AddResult.added;
  }

  /// 지운 메뉴를 돌려준다. (되돌리기용)
  String removeAt(int index) {
    final name = _items.removeAt(index);
    _changed();
    return name;
  }

  void insertAt(int index, String name) {
    if (_items.contains(name)) return;
    _items.insert(index.clamp(0, _items.length), name);
    _changed();
  }

  void fillSamples() {
    _items.addAll(samples.where((s) => !_items.contains(s)));
    _changed();
  }

  void clear() {
    _items.clear();
    lastPick = null;
    _changed();
  }

  /// 아무 메뉴 하나. (뽑기 연출용, 기록하지 않음)
  String randomItem() => _items[_random.nextInt(_items.length)];

  /// 오늘의 메뉴를 뽑는다. 메뉴가 둘 이상이면 바로 전에 뽑힌 것은 빼고 고른다.
  String? pick() {
    if (_items.isEmpty) return null;
    final candidates = _items.length > 1 ? _items.where((e) => e != lastPick).toList() : _items;
    lastPick = candidates[_random.nextInt(candidates.length)];
    notifyListeners();
    return lastPick;
  }

  void _changed() {
    _prefs.setStringList(_key, _items);
    notifyListeners();
  }
}
