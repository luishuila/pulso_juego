import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../meta/shop.dart';
import '../theme/palette.dart';
import 'hud.dart';
import '../l10n/strings.dart';

/// Tienda de skins: punto, estela, fondo y sonido. Solo monedas del juego.
class ShopScreen extends StatefulWidget {
  const ShopScreen(this.c, {super.key});
  final GameController c;
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return DefaultTabController(
      length: SkinCategory.values.length,
      child: Scaffold(
        backgroundColor: Palette.bg,
        appBar: AppBar(
          backgroundColor: Palette.bg,
          foregroundColor: Palette.text,
          title: Text(tr('shop_title'), style: rubik(22, weight: 800, letterSpacing: 3)),
          actions: [Padding(padding: const EdgeInsets.only(right: 16), child: CoinCounter(c))],
          bottom: TabBar(
            indicatorColor: Palette.cyan,
            labelColor: Palette.cyan,
            unselectedLabelColor: Palette.text.withValues(alpha: 0.6),
            labelStyle: rubik(14, weight: 800),
            tabs: [for (final cat in SkinCategory.values) Tab(text: tr('cat_${cat.name}'))],
          ),
        ),
        body: TabBarView(children: [
          for (final cat in SkinCategory.values)
            GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.82,
              children: [for (final k in Shop.skins.where((s) => s.cat == cat)) _item(k)],
            ),
        ]),
      ),
    );
  }

  Widget _item(Skin k) {
    final c = widget.c;
    final s = c.store;
    final owned = Shop.owns(s, k);
    final inUse = Shop.selectedId(s, k.cat) == k.id;
    final canBuy = !owned && k.price > 0 && s.coins >= k.price;

    return GestureDetector(
      onTap: () {
        if (owned) {
          Shop.select(s, k);
          c.audio.click();
          c.changed();
        } else if (canBuy) {
          Shop.buy(s, k);
          c.changed();
          c.audio.celebrate();
          c.haptics.medium();
        } else {
          c.haptics.light();
        }
        setState(() {});
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: inUse ? Palette.cyan : Colors.white.withValues(alpha: 0.1),
            width: inUse ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Expanded(child: Center(child: _preview(k, owned))),
          Text(owned ? k.label : '???',
              textAlign: TextAlign.center, maxLines: 2, style: rubik(15, weight: 800)),
          const SizedBox(height: 8),
          if (inUse)
            Text(tr('in_use'), style: rubik(13, weight: 800, color: Palette.cyan))
          else if (owned)
            Text(tr('use'), style: rubik(13, weight: 800, color: Palette.text.withValues(alpha: 0.7)))
          else if (k.price < 0)
            Text(tr('streak7'), style: rubik(12, weight: 800, color: Palette.pink))
          else
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${k.price}',
                  style: rubik(16, weight: 800, color: canBuy ? Palette.gold : Palette.text.withValues(alpha: 0.4))),
              const SizedBox(width: 4),
              const CoinIcon(size: 15),
            ]),
        ]),
      ),
    );
  }

  /// Bloqueados en silueta: despierta el deseo de completar la colección.
  Widget _preview(Skin k, bool owned) {
    final color = owned ? k.color : Colors.white.withValues(alpha: 0.12);
    final IconData? icon = switch (k.cat) {
      SkinCategory.dot => null,
      SkinCategory.trail => Icons.auto_awesome_rounded,
      SkinCategory.theme => Icons.blur_circular_rounded,
      SkinCategory.sound => Icons.graphic_eq_rounded,
    };
    final gradient = k.id == 'dot_rainbow' && owned
        ? const SweepGradient(colors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.cyan, Colors.purple, Colors.red])
        : null;
    return Stack(alignment: Alignment.center, children: [
      Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: gradient == null ? color : null,
          gradient: gradient,
          boxShadow: owned ? [BoxShadow(color: k.color.withValues(alpha: 0.6), blurRadius: 22)] : null,
        ),
        child: icon != null ? Icon(icon, color: owned ? Palette.bg : Colors.transparent, size: 34) : null,
      ),
      if (!owned) Icon(Icons.lock_rounded, color: Colors.white.withValues(alpha: 0.5), size: 28),
    ]);
  }
}
