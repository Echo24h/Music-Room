// import 'package:app/pages/testPages/test_connection_page.dart';
import 'package:go_router/go_router.dart';

import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/pages/forgot_password_page.dart';
import 'package:app/pages/login_page.dart';
import 'package:app/pages/register_page.dart';
import 'package:app/pages/verify_email_page.dart';
import 'package:app/pages/home_page.dart';
import 'package:app/pages/settings_page.dart';
import 'package:app/pages/playlist_page.dart';
import 'package:app/pages/permissions_page.dart';


// Note:
// Where to define stores
// Scenario A: The Store is Global (e.g., AuthStore, SettingsStore)
// If the Store holds data that the entire app needs to survive from launch to close, initialize it 
// above the Router (usually in main.dart alongside your AppNetwork).
//
// Scenario B: The Store is Page-Specific (e.g., PlaylistStore, SearchStore)
// If the Store is only used for one specific feature, initialize it at the Page/Route level.
// 
// If you initialize a PlaylistStore globally, it will stay in memory forever, and the next time 
// the user opens the playlist, they will see the old state! If you 
// initialize it at the page level, it gets properly garbage-collected when the user navigates away.

const loginRoute = '/login';
const registerRoute = '/register';
const forgotPasswordRoute = '/forgot-password';
const verifyEmailRoute = '/verify-email';
const homeRoute = '/home-page';

/// The pages a signed-out user may see.
const _signedOutRoutes = {loginRoute, registerRoute, forgotPasswordRoute};

/// Where the session says the user must be, or null to stay on [location].
///
/// - signed out: only the sign-in, sign-up and password-reset pages;
/// - signed in, email not verified: only the verification page (subject V.1,
///   "the application must demand a mail validation"). The server does not
///   enforce this; the app does;
/// - signed in and verified: anywhere but those two.
///
/// A plain function of the state so it can be tested without a widget tree.
String? authRedirect(SessionState session, String location) {
  return switch (session) {
    SignedOut() => _signedOutRoutes.contains(location) ? null : loginRoute,
    SignedIn(:final user) when !user.emailVerified =>
      location == verifyEmailRoute ? null : verifyEmailRoute,
    SignedIn() =>
      _signedOutRoutes.contains(location) || location == verifyEmailRoute ? homeRoute : null,
  };
}

/// Central application navigation router powered by [GoRouter].
///
/// Handles route matching, initial location setup, and navigation payload parsing.
/// Re-runs [authRedirect] whenever the session changes, so logging in, out,
/// or losing the session to the server moves the user without any page
/// having to navigate itself.
///
/// Build it once (main.dart), after [SessionStore.start]: rebuilding a
/// GoRouter resets the navigation stack.
GoRouter createAppRouter(SessionStore sessionStore) => GoRouter(
  initialLocation: homeRoute,
  refreshListenable: sessionStore.state,
  redirect: (context, state) => authRedirect(sessionStore.state.value, state.matchedLocation),
  routes: [
    GoRoute(
      path: loginRoute,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: registerRoute,
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: forgotPasswordRoute,
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: verifyEmailRoute,
      builder: (context, state) => const VerifyEmailPage(),
    ),
    GoRoute(
      path: homeRoute,
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/playlist',
      builder: (context, state) {
        final extraMap = state.extra as Map<String, String>?;
        return PlaylistPage(
          playlistName: extraMap?['name'],
          playlistImageUrl: extraMap?['imageUrl'],
        );
      },
    ),
    GoRoute(
      path: '/permissions',
      builder: (context, state) => const PermissionsPage(),
    ),

    //--------------------------- Test pages ---------------------------------------------------

    // GoRoute(
    //   path: '/test-connection-page',
    //   builder: (context, state) => const TestConnectionPage(),
    // ),
  ],
);