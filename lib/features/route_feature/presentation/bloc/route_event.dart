part of 'route_bloc.dart';

sealed class RouteEvent {}

final class RouteLoadRequested extends RouteEvent {
  RouteLoadRequested({this.rebuild = false, this.silent = false});

  final bool rebuild;

  /// Refresh in the background: keep showing the current route instead of a
  /// full-screen spinner (used after stop updates and pull-to-refresh).
  final bool silent;
}

/// Re-optimize the remaining stops starting at the driver's position.
final class RouteReoptimizeRequested extends RouteEvent {
  RouteReoptimizeRequested({this.lat, this.lng});

  final double? lat;
  final double? lng;
}

final class RouteStopArrived extends RouteEvent {
  RouteStopArrived(this.stopId);
  final int stopId;
}

final class RouteStopCompleted extends RouteEvent {
  RouteStopCompleted(this.stopId);
  final int stopId;
}

final class RouteStopFailed extends RouteEvent {
  RouteStopFailed(this.stopId, {this.reason = ''});
  final int stopId;
  final String reason;
}

final class RouteStopSkipped extends RouteEvent {
  RouteStopSkipped(this.stopId);
  final int stopId;
}

final class RouteStopIncluded extends RouteEvent {
  RouteStopIncluded(this.stopId);
  final int stopId;
}
