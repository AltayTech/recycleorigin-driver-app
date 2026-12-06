import 'package:latlong2/latlong.dart';

import 'package:recycleorigindriver/core/utils/polyline.dart';

/// Today's optimized driver route from GET /driver/route/today.
class DriverRoute {
  const DriverRoute({
    required this.routeId,
    required this.generatedAt,
    required this.algorithm,
    required this.depot,
    required this.stops,
    this.reportedStart,
    this.geometry,
    this.totalDistanceM = 0,
    this.totalDurationS = 0,
    this.degraded = false,
    this.refreshing = false,
  });

  factory DriverRoute.fromJson(Map<String, dynamic> json) {
    final stopsJson = json['stops'] as List<dynamic>? ?? [];
    final dynamic rawId = json['route_id'];
    final int routeId = rawId is num ? rawId.toInt() : 0;
    final depot = RouteDepot.fromJson(
      json['depot'] as Map<String, dynamic>? ?? {},
    );
    final startJson = json['start'] as Map<String, dynamic>?;
    final geometry = json['geometry'] as String?;
    return DriverRoute(
      routeId: routeId,
      generatedAt:
          DateTime.tryParse(json['generated_at'] as String? ?? '') ??
          DateTime.now(),
      algorithm: json['algorithm'] as String? ?? '',
      depot: depot,
      reportedStart: startJson == null ? null : RouteDepot.fromJson(startJson),
      geometry: (geometry == null || geometry.isEmpty) ? null : geometry,
      totalDistanceM: (json['total_distance_m'] as num?)?.toInt() ?? 0,
      totalDurationS: (json['total_duration_s'] as num?)?.toInt() ?? 0,
      degraded: json['degraded'] as bool? ?? false,
      refreshing: json['refreshing'] as bool? ?? false,
      stops: stopsJson
          .map((e) => RouteStop.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final int routeId;
  final DateTime generatedAt;
  final String algorithm;

  /// Legacy name for [start] (older backends send only `depot`).
  final RouteDepot depot;

  /// `start` as sent by newer backends.
  final RouteDepot? reportedStart;
  final List<RouteStop> stops;

  /// Encoded road path (polyline6) from [start] through the open stops.
  final String? geometry;
  final int totalDistanceM;
  final int totalDurationS;

  /// Set by the backend when the optimizer was unavailable and a simple
  /// fallback ordered the stops.
  final bool degraded;

  /// An updated route is being built in the background; this one stays
  /// valid until it is ready.
  final bool refreshing;

  /// Where the optimized path begins (driver position when it was built).
  RouteDepot get start => reportedStart ?? depot;

  /// Road path points; empty when the backend had no road data.
  List<LatLng> get roadPath => decodePolyline(geometry);

  /// True when the order came from the greedy fallback (optimizer offline).
  bool get isFallbackOrder =>
      degraded || algorithm == 'nearest_neighbor_fallback';

  /// The next stop to drive to: first arrived/pending planned stop by
  /// sequence; falls back to unassigned open stops.
  RouteStop? get nextStop {
    final open = stops.where((s) => s.isOpen).toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    for (final s in open) {
      if (!s.unassigned) return s;
    }
    return open.isEmpty ? null : open.first;
  }

  /// Open stops after [nextStop] in visit order.
  List<RouteStop> get upcomingStops {
    final next = nextStop;
    final open = stops.where((s) => s.isOpen && !s.unassigned).toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    if (next == null) return open;
    return open.where((s) => s.stopId != next.stopId).toList();
  }

  /// Stops the optimizer could not fit (time window, capacity, no road).
  List<RouteStop> get unassignedStops =>
      stops.where((s) => s.unassigned && s.isOpen).toList();

  /// Sum of leg distances still ahead (open planned stops).
  int get remainingDistanceM => stops
      .where((s) => s.isOpen && !s.unassigned)
      .fold(0, (sum, s) => sum + s.legDistanceM);

  /// Sum of leg travel times still ahead (open planned stops).
  int get remainingDurationS => stops
      .where((s) => s.isOpen && !s.unassigned)
      .fold(0, (sum, s) => sum + s.legDurationS);
}

class RouteDepot {
  const RouteDepot({required this.lat, required this.lng, this.address});

  factory RouteDepot.fromJson(Map<String, dynamic> json) {
    return RouteDepot(
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
      address: json['address'] as String?,
    );
  }

  final double lat;
  final double lng;
  final String? address;

  bool get isValid => !(lat == 0 && lng == 0);
}

class RouteStop {
  const RouteStop({
    required this.stopId,
    required this.sequence,
    required this.requestId,
    required this.customer,
    required this.lat,
    required this.lng,
    required this.address,
    required this.status,
    this.plannedArrival,
    this.plannedDeparture,
    this.windowStart,
    this.windowEnd,
    this.items = const <String>[],
    this.weightKg = 0,
    this.unassigned = false,
    this.legDistanceM = 0,
    this.legDurationS = 0,
  });

  factory RouteStop.fromJson(Map<String, dynamic> json) {
    final cust = json['customer'] as Map<String, dynamic>? ?? {};
    final demand = json['demand'] as Map<String, dynamic>? ?? {};
    final itemsRaw = demand['items'] as List<dynamic>? ?? [];
    final tw = json['time_window'] as Map<String, dynamic>?;
    return RouteStop(
      stopId: (json['stop_id'] as num?)?.toInt() ?? 0,
      sequence: (json['sequence'] as num?)?.toInt() ?? 0,
      requestId: (json['request_id'] as num?)?.toInt() ?? 0,
      customer: RouteCustomer(
        name: cust['name'] as String? ?? '',
        phone: cust['phone'] as String? ?? '',
      ),
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
      address: json['address'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      plannedArrival: _parse(json['planned_arrival'] as String?),
      plannedDeparture: _parse(json['planned_departure'] as String?),
      windowStart: _parse(tw?['start'] as String?),
      windowEnd: _parse(tw?['end'] as String?),
      items: itemsRaw.map((e) => e.toString()).toList(),
      weightKg: (demand['weight_kg'] as num?)?.toDouble() ?? 0,
      unassigned: json['unassigned'] as bool? ?? false,
      legDistanceM: (json['leg_distance_m'] as num?)?.toInt() ?? 0,
      legDurationS: (json['leg_duration_s'] as num?)?.toInt() ?? 0,
    );
  }

  static DateTime? _parse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  final int stopId;
  final int sequence;
  final int requestId;
  final RouteCustomer customer;
  final double lat;
  final double lng;
  final String address;
  final String status;
  final DateTime? plannedArrival;
  final DateTime? plannedDeparture;

  /// Customer's chosen pickup slot, when known.
  final DateTime? windowStart;
  final DateTime? windowEnd;
  final List<String> items;
  final double weightKg;

  /// The optimizer could not fit this stop into the plan.
  final bool unassigned;

  /// Road travel to this stop from the previous point (0 when unknown).
  final int legDistanceM;
  final int legDurationS;

  /// Still to be visited (pending or arrived).
  bool get isOpen => status == 'pending' || status == 'arrived';
}

class RouteCustomer {
  const RouteCustomer({required this.name, required this.phone});

  final String name;
  final String phone;
}
