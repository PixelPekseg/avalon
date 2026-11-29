import 'package:flutter/material.dart';

/// Screen size handling.
///
/// The screens are designed for a phone held upright (about 390 × 780
/// logical pixels). On other screens the whole UI is scaled uniformly, so it
/// keeps its proportions:
/// - phones: by width, a little smaller on narrow and larger on wide phones;
/// - tablets and laptops: up to 1.6×, as far as both width and height allow.
///
/// The background always fills the window; the content is kept to a readable
/// column width ([contentMaxWidth]) in the middle.
abstract final class Responsive {
  static const double designWidth = 390;
  static const double designHeight = 780;

  /// Narrower than this counts as a phone.
  static const double phoneBreakpoint = 600;

  /// Widest content column, in scaled logical pixels.
  static const double contentMaxWidth = 600;

  static double scaleFor(Size size) {
    if (size.isEmpty) return 1;
    if (size.width < phoneBreakpoint) {
      // Phone browsers have toolbars that eat into the height, so phones
      // scale by width only.
      return (size.width / designWidth).clamp(0.9, 1.15);
    }
    // Tablets and laptops scale by the tighter of the two dimensions, using
    // a wider design width since the content may use more room there.
    final byWidth = size.width / phoneBreakpoint;
    final byHeight = size.height / designHeight;
    return (byWidth < byHeight ? byWidth : byHeight).clamp(1.0, 1.6);
  }
}

/// Scales everything below it by [Responsive.scaleFor] of the available
/// space. Widgets below see the smaller "logical" screen in [MediaQuery].
class AdaptiveScale extends StatelessWidget {
  const AdaptiveScale({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final scale = Responsive.scaleFor(size);
        if (scale == 1) return child;

        final media = MediaQuery.of(context);
        final logical = size / scale;
        return FittedBox(
          fit: BoxFit.fill,
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: logical.width,
            height: logical.height,
            child: MediaQuery(
              data: media.copyWith(
                size: logical,
                padding: media.padding / scale,
                viewPadding: media.viewPadding / scale,
                viewInsets: media.viewInsets / scale,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Centers [child] horizontally and gives it the content column width.
/// The child gets tight constraints, as if it filled the space itself.
class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < Responsive.contentMaxWidth
            ? constraints.maxWidth
            : Responsive.contentMaxWidth;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
            child: child,
          ),
        );
      },
    );
  }
}
