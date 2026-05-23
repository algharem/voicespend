// lib/core/extensions/navigation_extensions.dart
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

extension SafeNavigation on BuildContext {
  /// Safe pop with mounted check + post-frame deferral
  void safePop<T extends Object?>([T? result]) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) pop(result);
    });
  }

  /// Safe go-to route with mounted check
  void safeGo(String location, {Object? extra}) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) go(location, extra: extra);
    });
  }
}
