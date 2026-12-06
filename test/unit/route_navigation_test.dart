import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recycleorigindriver/core/utils/polyline.dart';
import 'package:recycleorigindriver/features/route_feature/data/models/driver_route.dart';
import 'package:recycleorigindriver/features/route_feature/data/repositories/route_repository.dart';
import 'package:recycleorigindriver/features/route_feature/services/external_navigation_service.dart';

RouteStop _stop(int id, int seq, String status, {bool unassigned = false}) {
  return RouteStop(
    stopId: id,
    sequence: seq,
    requestId: id,
    customer: const RouteCustomer(name: '', phone: ''),
    lat: 41 + id / 100,
    lng: 29,
    address: 'Stop $id',
    status: status,
    unassigned: unassigned,
    legDistanceM: 1000,
    legDurationS: 120,
  );
}

DriverRoute _route(List<RouteStop> stops) => DriverRoute(
  routeId: 1,
  generatedAt: DateTime.utc(2026),
  algorithm: 'ortools_vrptw',
  depot: const RouteDepot(lat: 41, lng: 29),
  stops: stops,
);

void main() {
  group('decodePolyline', () {
    test('decodes polyline6 points', () {
      // Two points (38.5, -120.2) and (40.7, -120.95) encoded at precision 6.
      const encoded = '_izlhA~rlgdF_{geC~ywl@';
      final pts = decodePolyline(encoded);
      expect(pts, hasLength(2));
      expect(pts[0].latitude, closeTo(38.5, 1e-6));
      expect(pts[0].longitude, closeTo(-120.2, 1e-6));
      expect(pts[1].latitude, closeTo(40.7, 1e-6));
      expect(pts[1].longitude, closeTo(-120.95, 1e-6));
    });

    test('empty or malformed input yields no points', () {
      expect(decodePolyline(null), isEmpty);
      expect(decodePolyline(''), isEmpty);
      expect(decodePolyline('_'), isEmpty);
    });
  });

  group('DriverRoute', () {
    test('nextStop skips visited and unassigned stops', () {
      final route = _route(<RouteStop>[
        _stop(1, 1, 'completed'),
        _stop(2, 2, 'failed'),
        _stop(4, 4, 'pending', unassigned: true),
        _stop(3, 3, 'arrived'),
        _stop(5, 5, 'pending'),
      ]);
      expect(route.nextStop?.stopId, 3);
      expect(route.upcomingStops.map((s) => s.stopId), <int>[5]);
      expect(route.unassignedStops.map((s) => s.stopId), <int>[4]);
      expect(route.remainingDistanceM, 2000);
    });

    test('nextStop falls back to unassigned, then null', () {
      expect(
        _route(<RouteStop>[_stop(1, 1, 'pending', unassigned: true)])
            .nextStop
            ?.stopId,
        1,
      );
      expect(_route(<RouteStop>[_stop(1, 1, 'completed')]).nextStop, isNull);
    });

    test('parses new backend fields and keeps depot compatibility', () {
      final result = RouteRepository.parseTodayRoute(<String, dynamic>{
        'route_id': 9,
        'algorithm': 'nearest_neighbor_fallback',
        'depot': <String, dynamic>{'lat': 41.0, 'lng': 29.0},
        'start': <String, dynamic>{'lat': 40.5, 'lng': 28.5},
        'geometry': '_izlhA~rlgdF_{geC~ywl@',
        'total_distance_m': 5000,
        'stops': <dynamic>[
          <String, dynamic>{
            'stop_id': 1,
            'sequence': 1,
            'status': 'pending',
            'unassigned': true,
            'leg_distance_m': 700,
            'leg_duration_s': 90,
            'time_window': <String, dynamic>{
              'start': '2026-11-26T06:00:00Z',
              'end': '2026-11-26T09:00:00Z',
            },
          },
        ],
      });
      final route = result.route!;
      expect(route.start.lat, 40.5);
      expect(route.roadPath, hasLength(2));
      expect(route.isFallbackOrder, isTrue);
      expect(route.stops.single.unassigned, isTrue);
      expect(route.stops.single.legDistanceM, 700);
      expect(route.stops.single.windowEnd, DateTime.utc(2026, 11, 26, 9));
    });

    test('degraded flag from backend marks fallback order', () {
      final route = DriverRoute.fromJson(<String, dynamic>{
        'route_id': 2,
        'algorithm': 'some_future_fallback',
        'degraded': true,
        'depot': <String, dynamic>{'lat': 41.0, 'lng': 29.0},
        'stops': <dynamic>[],
      });
      expect(route.degraded, isTrue);
      expect(route.isFallbackOrder, isTrue);
      final optimized = DriverRoute.fromJson(<String, dynamic>{
        'route_id': 3,
        'algorithm': 'ortools_vrptw',
        'depot': <String, dynamic>{'lat': 41.0, 'lng': 29.0},
      });
      expect(optimized.isFallbackOrder, isFalse);
    });

    test('older payload without start uses depot', () {
      final route = RouteRepository.parseTodayRoute(<String, dynamic>{
        'route_id': 1,
        'depot': <String, dynamic>{'lat': 41.2, 'lng': 29.1},
        'stops': <dynamic>[
          <String, dynamic>{'stop_id': 1, 'sequence': 1},
        ],
      }).route!;
      expect(route.start.lat, 41.2);
      expect(route.roadPath, isEmpty);
    });
  });

  group('ExternalNavigationService', () {
    test('lists only apps whose native scheme resolves', () async {
      final svc = ExternalNavigationService(
        platform: TargetPlatform.android,
        canLaunch: (uri) async => uri.scheme == 'waze',
      );
      final targets = await svc.availableTargets(lat: 41, lng: 29);
      expect(targets.map((t) => t.app), <NavApp>[NavApp.waze, NavApp.browser]);
    });

    test('iOS always offers Apple Maps and uses comgooglemaps', () async {
      final svc = ExternalNavigationService(
        platform: TargetPlatform.iOS,
        canLaunch: (uri) async => uri.scheme == 'comgooglemaps',
      );
      final targets = await svc.availableTargets(lat: 41, lng: 29);
      expect(targets.map((t) => t.app), <NavApp>[NavApp.google, NavApp.apple]);
    });

    test('launch falls back to the web link', () async {
      final opened = <Uri>[];
      final svc = ExternalNavigationService(
        platform: TargetPlatform.android,
        launch: (uri) async {
          opened.add(uri);
          return uri.scheme == 'https';
        },
      );
      final google = svc.candidates(lat: 1, lng: 2).first;
      expect(await svc.launch(google), isTrue);
      expect(opened.map((u) => u.scheme), <String>[
        'google.navigation',
        'https',
      ]);
    });

    test('multi-stop link caps waypoints and ends at the last point', () {
      final pts = <NavPoint>[
        for (var i = 0; i < 15; i++) (lat: 41.0 + i, lng: 29.0),
      ];
      final uri = ExternalNavigationService.googleMultiStopUri(pts);
      expect(uri.queryParameters['destination'], '50.0,29.0');
      expect(uri.queryParameters['waypoints']!.split('|'), hasLength(9));
      expect(uri.queryParameters['travelmode'], 'driving');
    });
  });
}
