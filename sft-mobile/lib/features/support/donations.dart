import 'package:flutter/foundation.dart';

/// Whether "Buy me a coffee" (the tip jar) is offered. It is hidden on Apple
/// platforms, so the App Store build has no donation entry point at all.
bool get donationsEnabled =>
    defaultTargetPlatform != TargetPlatform.iOS &&
    defaultTargetPlatform != TargetPlatform.macOS;
