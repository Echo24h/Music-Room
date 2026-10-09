import 'package:flutter/material.dart';
import '../../contracts/_contracts.dart';
import '../../wrapper/hydration.dart';

/// Navigation observer that intercepts route transitions and proactively triggers
/// viewport hydration for screens annotated with immediate hydration requirements.
///
/// When a new screen is pushed onto the navigation stack, this observer examines the
/// screen widget against [ScreenHydrationRegistry] to eagerly request critical fields
/// before UI frames render.
class HydrationNavigatorObserver extends NavigatorObserver
    implements IHydrationNavigatorObserver {
  final IJitHydrationEngine _engine;

  HydrationNavigatorObserver(this._engine);

  // ===========================================================================
  // NAVIGATION LIFECYCLE CALLBACKS
  // ===========================================================================

  /// Intercepts navigation push transitions from the Flutter navigator.
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    onRoutePushed(route);
  }

  /// Handles route push notifications and delegates to viewport inspection.
  @override
  void onRoutePushed(Route<dynamic> route) {
    _hydrateRouteIfRequired(route);
  }

  // ===========================================================================
  // VIEWPORT ROUTE INSPECTION
  // ===========================================================================

  /// Inspects [route] for screen-level hydration annotations and triggers eager JIT requests.
  void _hydrateRouteIfRequired(Route<dynamic> route) {
    // Step 1: Ensure route is a MaterialPageRoute with an accessible builder context
    if (route is! MaterialPageRoute) return;

    final context = route.navigator?.context;
    if (context == null) return;

    // Step 2: Build the target destination widget to inspect its runtime type
    final widget = route.builder(context);
    final immediateFields = Hydration.fieldsForRoute(widget.runtimeType);

    // Step 3: Check if this screen type requires immediate foreground hydration
    if (immediateFields.isNotEmpty) {
      // Step 4: Extract the entity identifier if the screen implements HasEntityId
      if (widget is HasEntityId) {
        final withId = widget as HasEntityId;
        final table = immediateFields.first.tableName;

        // Step 5: Dispatch proactive JIT request to the engine
        _engine.request(
          table: table,
          id: withId.entityId,
          fields: immediateFields,
        );
      }
    }
  }
}

// =============================================================================
// SCREEN IDENTIFIER CONTRACT
// =============================================================================

/// Interface implemented by screen widgets that bind to a primary domain entity.
///
/// Enables [HydrationNavigatorObserver] to automatically discover the entity ID
/// and initiate pre-render JIT data fetches.
abstract interface class HasEntityId {
  /// The unique identifier of the target domain entity displayed by this screen.
  String get entityId;
}