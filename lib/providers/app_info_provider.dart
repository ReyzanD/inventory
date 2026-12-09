import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Build version of the running app (e.g. `1.2.0` from `pubspec.yaml`).
///
/// Overridden once in `main.dart` with the value reported by the platform, so
/// the UI never hardcodes a version number that goes stale after each release.
final appVersionProvider = Provider<String>((ref) => '');
