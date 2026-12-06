
import 'package:flutter/material.dart';
import 'package:gcmarket/services/ad_manager.dart';

class AdNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    InterstitialAdManager().showAdIfNeeded();
  }
}
