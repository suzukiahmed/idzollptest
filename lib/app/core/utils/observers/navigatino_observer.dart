import 'package:flutter/material.dart';

class NavigationObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is MaterialPageRoute) {
      print('Navigated to: ${route.builder.runtimeType}');
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is MaterialPageRoute) {
      print('Popped from: ${route.builder.runtimeType}');
    }
  }
}
