import 'package:recycleorigindriver/features/route_feature/data/models/driver_route.dart';

/// Result of GET /driver/route/today (route may be absent).
class TodayRouteResult {
  const TodayRouteResult({
    this.route,
    this.emptyMessage,
    this.building = false,
    this.retryAfterSeconds = 3,
  });

  final DriverRoute? route;
  final String? emptyMessage;

  /// The backend is building today's first route in the background; ask
  /// again after [retryAfterSeconds].
  final bool building;
  final int retryAfterSeconds;

  bool get hasRoute => route != null && route!.stops.isNotEmpty;
}
