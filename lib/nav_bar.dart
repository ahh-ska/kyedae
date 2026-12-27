import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'device.dart';
import 'theme/shapes.dart';

/// Floating pill bar. [index]: 0 home, 1 progress, 2 settings.
class NavPill extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const NavPill({super.key, required this.index, required this.onTap});

  static const _items = [
    ('Home', Symbols.home),
    ('Progress', Symbols.monitoring),
    ('Settings', Symbols.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: cardFill(context, c.surfaceContainerHighest),
      elevation: 6,
      shape: StadiumBorder(side: cardSide(context)),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
          for (final (i, (label, icon)) in _items.indexed)
            IconButton(
              tooltip: label,
              isSelected: i == index,
              style: IconButton.styleFrom(
                  fixedSize: Size(i == index ? 80 : 48, 48),
                  backgroundColor:
                      i == index
                          ? c.primary
                          : Theme.of(context).brightness == Brightness.light
                              ? c.surfaceContainer
                              : c.surfaceContainerHigh,
                  foregroundColor:
                      i == index ? c.onPrimary : c.onSurfaceVariant,
                  shape: i == index ? const StadiumBorder() : Shapes.clover),
              onPressed: i == index ? () {} : buzz(() => onTap(i)),
              icon: Icon(icon, fill: i == index ? 1 : 0),
            ),
        ]),
      ),
    );
  }
}
