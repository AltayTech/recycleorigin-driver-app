import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import 'package:recycleorigindriver/core/config/app_config.dart';
import 'package:recycleorigindriver/core/location/location_prominent_disclosure.dart';
import 'package:recycleorigindriver/core/location/location_tracking_service.dart';
import 'package:recycleorigindriver/core/network/api_provider.dart';
import 'package:recycleorigindriver/core/theme/theme_context.dart';
import 'package:recycleorigindriver/features/route_feature/data/models/driver_route.dart';
import 'package:recycleorigindriver/features/route_feature/data/repositories/route_repository.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/bloc/route_bloc.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/route_format.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/route_list_view_options.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/route_tracking_coordinator.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/route_tracking_lifecycle.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/screens/route_map_screen.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/screens/stop_detail_screen.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/widgets/navigation_launcher_sheet.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/widgets/stop_status_chip.dart';
import 'package:recycleorigindriver/l10n/app_localizations.dart';
import 'package:recycleorigindriver/l10n/l10n.dart';

/// Ordered list of today's route stops.
class RouteTodayScreen extends StatelessWidget {
  const RouteTodayScreen({super.key, this.tracking, this.repository});

  static const routeName = '/route/today';

  /// Defaults to [LocationTrackingService.instance].
  final DriverLocationTracker? tracking;

  /// Defaults to GET /driver/route/today.
  final RouteRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RouteBloc(repository ?? RouteRepository(ApiProvider.client))
            ..add(RouteLoadRequested()),
      child: _RouteTodayView(
        tracking: tracking ?? LocationTrackingService.instance,
      ),
    );
  }
}

class _RouteTodayView extends StatefulWidget {
  const _RouteTodayView({required this.tracking});

  final DriverLocationTracker tracking;

  @override
  State<_RouteTodayView> createState() => _RouteTodayViewState();
}

class _RouteTodayViewState extends State<_RouteTodayView> {
  late final RouteTrackingCoordinator _trackingCoordinator;
  bool _locationDenied = false;
  bool _sharingLocation = false;
  bool _disclosureInFlight = false;
  bool _declinedThisSession = false;
  RouteStopStatusFilter _filter = RouteStopStatusFilter.all;
  RouteStopSort _sort = RouteStopSort.sequence;
  GeoOrigin? _sortOrigin;

  DriverLocationTracker get _tracker => widget.tracking;

  @override
  void initState() {
    super.initState();
    _trackingCoordinator = RouteTrackingCoordinator(_tracker);
    _tracker.trackingUpdates.addListener(_onTrackingChanged);
  }

  @override
  void dispose() {
    _tracker.trackingUpdates.removeListener(_onTrackingChanged);
    _trackingCoordinator.dispose();
    super.dispose();
  }

  void _onTrackingChanged() {
    if (!mounted) {
      return;
    }
    _setSharingFlags(
      shouldTrack: shouldTrackDriverRoute(context.read<RouteBloc>().state),
    );
  }

  Future<void> _applyCoordinator(RouteState state) {
    final l10n = context.l10n;
    return _trackingCoordinator.onRouteState(
      state,
      notificationTitle: l10n.routeLocationNotificationTitle,
      notificationText: l10n.routeLocationNotificationText,
      notificationChannelName: l10n.routeLocationNotificationChannel,
    );
  }

  void _setSharingFlags({required bool shouldTrack}) {
    setState(() {
      _sharingLocation = _tracker.isTracking;
      _locationDenied = shouldTrack && !_tracker.isTracking;
    });
  }

  Future<void> _syncTracking(RouteState state) async {
    final shouldTrack = shouldTrackDriverRoute(state);
    if (!shouldTrack) {
      await _applyCoordinator(state);
      if (!mounted) {
        return;
      }
      _setSharingFlags(shouldTrack: false);
      return;
    }

    if (await _tracker.hasPermission()) {
      if (!mounted) {
        return;
      }
      await _applyCoordinator(state);
      if (!mounted) {
        return;
      }
      _setSharingFlags(shouldTrack: true);
      return;
    }

    if (_disclosureInFlight) {
      return;
    }
    if (_declinedThisSession) {
      if (!mounted) {
        return;
      }
      setState(() {
        _sharingLocation = false;
        _locationDenied = true;
      });
      return;
    }

    _disclosureInFlight = true;
    try {
      if (!mounted) {
        return;
      }
      final granted = await confirmLocationAccess(
        context: context,
        tracker: _tracker,
      );
      if (!mounted) {
        return;
      }
      if (!granted) {
        _declinedThisSession = true;
        setState(() {
          _sharingLocation = false;
          _locationDenied = true;
        });
        return;
      }
      await _applyCoordinator(state);
      if (!mounted) {
        return;
      }
      _setSharingFlags(shouldTrack: true);
      if (!_tracker.isTracking) {
        _declinedThisSession = true;
      }
    } finally {
      _disclosureInFlight = false;
    }
  }

