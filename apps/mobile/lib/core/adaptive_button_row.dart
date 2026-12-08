import 'package:flutter/widgets.dart';

/// Buttons side by side, sharing the width equally — or stacked full width
/// when the row is too narrow for the reader's text size, so a label never
/// wraps a letter at a time inside a squeezed button.
class AdaptiveButtonRow extends StatelessWidget {
  const AdaptiveButtonRow({
    super.key,
    required this.children,
    this.gap = 10,
    this.breakpoint = 150,
  });

  final List<Widget> children;
  final double gap;

  /// The width each button needs at default text size before they stack.
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return LayoutBuilder(
      builder: (context, constraints) {
        final perButton =
            (constraints.maxWidth - gap * (children.length - 1)) /
            children.length;
        final stacked = children.length > 1 && perButton < breakpoint * scale;
        if (stacked) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                children[i],
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(child: children[i]),
            ],
          ],
        );
      },
    );
  }
}
