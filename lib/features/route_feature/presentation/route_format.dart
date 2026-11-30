import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:recycleorigindriver/features/route_feature/data/models/driver_route.dart';
import 'package:recycleorigindriver/l10n/app_localizations.dart';

/// "850 m" / "12.4 km".
String formatRouteDistance(AppLocalizations l10n, int meters) {
  if (meters < 1000) {
    return l10n.routeDistanceM(meters);
  }
  final km = meters / 1000;
  return l10n.routeDistanceKm(
    km >= 100 ? km.round().toString() : km.toStringAsFixed(1),
  );
}

/// "12 min" / "1 h 05 min".
String formatRouteDuration(AppLocalizations l10n, int seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 60) {
    return l10n.routeDurationMin(minutes < 1 ? 1 : minutes);
  }
  return l10n.routeDurationHourMin(minutes ~/ 60, minutes % 60);
}

/// Leg line for a stop ("2.1 km · 6 min drive"), or null when unknown.
String? formatStopLeg(AppLocalizations l10n, RouteStop stop) {
  if (stop.legDistanceM <= 0 && stop.legDurationS <= 0) {
    return null;
  }
  return l10n.routeLegSummary(
    formatRouteDistance(l10n, stop.legDistanceM),
    formatRouteDuration(l10n, stop.legDurationS),
  );
}

/// Marker / accent color for a stop status (matches StopStatusChip).
Color routeStopStatusColor(String status) {
  return switch (status) {
    'arrived' => Colors.orange,
    'completed' => Colors.green,
    'failed' => Colors.red,
    'skipped' => Colors.grey,
    _ => Colors.blueGrey,
  };
}

/// Straight-line meters between the device and a stop.
double metersTo(LatLng from, RouteStop stop) {
  const d = Distance();
  return d.as(LengthUnit.Meter, from, LatLng(stop.lat, stop.lng));
}
