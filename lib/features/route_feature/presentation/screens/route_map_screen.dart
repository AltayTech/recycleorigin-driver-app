import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:recycleorigindriver/core/location/location_prominent_disclosure.dart';
import 'package:recycleorigindriver/core/location/location_tracking_service.dart';
import 'package:recycleorigindriver/core/theme/theme_context.dart';
import 'package:recycleorigindriver/features/route_feature/data/models/driver_route.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/bloc/route_bloc.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/route_format.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/screens/stop_detail_screen.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/stop_schedule_format.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/widgets/navigation_launcher_sheet.dart';
import 'package:recycleorigindriver/features/route_feature/presentation/widgets/stop_status_chip.dart';
import 'package:recycleorigindriver/l10n/l10n.dart';

/// Distance at which the driver is offered to mark the next stop as arrived.
const double kArrivalPromptMeters = 75;

/// Full-screen map of today's route: road path, status-colored stops, the
/// next stop, live device location and a bottom card to start navigation.
class RouteMapScreen extends StatefulWidget {
  const RouteMapScreen({
    super.key,
    required this.route,
    this.bloc,
    this.tracking,
    this.readDeviceLocation,
    this.positionStream,
  });

  /// Route snapshot; superseded by [bloc] state when a bloc is given.
  final DriverRoute route;

  /// Live route state (status changes refresh markers and the card).
  final RouteBloc? bloc;

  /// Defaults to [LocationTrackingService.instance].
  final DriverLocationTracker? tracking;

  /// Defaults to a one-shot GPS read. Tests can inject a fake.
  final Future<LatLng?> Function()? readDeviceLocation;

  /// Defaults to [Geolocator.getPositionStream]. Tests can inject a fake.
  final Stream<LatLng> Function()? positionStream;

  @override
  State<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  static const LatLng _fallbackCenter = LatLng(41.0, 29.0);
  static const double _minZoom = 3;
  static const double _maxZoom = 19;

  final MapController _mapController = MapController();
  bool _mapReady = false;
  LatLng? _deviceLocation;
  StreamSubscription<LatLng>? _positionSub;
  bool _follow = false;
  int? _selectedStopId;
  int? _arrivalDismissedFor;

  @override
  void dispose() {
    _positionSub?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  DriverRoute _routeOf(RouteState? state) => state?.route ?? widget.route;

  List<LatLng> _allPoints(DriverRoute route) {
    return <LatLng>[
      if (route.start.isValid) LatLng(route.start.lat, route.start.lng),
      ...route.stops.map((s) => LatLng(s.lat, s.lng)),
      ?_deviceLocation,
    ];
  }

  /// Road path when available, else straight segments start → open stops.
  (List<LatLng>, bool) _path(DriverRoute route) {
    final road = route.roadPath;
    if (road.length >= 2) {
      return (road, true);
    }
    final open = route.stops.where((s) => s.isOpen && !s.unassigned).toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    return (
      <LatLng>[
        if (route.start.isValid) LatLng(route.start.lat, route.start.lng),
        ...open.map((s) => LatLng(s.lat, s.lng)),
      ],
      false,
    );
  }

  Future<void> _openOsmCopyright() async {
    final uri = Uri.parse('https://www.openstreetmap.org/copyright');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _fitRoute(DriverRoute route) {
    if (!_mapReady) {
      return;
    }
    setState(() => _follow = false);
    final points = _allPoints(route);
    if (points.isEmpty) {
      return;
    }
    if (points.length == 1) {
      _mapController.move(points.first, 15);
      return;
    }
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.fromLTRB(48, 48, 48, 220),
        maxZoom: 16,
      ),
    );
  }

  void _zoomBy(double delta) {
    if (!_mapReady) {
      return;
    }
    final camera = _mapController.camera;
    final next = (camera.zoom + delta).clamp(_minZoom, _maxZoom);
    _mapController.move(camera.center, next);
  }

  Future<void> _showMyLocation() async {
    final granted = await confirmLocationAccess(
      context: context,
      tracker: widget.tracking ?? LocationTrackingService.instance,
    );
    if (!granted || !mounted) {
      return;
    }
    try {
      final reader = widget.readDeviceLocation ?? _readGps;
      final here = await reader();
      if (!mounted) {
        return;
      }
      if (here == null) {
        _showLocationUnavailable();
        return;
      }
      setState(() {
        _deviceLocation = here;
        _follow = true;
      });
      if (_mapReady) {
        _mapController.move(here, 16);
      }
      _startPositionUpdates();
    } on Exception {
      if (mounted) {
        _showLocationUnavailable();
      }
    }
  }

