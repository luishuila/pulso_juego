import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../meta/daily_reward.dart';
import '../meta/shop.dart';
import '../theme/palette.dart';
import 'hud.dart';
import '../l10n/strings.dart';

Future<void> _panel(BuildContext context, Widget child) => showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: tr('close'),
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.all(22),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            constraints: const BoxConstraints(maxWidth: 420),
            decoration: BoxDecoration(
              color: const Color(0xFF17123A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Palette.cyan.withValues(alpha: 0.35)),
              boxShadow: [BoxShadow(color: Palette.cyan.withValues(alpha: 0.2), blurRadius: 30)],
            ),
            child: child,
          ),
        ),
      ),
      transitionBuilder: (_, a, _, child) => ScaleTransition(
        scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: a, child: child),
      ),
    );

Widget _close(BuildContext context, [String? label]) => TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: Text(label ?? tr('close'), style: rubik(16, weight: 800, color: Palette.cyan)),
    );

// =====================================================================
//  Misiones diarias
// =====================================================================

Future<void> showMissions(BuildContext context, GameController c) {
  c.store.missionsSeen = c.missions.date;
  c.changed();
  return _panel(
    context,
    Column(mainAxisSize: MainAxisSize.min, children: [
      Text(tr('missions_today'), style: rubik(22, weight: 800, letterSpacing: 2, shadows: glow(Palette.cyan, 12))),
      const SizedBox(height: 4),
      Text(tr('missions_renew'), style: rubik(13, color: Palette.text.withValues(alpha: 0.6))),
      const SizedBox(height: 16),
      for (final m in c.missions.list)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: m.done ? 0.1 : 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: (m.done ? Palette.gold : Colors.white).withValues(alpha: m.done ? 0.6 : 0.1)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(m.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: m.done ? Palette.gold : Palette.text.withValues(alpha: 0.5), size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(m.text, style: rubik(15, weight: 500))),
              Text('+${m.reward}', style: rubik(15, weight: 800, color: Palette.gold)),
              const SizedBox(width: 4),
              const CoinIcon(size: 14),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: m.ratio,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation(m.done ? Palette.gold : Palette.cyan),
              ),
            ),
            const SizedBox(height: 4),
            Text('${m.progress}/${m.target}', style: rubik(12, color: Palette.text.withValues(alpha: 0.6))),
          ]),
        ),
      _close(context),
    ]),
  );
}

// =====================================================================
//  Recompensa diaria (calendario de 7 días)
// =====================================================================

Future<void> showDaily(BuildContext context, GameController c) {
  return _panel(context, _DailyPanel(c));
}

class _DailyPanel extends StatefulWidget {
  const _DailyPanel(this.c);
  final GameController c;
  @override
  State<_DailyPanel> createState() => _DailyPanelState();
}

class _DailyPanelState extends State<_DailyPanel> {
  String? _msg;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final now = DateTime.now();
    final pending = DailyReward.pending(c.store, now);
    final today = DailyReward.dayToClaim(c.store, now);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(tr('daily_streak'), style: rubik(22, weight: 800, letterSpacing: 2, shadows: glow(Palette.gold, 12))),
      const SizedBox(height: 4),
      Text(tr('daily_info'),
          textAlign: TextAlign.center, style: rubik(13, color: Palette.text.withValues(alpha: 0.6))),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
        for (var d = 1; d <= 7; d++) _dayTile(d, today, pending),
      ]),
      const SizedBox(height: 16),
      if (_msg != null)
        Text(_msg!, textAlign: TextAlign.center, style: rubik(16, weight: 800, color: Palette.gold, shadows: glow(Palette.gold, 10))),
      if (pending)
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Palette.gold,
            foregroundColor: Palette.bg,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          ),
          onPressed: () {
            final (coins, skin) = DailyReward.claim(c.store, now);
            c.audio.celebrate();
            c.haptics.celebration();
            c.changed();
            setState(() => _msg = tr('coins_won', {'n': coins}) + (skin != null ? '\n${tr('special_skin', {'s': Shop.byId(skin).label})}' : ''));
          },
          child: Text(tr('claim_day', {'n': today}), style: rubik(17, weight: 800, color: Palette.bg)),
        )
      else
        _close(context, tr('come_back')),
    ]);
  }

  Widget _dayTile(int d, int today, bool pending) {
    final claimed = d < today || (d == today && !pending);
    final isToday = d == today && pending;
    final special = d == 7;
    final color = special ? Palette.pink : Palette.gold;
    return Container(
      width: special ? 120 : 70,
      height: 82,
      decoration: BoxDecoration(
        color: isToday ? color.withValues(alpha: 0.18) : Colors.white.withValues(alpha: claimed ? 0.03 : 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isToday ? color : Colors.white.withValues(alpha: 0.12), width: isToday ? 2 : 1),
        boxShadow: isToday ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 14)] : null,
      ),
      child: Opacity(
        opacity: claimed ? 0.4 : 1,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(tr('day', {'n': d}), style: rubik(12, weight: 800, color: Palette.text.withValues(alpha: 0.7))),
          const SizedBox(height: 4),
          if (claimed)
            const Icon(Icons.check_rounded, color: Palette.cyan)
          else
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${DailyReward.coinsForDay(d)}', style: rubik(17, weight: 800, color: Palette.gold)),
              const SizedBox(width: 3),
              const CoinIcon(size: 13),
            ]),
          if (special) Text(tr('plus_aurora'), style: rubik(11, weight: 800, color: Palette.pink)),
        ]),
      ),
    );
  }
}

