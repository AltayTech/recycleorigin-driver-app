import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:recycleorigindriver/core/utils/result.dart';
import 'package:recycleorigindriver/features/route_feature/data/models/driver_route.dart';
import 'package:recycleorigindriver/features/route_feature/data/models/today_route_result.dart';
import 'package:recycleorigindriver/features/route_feature/data/repositories/route_repository.dart';

part 'route_event.dart';
part 'route_state.dart';

class RouteBloc extends Bloc<RouteEvent, RouteState> {
  RouteBloc(this._repository, {this.maxPolls = 20, this.pollDelay})
    : super(const RouteState()) {
    on<RouteLoadRequested>(_onLoad);
    on<RouteStopArrived>(_onArrived);
    on<RouteStopCompleted>(_onCompleted);
    on<RouteStopFailed>(_onFailed);
    on<RouteStopSkipped>(_onSkipped);
    on<RouteStopIncluded>(_onIncluded);
    on<RouteReoptimizeRequested>(_onReoptimize);
  }

  final RouteRepository _repository;

  /// How many times to re-ask while the backend builds the route
  /// (about a minute at the default 3 s).
  final int maxPolls;

  /// Overrides the server's retry delay (tests).
  final Duration? pollDelay;

  Timer? _pollTimer;
  int _polls = 0;

  /// Re-fetches silently while the route is building or refreshing.
  void _schedulePoll(int retryAfterSeconds) {
    _pollTimer?.cancel();
    if (_polls >= maxPolls || isClosed) return;
    _polls++;
    _pollTimer = Timer(
      pollDelay ?? Duration(seconds: retryAfterSeconds),
      () {
        if (!isClosed) add(RouteLoadRequested(silent: true));
      },
    );
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }

  Future<void> _onLoad(
    RouteLoadRequested event,
    Emitter<RouteState> emit,
  ) async {
    if (!event.silent) {
      _polls = 0; // a user refresh restarts polling
    }
    final silent = event.silent &&
        (state.route != null || state.status == RouteStatus.building);
    if (!silent) {
      emit(state.copyWith(status: RouteStatus.loading));
    }
    final result = await _repository.fetchTodayRoute(rebuild: event.rebuild);
    _emitRouteResult(result, emit, keepRouteOnFailure: silent);
  }

  Future<void> _onReoptimize(
    RouteReoptimizeRequested event,
    Emitter<RouteState> emit,
  ) async {
    if (state.reoptimizing) return;
    emit(state.copyWith(reoptimizing: true, clearReoptimizeError: true));
    final result = await _repository.reoptimize(lat: event.lat, lng: event.lng);
    switch (result) {
      case Failure(message: final msg):
        emit(state.copyWith(reoptimizing: false, reoptimizeError: msg));
      case Success():
        _emitRouteResult(result, emit, keepRouteOnFailure: true);
        emit(state.copyWith(reoptimizing: false));
    }
  }

  void _emitRouteResult(
    Result<TodayRouteResult> result,
    Emitter<RouteState> emit, {
    required bool keepRouteOnFailure,
  }) {
    switch (result) {
      case Success(value: final payload):
        if (payload.building) {
          emit(
            state.copyWith(
              status: RouteStatus.building,
              hint: payload.emptyMessage,
              clearBusy: true,
              clearActionError: true,
            ),
          );
          _schedulePoll(payload.retryAfterSeconds);
          return;
        }
        if (payload.route?.refreshing ?? false) {
          _schedulePoll(3);
        } else {
          _pollTimer?.cancel();
          _polls = 0;
        }
        if (!payload.hasRoute) {
          emit(
            state.copyWith(
              status: RouteStatus.empty,
              route: null,
              hint: payload.emptyMessage,
              clearHint: false,
              clearBusy: true,
              clearActionError: true,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: RouteStatus.loaded,
              route: payload.route,
              clearHint: true,
              clearBusy: true,
              clearActionError: true,
            ),
          );
        }
      case Failure(message: final msg):
        if (keepRouteOnFailure) {
          // Keep the visible route; surface the error as a snackbar.
          emit(state.copyWith(clearBusy: true, actionError: msg));
          return;
        }
        emit(
          state.copyWith(
            status: RouteStatus.failure,
            message: msg,
            clearHint: true,
            clearBusy: true,
          ),
        );
    }
  }

  Future<void> _onArrived(
    RouteStopArrived event,
    Emitter<RouteState> emit,
  ) async {
    await _mutateStop(event.stopId, emit, () {
      return _repository.markArrived(event.stopId);
    });
  }

  Future<void> _onCompleted(
    RouteStopCompleted event,
    Emitter<RouteState> emit,
  ) async {
    await _mutateStop(event.stopId, emit, () {
      return _repository.markCompleted(event.stopId);
    });
  }

  Future<void> _onFailed(
    RouteStopFailed event,
    Emitter<RouteState> emit,
  ) async {
    await _mutateStop(event.stopId, emit, () {
      return _repository.markFailed(event.stopId, reason: event.reason);
    });
  }

  Future<void> _onSkipped(
    RouteStopSkipped event,
    Emitter<RouteState> emit,
  ) async {
    await _mutateStop(event.stopId, emit, () {
      return _repository.markSkipped(event.stopId);
    });
  }

  Future<void> _onIncluded(
    RouteStopIncluded event,
    Emitter<RouteState> emit,
  ) async {
    await _mutateStop(event.stopId, emit, () {
      return _repository.markIncluded(event.stopId);
    });
  }

  Future<void> _mutateStop(
    int stopId,
    Emitter<RouteState> emit,
    Future<Result<void>> Function() run,
  ) async {
    emit(state.copyWith(busyStopId: stopId, clearActionError: true));
    final result = await run();
    switch (result) {
      case Failure(message: final msg):
        emit(state.copyWith(clearBusy: true, actionError: msg));
      case Success():
        add(RouteLoadRequested(silent: true));
    }
  }
}