  void _startPositionUpdates() {
    if (_positionSub != null) {
      return;
    }
    final stream =
        widget.positionStream?.call() ??
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10,
          ),
        ).map((p) => LatLng(p.latitude, p.longitude));
    _positionSub = stream.listen((here) {
      if (!mounted) return;
      setState(() => _deviceLocation = here);
      if (_follow && _mapReady) {
        _mapController.move(here, _mapController.camera.zoom);
      }
    }, onError: (Object _) {});
  }

  Future<LatLng?> _readGps() async {
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    ).timeout(const Duration(seconds: 8));
    return LatLng(pos.latitude, pos.longitude);
  }

  void _showLocationUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.routeMapLocationUnavailable)),
    );
  }

  RouteStop? _selected(DriverRoute route) {
    final id = _selectedStopId;
    if (id != null) {
      for (final s in route.stops) {
        if (s.stopId == id) return s;
      }
    }
    return route.nextStop;
  }

  void _openDetails(RouteStop stop) {
    final bloc = widget.bloc;
    if (bloc == null) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: StopDetailScreen(stop: stop),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;
    if (bloc == null) {
      return _buildFor(context, widget.route, null);
    }
    return BlocBuilder<RouteBloc, RouteState>(
      bloc: bloc,
      builder: (context, state) => _buildFor(context, _routeOf(state), state),
    );
  }

  Widget _buildFor(BuildContext context, DriverRoute route, RouteState? state) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final points = _allPoints(route);
    final center = points.isNotEmpty ? points.first : _fallbackCenter;
    final (path, isRoad) = _path(route);
    final next = route.nextStop;
    final selected = _selected(route);
    final near =
        next != null &&
        next.status == 'pending' &&
        _deviceLocation != null &&
        _arrivalDismissedFor != next.stopId &&
        metersTo(_deviceLocation!, next) <= kArrivalPromptMeters;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.routeMapTitle)),
      body: Stack(
        children: <Widget>[
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 12,
              minZoom: _minZoom,
              maxZoom: _maxZoom,
              onMapReady: () {
                setState(() => _mapReady = true);
                _fitRoute(route);
              },
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture && _follow) {
                  setState(() => _follow = false);
                }
              },
            ),
            children: <Widget>[
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                maxNativeZoom: 19,
                userAgentPackageName: 'com.recycleorigin.recycleorigindriver',
              ),
              if (path.length >= 2)
                PolylineLayer(
                  polylines: <Polyline>[
                    Polyline(
                      points: path,
                      strokeWidth: isRoad ? 5 : 3,
                      color: context.brandPrimary,
                      borderStrokeWidth: isRoad ? 1.5 : 0,
                      borderColor: scheme.surface,
                      pattern: isRoad
                          ? const StrokePattern.solid()
                          : StrokePattern.dashed(
                              segments: const <double>[10, 8],
                            ),
                    ),
                  ],
                ),
              if (_deviceLocation != null)
                CircleLayer(
                  circles: <CircleMarker>[
                    CircleMarker(
                      point: _deviceLocation!,
                      radius: 18,
                      color: scheme.primary.withValues(alpha: 0.18),
                    ),
                    CircleMarker(
                      point: _deviceLocation!,
                      radius: 8,
                      color: scheme.primary,
                      borderStrokeWidth: 2,
                      borderColor: scheme.onPrimary,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: <Marker>[
                  if (route.start.isValid)
                    Marker(
                      point: LatLng(route.start.lat, route.start.lng),
                      width: 36,
                      height: 36,
                      child: Tooltip(
                        message: l10n.routeMapStartLabel,
                        child: CircleAvatar(
                          backgroundColor: scheme.tertiaryContainer,
                          foregroundColor: scheme.onTertiaryContainer,
                          child: const Icon(Icons.trip_origin, size: 20),
                        ),
                      ),
                    ),
                  for (final stop in route.stops)
                    _stopMarker(
                      stop,
                      isNext: next?.stopId == stop.stopId,
                      isSelected: selected?.stopId == stop.stopId,
                    ),
                ],
              ),
              SimpleAttributionWidget(
                source: Text(
                  l10n.openStreetMapAttributionShort,
                  style: TextStyle(
                    color: scheme.primary,
                    fontSize: 11,
                    decoration: TextDecoration.underline,
                  ),
                ),
                onTap: _openOsmCopyright,
              ),
            ],
          ),
          Positioned(
            top: 12,
            right: 12,
            child: _MapToolColumn(
              following: _follow,
              onMyLocation: _showMyLocation,
              onZoomIn: () => _zoomBy(1),
              onZoomOut: () => _zoomBy(-1),
              onFitRoute: () => _fitRoute(route),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: selected == null
                  ? _InfoCard(text: l10n.routeAllStopsDone)
                  : _StopCard(
                      stop: selected,
                      isNext: selected.stopId == next?.stopId,
                      route: route,
                      busy: state?.busyStopId == selected.stopId,
                      nearPrompt: near && selected.stopId == next.stopId,
                      onArrived: widget.bloc == null
                          ? null
                          : () => widget.bloc!.add(
                              RouteStopArrived(selected.stopId),
                            ),
                      onDismissNear: () =>
                          setState(() => _arrivalDismissedFor = next?.stopId),
                      onDetails: widget.bloc == null
                          ? null
                          : () => _openDetails(selected),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Marker _stopMarker(
    RouteStop stop, {
    required bool isNext,
    required bool isSelected,
  }) {
    final color = routeStopStatusColor(stop.status);
    final size = isNext ? 46.0 : 36.0;
    final done = !stop.isOpen;
    return Marker(
      point: LatLng(stop.lat, stop.lng),
      width: size,
      height: size,
      child: GestureDetector(
        onTap: () => setState(() => _selectedStopId = stop.stopId),
        child: Semantics(
          button: true,
          label: stop.address,
          child: Opacity(
            opacity: done ? 0.6 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isNext ? context.brandPrimary : color,
                border: Border.all(
                  color: isSelected ? Colors.black87 : Colors.white,
                  width: isSelected || isNext ? 3 : 2,
                ),
                boxShadow: const <BoxShadow>[
                  BoxShadow(blurRadius: 3, color: Colors.black26),
                ],
              ),
              child: Center(
                child: stop.status == 'completed'
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : Text(
                        '${stop.sequence}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: isNext ? 16 : 13,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    required this.stop,
    required this.isNext,
    required this.route,
    required this.busy,
    required this.nearPrompt,
    required this.onArrived,
    required this.onDismissNear,
    required this.onDetails,
  });

  final RouteStop stop;
  final bool isNext;
  final DriverRoute route;
  final bool busy;
  final bool nearPrompt;
  final VoidCallback? onArrived;
  final VoidCallback onDismissNear;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final leg = formatStopLeg(l10n, stop);
    final eta = stop.plannedArrival;
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (nearPrompt && onArrived != null) ...<Widget>[
              Material(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(l10n.routeArrivalPrompt(stop.sequence)),
                      ),
                      TextButton(
                        onPressed: busy ? null : onArrived,
                        child: Text(l10n.routeArrivedButton),
                      ),
                      IconButton(
                        tooltip: l10n.cancelLabel,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: onDismissNear,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: <Widget>[
                Text(
                  isNext
                      ? l10n.routeNextStopTitle
                      : l10n.routeStopTitle(stop.sequence),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: context.brandPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                StopStatusChip(status: stop.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              stop.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall,
            ),
            if (leg != null || eta != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                <String>[
                  ?leg,
                  if (eta != null) l10n.routeStopEta(formatStopTimeOfDay(eta)),
                ].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: GestureDetector(
                    onLongPress: () => showNavigationLauncherSheet(
                      context,
                      stop,
                      forceChooser: true,
                      upcoming: isNext ? route.upcomingStops : const [],
                    ),
                    child: FilledButton.icon(
                      onPressed: () => showNavigationLauncherSheet(
                        context,
                        stop,
                        upcoming: isNext ? route.upcomingStops : const [],
                      ),
                      icon: const Icon(Icons.navigation_rounded),
                      label: Text(l10n.routeNavigateButton),
                    ),
                  ),
                ),
                if (onDetails != null) ...<Widget>[
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: onDetails,
                    child: Text(l10n.routeStopDetailsButton),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MapToolColumn extends StatelessWidget {
  const _MapToolColumn({
    required this.following,
    required this.onMyLocation,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onFitRoute,
  });

  final bool following;
  final VoidCallback onMyLocation;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFitRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 2,
      borderRadius: BorderRadius.circular(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _MapToolButton(
            tooltip: following
                ? l10n.routeMapFollowMe
                : l10n.mapScreenMyLocation,
            icon: following
                ? Icons.navigation_rounded
                : Icons.my_location_rounded,
            onPressed: onMyLocation,
          ),
          _MapToolButton(
            tooltip: l10n.routeMapZoomIn,
            icon: Icons.add,
            onPressed: onZoomIn,
          ),
          _MapToolButton(
            tooltip: l10n.routeMapZoomOut,
            icon: Icons.remove,
            onPressed: onZoomOut,
          ),
          _MapToolButton(
            tooltip: l10n.routeMapFitRoute,
            icon: Icons.zoom_out_map_rounded,
            onPressed: onFitRoute,
          ),
        ],
      ),
    );
  }
}

class _MapToolButton extends StatelessWidget {
  const _MapToolButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, color: context.brandPrimary),
      onPressed: onPressed,
    );
  }
}
