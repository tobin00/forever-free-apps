import 'package:flutter/widgets.dart';

/// Keeps a screen's content at a readable width on tablets and in landscape:
/// full width on phones, centered and capped at [maxWidth] on wider screens.
/// The child still fills the available height.
class ContentWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ContentWidth({super.key, required this.child, this.maxWidth = 640});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: child,
        ),
      ),
    );
  }
}
