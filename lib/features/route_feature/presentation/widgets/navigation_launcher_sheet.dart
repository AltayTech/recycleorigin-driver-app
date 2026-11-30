import 'package:material_ui/material_ui.dart';

import 'package:recycleorigindriver/features/route_feature/data/models/driver_route.dart';
import 'package:recycleorigindriver/features/route_feature/services/external_navigation_service.dart';
import 'package:recycleorigindriver/l10n/app_localizations.dart';
import 'package:recycleorigindriver/l10n/l10n.dart';

String navAppLabel(AppLocalizations l10n, NavApp app) {
  return switch (app) {
    NavApp.google => 'Google Maps',
    NavApp.waze => 'Waze',
    NavApp.apple => l10n.routeNavigateAppleMaps,
    NavApp.geo => l10n.routeNavigateDeviceMaps,
    NavApp.browser => l10n.routeNavigateBrowser,
  };
}

IconData _navAppIcon(NavApp app) {
  return switch (app) {
    NavApp.waze => Icons.directions_car_filled_outlined,
    NavApp.browser => Icons.public,
    _ => Icons.navigation_outlined,
  };
}

/// Starts navigation to [stop]. Opens the remembered app directly (with a
/// "Change app" snackbar action); otherwise shows the app chooser.
/// [forceChooser] always shows the chooser (e.g. long-press).
/// [upcoming] are the open stops after [stop], offered as a multi-stop
/// Google Maps route.
Future<void> showNavigationLauncherSheet(
  BuildContext context,
  RouteStop stop, {
  bool forceChooser = false,
  List<RouteStop> upcoming = const <RouteStop>[],
  ExternalNavigationService? service,
}) async {
  final nav = service ?? ExternalNavigationService();
  final l10n = context.l10n;
  if (!forceChooser) {
    final preferred = await nav.preferredTarget(
      lat: stop.lat,
      lng: stop.lng,
      label: stop.address,
    );
    if (preferred != null) {
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final ok = await nav.launch(preferred);
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              ok
                  ? l10n.routeNavigateOpeningIn(
                      navAppLabel(l10n, preferred.app),
                    )
                  : l10n.routeNavigateFailed,
            ),
            action: SnackBarAction(
              label: l10n.routeNavigateChangeApp,
              onPressed: () {
                if (context.mounted) {
                  showNavigationLauncherSheet(
                    context,
                    stop,
                    forceChooser: true,
                    upcoming: upcoming,
                    service: nav,
                  );
                }
              },
            ),
          ),
        );
      if (ok) return;
    }
  }

  final targets = await nav.availableTargets(
    lat: stop.lat,
    lng: stop.lng,
    label: stop.address,
  );
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => _NavigationSheet(
      stop: stop,
      targets: targets,
      upcoming: upcoming,
      service: nav,
    ),
  );
}

class _NavigationSheet extends StatefulWidget {
  const _NavigationSheet({
    required this.stop,
    required this.targets,
    required this.upcoming,
    required this.service,
  });

  final RouteStop stop;
  final List<NavTarget> targets;
  final List<RouteStop> upcoming;
  final ExternalNavigationService service;

  @override
  State<_NavigationSheet> createState() => _NavigationSheetState();
}

class _NavigationSheetState extends State<_NavigationSheet> {
  bool _remember = false;

  Future<void> _open(Future<bool> Function() run) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.routeNavigateFailed;
    final ok = await run();
    if (!mounted) return;
    Navigator.pop(context);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final waypoints = widget.upcoming
        .take(ExternalNavigationService.maxGoogleWaypoints)
        .length;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(
                l10n.routeNavigateSheetTitle(widget.stop.sequence),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                widget.stop.address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
            for (final t in widget.targets)
              ListTile(
                leading: Icon(_navAppIcon(t.app)),
                title: Text(navAppLabel(l10n, t.app)),
                onTap: () =>
                    _open(() => widget.service.launch(t, remember: _remember)),
              ),
            if (waypoints > 0)
              ListTile(
                leading: const Icon(Icons.alt_route_rounded),
                title: Text(l10n.routeNavigateFullRoute),
                subtitle: Text(
                  l10n.routeNavigateFullRouteSubtitle(waypoints + 1),
                ),
                onTap: () => _open(
                  () => widget.service.launchMultiStop(<NavPoint>[
                    (lat: widget.stop.lat, lng: widget.stop.lng),
                    for (final s in widget.upcoming) (lat: s.lat, lng: s.lng),
                  ]),
                ),
              ),
            CheckboxListTile(
              value: _remember,
              onChanged: (v) => setState(() => _remember = v ?? false),
              title: Text(l10n.routeNavigateRemember),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
      ),
    );
  }
}
