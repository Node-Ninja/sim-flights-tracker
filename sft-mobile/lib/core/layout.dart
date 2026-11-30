import 'package:flutter/widgets.dart';

/// Below this shortest side the app keeps its phone layouts, in any rotation.
const tabletShortestSide = 600.0;

/// Content this wide gets the landscape tablet layouts; narrower tablets
/// (portrait, small landscape) get the two-pane variants.
const tabletWideContent = 860.0;

extension AppLayout on BuildContext {
  /// Tablets get the navigation rail and their own screen layouts.
  bool get isTablet =>
      MediaQuery.sizeOf(this).shortestSide >= tabletShortestSide;
}

/// [AppLayout.isTablet] for code that runs outside the widget tree.
bool get viewIsTablet {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  return view.physicalSize.shortestSide / view.devicePixelRatio >=
      tabletShortestSide;
}

/// Marks a screen as shown in a pane beside its menu, not pushed as a page,
/// so it has nothing to go back to.
class EmbeddedPane extends InheritedWidget {
  const EmbeddedPane({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EmbeddedPane>() != null;

  @override
  bool updateShouldNotify(EmbeddedPane oldWidget) => false;
}
