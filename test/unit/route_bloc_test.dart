import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recycleorigindriver/core/network/api_client.dart';
import 'package:recycleorigindriver/core/utils/result.dart';
import 'package:recycleorigindriver/features/route_feature/data/models/driver_route.dart';
import 'package:recycleorigindriver/features/route_feature/data/models/today_route_result.dart';
import 'package:recycleorigindriver/features/route_feature/data/repositories/route_repository.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/bloc/route_bloc.dart';

DriverRoute _route(String status) {
  return DriverRoute(
    routeId: 1,
    generatedAt: DateTime.utc(2026, 1, 1),
    algorithm: 'test',
    depot: const RouteDepot(lat: 0, lng: 0),
    stops: <RouteStop>[
      RouteStop(
        stopId: 1,
        sequence: 1,
        requestId: 1,
        customer: const RouteCustomer(name: 'A', phone: ''),
        lat: 0,
        lng: 0,
        address: 'addr',
        status: status,
      ),
    ],
  );
}

class _FakeRouteRepository extends RouteRepository {
  _FakeRouteRepository() : super(ApiClient());

  final List<int> skippedIds = <int>[];
  late DriverRoute current = _route('pending');

  @override
  Future<Result<TodayRouteResult>> fetchTodayRoute({
    bool rebuild = false,
  }) async {
    return Success(TodayRouteResult(route: current));
  }

  @override
  Future<Result<void>> markSkipped(int stopId) async {
    skippedIds.add(stopId);
    current = _route('skipped');
    return const Success(null);
  }
}

class _FailCompleteRepository extends _FakeRouteRepository {
  @override
  Future<Result<void>> markCompleted(int stopId) async {
    return const Failure('network down');
  }
}

/// Answers "building" [buildingCalls] times, then returns the route.
class _BuildingRepository extends _FakeRouteRepository {
  _BuildingRepository(this.buildingCalls);

  int buildingCalls;
  int calls = 0;

  @override
  Future<Result<TodayRouteResult>> fetchTodayRoute({
    bool rebuild = false,
  }) async {
    calls++;
    if (buildingCalls > 0) {
      buildingCalls--;
      return const Success(
        TodayRouteResult(building: true, retryAfterSeconds: 1),
      );
    }
    return Success(TodayRouteResult(route: current));
  }
}

void main() {
  blocTest<RouteBloc, RouteState>(
    'skip reloads today route as skipped',
    build: () => RouteBloc(_FakeRouteRepository()),
    act: (bloc) => bloc.add(RouteStopSkipped(1)),
    wait: const Duration(milliseconds: 20),
    verify: (bloc) {
      expect(bloc.state.status, RouteStatus.loaded);
      expect(bloc.state.route?.stops.single.status, 'skipped');
    },
  );

  blocTest<RouteBloc, RouteState>(
    'complete failure keeps route and surfaces actionError',
    build: () => RouteBloc(_FailCompleteRepository()),
    seed: () =>
        RouteState(status: RouteStatus.loaded, route: _route('pending')),
    act: (bloc) => bloc.add(RouteStopCompleted(1)),
    wait: const Duration(milliseconds: 20),
    verify: (bloc) {
      expect(bloc.state.actionError, 'network down');
      expect(bloc.state.busyStopId, isNull);
      expect(bloc.state.route?.stops.single.status, 'pending');
    },
  );

  test('fake repository records skip then reloads', () async {
    final repo = _FakeRouteRepository();
    final bloc = RouteBloc(repo);
    bloc.add(RouteStopSkipped(1));
    await bloc.stream.firstWhere((s) => s.status == RouteStatus.loaded);
    expect(repo.skippedIds, <int>[1]);
    expect(bloc.state.route?.stops.single.status, 'skipped');
    await bloc.close();
  });

  test('building route is polled until it is ready', () async {
    final repo = _BuildingRepository(2);
    final bloc = RouteBloc(repo, pollDelay: const Duration(milliseconds: 5));
    final states = <RouteStatus>[];
    final sub = bloc.stream.listen((s) => states.add(s.status));
    bloc.add(RouteLoadRequested());
    await bloc.stream
        .firstWhere((s) => s.status == RouteStatus.loaded)
        .timeout(const Duration(seconds: 2));
    expect(repo.calls, 3);
    expect(states.first, RouteStatus.loading);
    expect(states, contains(RouteStatus.building));
    // Polls are silent: no full-screen spinner after the first load.
    expect(states.where((s) => s == RouteStatus.loading), hasLength(1));
    await sub.cancel();
    await bloc.close();
  });

  test('polling stops after maxPolls', () async {
    final repo = _BuildingRepository(100);
    final bloc = RouteBloc(
      repo,
      maxPolls: 2,
      pollDelay: const Duration(milliseconds: 5),
    );
    bloc.add(RouteLoadRequested());
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(repo.calls, 3); // first load + 2 polls
    expect(bloc.state.status, RouteStatus.building);
    await bloc.close();
  });
}