  Future<void> _onEnableLocation() async {
    _declinedThisSession = false;
    await _syncTracking(context.read<RouteBloc>().state);
  }

  Future<void> _confirmReoptimize() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.routeReoptimizeConfirmTitle),
        content: Text(l10n.routeReoptimizeConfirmMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.routeReoptimizeAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) {
      return;
    }
    // Best effort: without a fix the backend uses the last reported position.
    GeoOrigin? here;
    if (await _tracker.hasPermission()) {
      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        ).timeout(const Duration(seconds: 8));
        here = (lat: pos.latitude, lng: pos.longitude);
      } on Exception {
        here = null;
      }
    }
    if (!mounted) {
      return;
    }
    context.read<RouteBloc>().add(
      RouteReoptimizeRequested(lat: here?.lat, lng: here?.lng),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _showSortSheet(AppLocalizations l10n) async {
    var picked = _sort;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: RadioGroup<RouteStopSort>(
              groupValue: picked,
              onChanged: (v) {
                if (v != null) {
                  picked = v;
                  Navigator.pop(ctx);
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.routeListSortSheetTitle,
                    style: Theme.of(ctx).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  RadioListTile<RouteStopSort>(
                    title: Text(l10n.routeListSortSequence),
                    value: RouteStopSort.sequence,
                  ),
                  RadioListTile<RouteStopSort>(
                    title: Text(l10n.routeListSortEta),
                    value: RouteStopSort.eta,
                  ),
                  RadioListTile<RouteStopSort>(
                    title: Text(l10n.routeListSortWeight),
                    value: RouteStopSort.weight,
                  ),
                  RadioListTile<RouteStopSort>(
                    title: Text(l10n.routeListSortDistance),
                    value: RouteStopSort.distance,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (!mounted || picked == _sort) {
      return;
    }
    GeoOrigin? origin = _sortOrigin;
    if (picked == RouteStopSort.distance) {
      origin = await _currentOrigin();
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _sort = picked;
      _sortOrigin = origin;
    });
  }

  Future<GeoOrigin?> _currentOrigin() async {
    final granted = await confirmLocationAccess(
      context: context,
      tracker: _tracker,
    );
    if (!granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.routeListDistanceUnavailable)),
        );
      }
      return null;
    }
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.routeListDistanceUnavailable)),
        );
      }
      return null;
    }
  }

  Future<void> _showFilterSheet(AppLocalizations l10n) async {
    var picked = _filter;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: RadioGroup<RouteStopStatusFilter>(
              groupValue: picked,
              onChanged: (v) {
                if (v != null) {
                  picked = v;
                  Navigator.pop(ctx);
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.routeListFilterSheetTitle,
                    style: Theme.of(ctx).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  RadioListTile<RouteStopStatusFilter>(
                    title: Text(l10n.routeListFilterAll),
                    value: RouteStopStatusFilter.all,
                  ),
                  RadioListTile<RouteStopStatusFilter>(
                    title: Text(l10n.routeStopStatusPending),
                    value: RouteStopStatusFilter.pending,
                  ),
                  RadioListTile<RouteStopStatusFilter>(
                    title: Text(l10n.routeStopStatusArrived),
                    value: RouteStopStatusFilter.arrived,
                  ),
                  RadioListTile<RouteStopStatusFilter>(
                    title: Text(l10n.routeStopStatusCompleted),
                    value: RouteStopStatusFilter.completed,
                  ),
                  RadioListTile<RouteStopStatusFilter>(
                    title: Text(l10n.routeStopStatusFailed),
                    value: RouteStopStatusFilter.failed,
                  ),
                  RadioListTile<RouteStopStatusFilter>(
                    title: Text(l10n.routeStopStatusSkipped),
                    value: RouteStopStatusFilter.skipped,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (!mounted || picked == _filter) {
      return;
    }
    setState(() => _filter = picked);
  }

  String _sortOptionLabel(AppLocalizations l10n) {
    return switch (_sort) {
      RouteStopSort.sequence => l10n.routeListSortSequence,
      RouteStopSort.eta => l10n.routeListSortEta,
      RouteStopSort.weight => l10n.routeListSortWeight,
      RouteStopSort.distance => l10n.routeListSortDistance,
    };
  }

  Widget _buildListToolbar(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasFilter = _filter != RouteStopStatusFilter.all;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showSortSheet(l10n),
              icon: Icon(
                Icons.sort_rounded,
                size: 20,
                color: colorScheme.primary,
              ),
              label: Text(
                _sortOptionLabel(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showFilterSheet(l10n),
              icon: Badge(
                isLabelVisible: hasFilter,
                smallSize: 8,
                child: Icon(
                  Icons.filter_list_rounded,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
              label: Text(
                hasFilter
                    ? l10n.routeListFilterActive
                    : l10n.routeListFilterAll,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDev = AppConfig.environment == 'development' || kDebugMode;

    return MultiBlocListener(
      listeners: [
        BlocListener<RouteBloc, RouteState>(
          listener: (context, state) => _syncTracking(state),
        ),
        BlocListener<RouteBloc, RouteState>(
          listenWhen: (prev, next) =>
              (prev.reoptimizing && !next.reoptimizing) ||
              (next.actionError != null &&
                  next.actionError != prev.actionError),
          listener: (context, state) {
            if (state.reoptimizeError != null) {
              _showSnack(state.reoptimizeError!);
            } else if (state.actionError != null) {
              _showSnack(state.actionError!);
            } else {
              _showSnack(l10n.routeReoptimizeDone);
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.routeTodayTitle),
          actions: <Widget>[
            BlocBuilder<RouteBloc, RouteState>(
              buildWhen: (p, n) =>
                  p.reoptimizing != n.reoptimizing || p.route != n.route,
              builder: (context, state) {
                if (state.route?.nextStop == null) {
                  return const SizedBox.shrink();
                }
                if (state.reoptimizing) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                return IconButton(
                  tooltip: l10n.routeReoptimizeTooltip,
                  icon: const Icon(Icons.alt_route_rounded),
                  onPressed: _confirmReoptimize,
                );
              },
            ),
            if (isDev)
              IconButton(
                tooltip: l10n.routeRebuildTooltip,
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  context.read<RouteBloc>().add(
                    RouteLoadRequested(rebuild: true),
                  );
                },
              ),
            IconButton(
              tooltip: l10n.routeMapTitle,
              icon: const Icon(Icons.map_outlined),
              onPressed: () {
                final bloc = context.read<RouteBloc>();
                final route = bloc.state.route;
                if (route != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => RouteMapScreen(
                        route: route,
                        bloc: bloc,
                        tracking: _tracker,
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
        body: Column(
          children: <Widget>[
            if (_locationDenied)
              MaterialBanner(
                content: Text(l10n.routeLocationPermissionBanner),
                actions: <Widget>[
                  TextButton(
                    onPressed: _onEnableLocation,
                    child: Text(l10n.routeLocationPermissionAction),
                  ),
                ],
              ),
            if (_sharingLocation)
              Material(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.share_location,
                        color: Theme.of(context)
                            .colorScheme
                            .onSecondaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.routeLocationSharingBanner,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSecondaryContainer,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: BlocBuilder<RouteBloc, RouteState>(
                builder: (context, state) {
                  if (state.status == RouteStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.status == RouteStatus.failure) {
                    return _MessagePanel(
                      icon: Icons.error_outline,
                      title: l10n.routeLoadErrorTitle,
                      body: state.message ?? l10n.routeUnknownError,
                      action: FilledButton(
                        onPressed: () =>
                            context.read<RouteBloc>().add(RouteLoadRequested()),
                        child: Text(l10n.retryLabel),
                      ),
                    );
                  }
                  if (state.status == RouteStatus.building) {
                    return _MessagePanel(
                      icon: Icons.hourglass_top_rounded,
                      title: l10n.routeBuildingTitle,
                      body: l10n.routeBuildingBody,
                      action: const SizedBox(
                        width: 160,
                        child: LinearProgressIndicator(),
                      ),
                    );
                  }
                  if (state.status == RouteStatus.empty ||
                      state.route == null) {
                    return _MessagePanel(
                      icon: Icons.route_outlined,
                      title: l10n.routeEmptyTitle,
                      body: state.hint ?? l10n.routeEmptyBody,
                      action: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          FilledButton(
                            onPressed: () => context.read<RouteBloc>().add(
                              RouteLoadRequested(),
                            ),
                            child: Text(l10n.refreshLabel),
                          ),
                          if (isDev) ...<Widget>[
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: () => context.read<RouteBloc>().add(
                                RouteLoadRequested(rebuild: true),
                              ),
                              child: Text(l10n.routeRebuildDevButton),
                            ),
                          ],
                        ],
                      ),
                    );
                  }
                  final route = state.route!;
                  final work = routeWorkStops(route.stops);
                  final completed = work
                      .where((s) => s.status == 'completed')
                      .length;
                  final visible = sortStops(
                    filterStops(route.stops, _filter),
                    _sort,
                    origin: _sortOrigin,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.routeStopsProgress(work.length, completed),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: work.isEmpty ? 0 : completed / work.length,
                              color: context.brandPrimary,
                            ),
                            if (route.remainingDistanceM > 0) ...<Widget>[
                              const SizedBox(height: 6),
                              Text(
                                l10n.routeRemainingSummary(
                                  formatRouteDistance(
                                    l10n,
                                    route.remainingDistanceM,
                                  ),
                                  formatRouteDuration(
                                    l10n,
                                    route.remainingDurationS,
                                  ),
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (route.isFallbackOrder)
                        _NoticeRow(
                          icon: Icons.info_outline,
                          text: l10n.routeFallbackOrderBanner,
                        ),
                      if (route.unassignedStops.isNotEmpty)
                        _NoticeRow(
                          icon: Icons.warning_amber_rounded,
                          text:
                              '${l10n.routeUnassignedTitle}: '
                              '${l10n.routeUnassignedBody}',
                        ),
                      if (route.nextStop != null)
                        _NextStopCard(route: route, stop: route.nextStop!),
                      _buildListToolbar(l10n),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () async {
                            context.read<RouteBloc>().add(
                              RouteLoadRequested(silent: true),
                            );
                          },
                          child: visible.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(24),
                                  children: <Widget>[
                                    Text(
                                      l10n.routeListFilterEmpty,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    16,
                                  ),
                                  itemCount: visible.length,
                                  itemBuilder: (context, index) {
                                    return _StopCard(stop: visible[index]);
                                  },
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessagePanel extends StatelessWidget {
  const _MessagePanel({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 48, color: context.secondaryText),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            action,
          ],
        ),
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.stop});

  final RouteStop stop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final skipped = stop.status == 'skipped';
    final showMenu =
        canSkipRouteStop(stop.status) || canIncludeRouteStop(stop.status);
    return Opacity(
      opacity: skipped ? 0.55 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: CircleAvatar(child: Text('${stop.sequence}')),
          title: Text(
            stop.address,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(stop.customer.name),
              if (stop.isOpen && formatStopLeg(l10n, stop) != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  formatStopLeg(l10n, stop)!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: <Widget>[
                  StopStatusChip(status: stop.status),
                  if (stop.unassigned && stop.isOpen)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      avatar: const Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: Colors.orange,
                      ),
                      label: Text(l10n.routeUnassignedTitle),
                    ),
                ],
              ),
            ],
          ),
          isThreeLine: true,
          trailing: showMenu
              ? PopupMenuButton<_StopMenuAction>(
                  onSelected: (action) {
                    final bloc = context.read<RouteBloc>();
                    switch (action) {
                      case _StopMenuAction.skip:
                        bloc.add(RouteStopSkipped(stop.stopId));
                      case _StopMenuAction.include:
                        bloc.add(RouteStopIncluded(stop.stopId));
                    }
                  },
                  itemBuilder: (ctx) => <PopupMenuEntry<_StopMenuAction>>[
                    if (canSkipRouteStop(stop.status))
                      PopupMenuItem<_StopMenuAction>(
                        value: _StopMenuAction.skip,
                        child: Text(l10n.routeSkipStopLabel),
                      ),
                    if (canIncludeRouteStop(stop.status))
                      PopupMenuItem<_StopMenuAction>(
                        value: _StopMenuAction.include,
                        child: Text(l10n.routeIncludeStopLabel),
                      ),
                  ],
                )
              : null,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => BlocProvider.value(
                  value: context.read<RouteBloc>(),
                  child: StopDetailScreen(stop: stop),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

enum _StopMenuAction { skip, include }

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: theme.colorScheme.tertiary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

/// Prominent card for the stop to drive to now, with one-tap navigation.
class _NextStopCard extends StatelessWidget {
  const _NextStopCard({required this.route, required this.stop});

  final DriverRoute route;
  final RouteStop stop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final leg = formatStopLeg(l10n, stop);
    final busy = context.select<RouteBloc, bool>(
      (b) => b.state.busyStopId == stop.stopId,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.primaryContainer,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: context.read<RouteBloc>(),
                child: StopDetailScreen(stop: stop),
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: context.brandPrimary,
                  foregroundColor: Colors.white,
                  child: Text('${stop.sequence}'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.routeNextStopTitle,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        stop.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      if (leg != null)
                        Text(leg, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onLongPress: () => showNavigationLauncherSheet(
                    context,
                    stop,
                    forceChooser: true,
                    upcoming: route.upcomingStops,
                  ),
                  child: FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () => showNavigationLauncherSheet(
                            context,
                            stop,
                            upcoming: route.upcomingStops,
                          ),
                    icon: const Icon(Icons.navigation_rounded),
                    label: Text(l10n.routeNavigateButton),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
