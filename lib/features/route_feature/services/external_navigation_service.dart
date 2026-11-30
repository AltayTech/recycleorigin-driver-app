import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

typedef CanLaunchFn = Future<bool> Function(Uri uri);
typedef LaunchFn = Future<bool> Function(Uri uri);

/// Which external app a [NavTarget] opens.
enum NavApp { google, waze, apple, geo, browser }

/// A coordinate to navigate to.
typedef NavPoint = ({double lat, double lng});

/// Launches external map apps for turn-by-turn navigation.
///
/// App detection uses each app's own URL scheme (an `https` link is always
/// "launchable", so it cannot tell whether an app is installed). The schemes
/// must be declared in AndroidManifest `<queries>` and iOS
/// `LSApplicationQueriesSchemes`.
class ExternalNavigationService {
  ExternalNavigationService({
    CanLaunchFn? canLaunch,
    LaunchFn? launch,
    TargetPlatform? platform,
  }) : _canLaunch = canLaunch ?? canLaunchUrl,
       _launch =
           launch ??
           ((uri) => launchUrl(uri, mode: LaunchMode.externalApplication)),
       _platform = platform ?? defaultTargetPlatform;

  static const prefKey = 'route_nav_preferred_app';

  /// Google Maps URLs accept at most 9 waypoints besides the destination.
  static const maxGoogleWaypoints = 9;

  final CanLaunchFn _canLaunch;
  final LaunchFn _launch;
  final TargetPlatform _platform;

  bool get _isIos => _platform == TargetPlatform.iOS;

  static Uri googleWebUri(double lat, double lng) => Uri.parse(
    'https://www.google.com/maps/dir/?api=1'
    '&destination=$lat,$lng&travelmode=driving',
  );

  /// Candidate targets for this platform, before install detection.
  List<NavTarget> candidates({
    required double lat,
    required double lng,
    String label = '',
  }) {
    final web = googleWebUri(lat, lng);
    final encoded = Uri.encodeComponent(label);
    return <NavTarget>[
      NavTarget(
        app: NavApp.google,
        uri: web,
        nativeUri: _isIos
            ? Uri.parse(
                'comgooglemaps://?daddr=$lat,$lng&directionsmode=driving',
              )
            : Uri.parse('google.navigation:q=$lat,$lng&mode=d'),
      ),
      NavTarget(
        app: NavApp.waze,
        uri: Uri.parse('https://waze.com/ul?ll=$lat,$lng&navigate=yes'),
        nativeUri: Uri.parse('waze://?ll=$lat,$lng&navigate=yes'),
      ),
      if (_isIos)
        NavTarget(
          app: NavApp.apple,
          uri: Uri.parse('https://maps.apple.com/?daddr=$lat,$lng&dirflg=d'),
          alwaysAvailable: true,
        )
      else
        NavTarget(
          app: NavApp.geo,
          uri: Uri.parse('geo:$lat,$lng?q=$lat,$lng($encoded)'),
          nativeUri: Uri.parse('geo:$lat,$lng?q=$lat,$lng($encoded)'),
        ),
    ];
  }

  /// Installed navigation apps; always non-empty (browser fallback last).
  Future<List<NavTarget>> availableTargets({
    required double lat,
    required double lng,
    String label = '',
  }) async {
    final out = <NavTarget>[];
    for (final t in candidates(lat: lat, lng: lng, label: label)) {
      if (t.alwaysAvailable) {
        out.add(t);
        continue;
      }
      final native = t.nativeUri;
      if (native != null && await _safeCanLaunch(native)) {
        out.add(t);
      }
    }
    if (!out.any((t) => t.app == NavApp.google)) {
      out.add(NavTarget(app: NavApp.browser, uri: googleWebUri(lat, lng)));
    }
    return out;
  }

  Future<bool> _safeCanLaunch(Uri uri) async {
    try {
      return await _canLaunch(uri);
    } on Object {
      return false;
    }
  }

  Future<bool> _safeLaunch(Uri uri) async {
    try {
      return await _launch(uri);
    } on Object {
      return false;
    }
  }

  /// Opens [target]; falls back to its web link. Saves it as preferred when
  /// [remember] is true. Returns false when nothing could be opened.
  Future<bool> launch(NavTarget target, {bool remember = false}) async {
    var ok = false;
    final native = target.nativeUri;
    if (native != null) {
      ok = await _safeLaunch(native);
    }
    if (!ok) {
      ok = await _safeLaunch(target.uri);
    }
    if (ok && remember) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefKey, target.app.name);
    }
    return ok;
  }

  Future<NavApp?> preferredApp() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefKey);
    for (final app in NavApp.values) {
      if (app.name == raw) return app;
    }
    return null;
  }

  Future<void> clearPreferredApp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefKey);
  }

  /// The remembered app's target for this destination, if still installed.
  Future<NavTarget?> preferredTarget({
    required double lat,
    required double lng,
    String label = '',
  }) async {
    final app = await preferredApp();
    if (app == null) return null;
    final targets = await availableTargets(lat: lat, lng: lng, label: label);
    for (final t in targets) {
      if (t.app == app) return t;
    }
    return null;
  }

  /// Google Maps directions through [points] in order (last = destination).
  /// Only the first [maxGoogleWaypoints] + 1 points are used.
  static Uri googleMultiStopUri(List<NavPoint> points) {
    assert(points.isNotEmpty, 'need at least one point');
    final used = points.take(maxGoogleWaypoints + 1).toList();
    final dest = used.last;
    final waypoints = used
        .sublist(0, used.length - 1)
        .map((p) => '${p.lat},${p.lng}')
        .join('|');
    final params = <String, String>{
      'api': '1',
      'destination': '${dest.lat},${dest.lng}',
      'travelmode': 'driving',
      if (waypoints.isNotEmpty) 'waypoints': waypoints,
    };
    return Uri.https('www.google.com', '/maps/dir/', params);
  }

  Future<bool> launchMultiStop(List<NavPoint> points) {
    if (points.isEmpty) return Future.value(false);
    return _safeLaunch(googleMultiStopUri(points));
  }
}

class NavTarget {
  const NavTarget({
    required this.app,
    required this.uri,
    this.nativeUri,
    this.alwaysAvailable = false,
  });

  final NavApp app;

  /// Web / universal link (fallback).
  final Uri uri;

  /// App-specific scheme, used for detection and preferred launch.
  final Uri? nativeUri;

  /// Built into the OS (Apple Maps on iOS).
  final bool alwaysAvailable;

  /// Stable id (kept for older callers).
  String get id => app.name;
}
