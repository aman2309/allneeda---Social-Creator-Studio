import 'package:flutter/material.dart';

/// GlobalKeys for the 5 targets of the first-run home feed coach-mark tour:
/// scroll hint, Follow button, tab bar, Trending tab, and the "+" create
/// button. Owned by the navigation shell so it can be threaded down into
/// both the dashboard feed and the bottom navigation bar.
class HomeTourKeys {
  HomeTourKeys()
    : headerBarKey = GlobalKey(),
      exploreTabKey = GlobalKey(),
      trendingTabKey = GlobalKey(),
      followButtonKey = GlobalKey(),
      scrollHintKey = GlobalKey(),
      createButtonKey = GlobalKey();

  final GlobalKey headerBarKey;
  final GlobalKey exploreTabKey;
  final GlobalKey trendingTabKey;
  final GlobalKey followButtonKey;
  final GlobalKey scrollHintKey;
  final GlobalKey createButtonKey;
}