// =====================================================================
//  Selector de idioma
// =====================================================================

Future<void> showLanguages(BuildContext context, GameController c) {
  c.audio.click();
  Widget option(String code, String label) {
    final selected = c.store.lang == code;
    return ListTile(
      dense: true,
      onTap: () {
        c.setLanguage(code);
        Navigator.of(context).pop();
      },
      title: Text(label, style: rubik(16, weight: selected ? 800 : 500, color: selected ? Palette.cyan : Palette.text)),
      trailing: selected ? const Icon(Icons.check_rounded, color: Palette.cyan) : null,
    );
  }

  return _panel(
    context,
    Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.language_rounded, color: Palette.cyan, size: 36),
      const SizedBox(height: 6),
      Text(tr('language'), style: rubik(22, weight: 800, shadows: glow(Palette.cyan, 12))),
      const SizedBox(height: 10),
      Flexible(
        child: SingleChildScrollView(
          child: Column(children: [
            option('', tr('auto_lang')),
            for (final code in L.codes) option(code, L.names[code]!),
          ]),
        ),
      ),
      _close(context),
    ]),
  );
}

// =====================================================================
//  Aviso anti-trampas
// =====================================================================

class CheatWarning extends StatelessWidget {
  const CheatWarning(this.c, {super.key});
  final GameController c;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.75),
          alignment: Alignment.center,
          child: Container(
            margin: const EdgeInsets.all(30),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF17123A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Palette.pink.withValues(alpha: 0.6)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.gpp_bad_rounded, color: Palette.pink, size: 48),
              const SizedBox(height: 10),
              Text(tr('cheat_title'), textAlign: TextAlign.center, style: rubik(22, weight: 800, color: Palette.pink)),
              const SizedBox(height: 8),
              Text(tr('cheat_body'),
                  textAlign: TextAlign.center, style: rubik(14, color: Palette.text.withValues(alpha: 0.75))),
              const SizedBox(height: 14),
              TextButton(
                onPressed: c.dismissCheatWarning,
                child: Text(tr('ok'), style: rubik(16, weight: 800, color: Palette.cyan)),
              ),
            ]),
          ),
        ),
      );
}

// =====================================================================
//  Aviso de juego responsable
// =====================================================================

class BreakReminder extends StatelessWidget {
  const BreakReminder(this.c, {super.key});
  final GameController c;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.6),
          alignment: Alignment.center,
          child: Container(
            margin: const EdgeInsets.all(30),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF17123A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Palette.cyan.withValues(alpha: 0.35)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.self_improvement_rounded, color: Palette.cyan, size: 44),
              const SizedBox(height: 10),
              Text(tr('break_title'),
                  textAlign: TextAlign.center, style: rubik(20, weight: 800)),
              const SizedBox(height: 8),
              Text(tr('break_body'),
                  textAlign: TextAlign.center, style: rubik(14, color: Palette.text.withValues(alpha: 0.7))),
              const SizedBox(height: 14),
              TextButton(
                onPressed: c.dismissBreak,
                child: Text(tr('close'), style: rubik(16, weight: 800, color: Palette.cyan)),
              ),
            ]),
          ),
        ),
      );
}
