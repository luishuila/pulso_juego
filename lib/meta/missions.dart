import 'dart:convert';
import 'dart:math';

import 'storage.dart';
import '../l10n/strings.dart';

enum MissionType { perfects, score, golds, combo }

class Mission {
  final MissionType type;
  final int target;
  final int reward;
  int progress;
  bool done;

  Mission(this.type, this.target, this.reward, {this.progress = 0, this.done = false});

  String get text => switch (type) {
        MissionType.perfects => tr('m_perfects', {'n': target}),
        MissionType.score => tr('m_score', {'n': target}),
        MissionType.golds => tr('m_golds', {'n': target}),
        MissionType.combo => tr('m_combo', {'n': target}),
      };

  double get ratio => (progress / target).clamp(0, 1).toDouble();

  Map<String, dynamic> toJson() => {'t': type.index, 'g': target, 'r': reward, 'p': progress, 'd': done};

  factory Mission.fromJson(Map<String, dynamic> j) =>
      Mission(MissionType.values[j['t']], j['g'], j['r'], progress: j['p'], done: j['d']);
}

/// Resultado de una partida, para evaluar misiones.
class RunResult {
  final int score, perfects, golds, maxCombo;
  const RunResult(this.score, this.perfects, this.golds, this.maxCombo);
}

/// 3 misiones diarias generadas al azar (semilla = fecha, todos ven lo mismo ese día).
class Missions {
  String date = '';
  List<Mission> list = [];

  void loadOrGenerate(Storage s, DateTime now) {
    final today = dateKey(now);
    try {
      if (s.missionsJson.isNotEmpty) {
        final j = jsonDecode(s.missionsJson);
        if (j['date'] == today) {
          date = today;
          list = (j['list'] as List).map((e) => Mission.fromJson(Map<String, dynamic>.from(e))).toList();
          return;
        }
      }
    } catch (_) {}
    date = today;
    list = _generate(Random(now.year * 10000 + now.month * 100 + now.day));
    persist(s);
  }

  void persist(Storage s) =>
      s.missionsJson = jsonEncode({'date': date, 'list': list.map((m) => m.toJson()).toList()});

  static List<Mission> _generate(Random r) {
    final types = [...MissionType.values]..shuffle(r);
    return types.take(3).map((t) {
      final lvl = r.nextInt(3); // 0 fácil, 1 medio, 2 difícil
      final (target, reward) = switch (t) {
        MissionType.perfects => ([2, 3, 5][lvl], [10, 15, 25][lvl]),
        MissionType.score => ([10, 15, 25][lvl], [10, 15, 25][lvl]),
        MissionType.golds => ([1, 2, 3][lvl], [10, 15, 25][lvl]),
        MissionType.combo => ([5, 10, 15][lvl], [10, 15, 25][lvl]),
      };
      return Mission(t, target, reward);
    }).toList();
  }

  /// Aplica una partida. Devuelve las misiones completadas en ella.
  List<Mission> apply(RunResult r) {
    final completed = <Mission>[];
    for (final m in list) {
      if (m.done) continue;
      final v = switch (m.type) {
        MissionType.perfects => r.perfects,
        MissionType.score => r.score,
        MissionType.golds => r.golds,
        MissionType.combo => r.maxCombo,
      };
      m.progress = max(m.progress, v);
      if (m.progress >= m.target) {
        m.progress = m.target;
        m.done = true;
        completed.add(m);
      }
    }
    return completed;
  }

  int get doneCount => list.where((m) => m.done).length;
  double get overall => list.isEmpty ? 0 : list.fold<double>(0, (a, m) => a + m.ratio) / list.length;
}
