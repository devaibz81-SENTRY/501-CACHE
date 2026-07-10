import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/map_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/tos_acceptance_screen.dart';
import 'services/api_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: kBg,
  ));

  final prefs = await SharedPreferences.getInstance();
  final username = prefs.getString('username');
  final token    = prefs.getString('authToken');

  // Restore auth token if available
  if (token != null && token.isNotEmpty) {
    ApiService().setToken(token);
  }

  // Skip onboarding only if user has both a stored username AND auth token
  final loggedIn = (username != null && username.isNotEmpty &&
                    token != null && token.isNotEmpty);

  // Check ToS acceptance for returning users
  bool needsTosAcceptance = false;
  if (loggedIn) {
    try {
      needsTosAcceptance = !await ApiService()
          .hasAcceptedTerms(username!, kCurrentTermsVersion);
    } catch (_) {
      // If the check fails (e.g. network), let the user through
    }
  }

  runApp(App501Cache(
    showOnboarding: !loggedIn,
    username: loggedIn ? username! : null,
    needsTosAcceptance: needsTosAcceptance,
  ));
}

class App501Cache extends StatelessWidget {
  final bool showOnboarding;
  final String? username;
  final bool needsTosAcceptance;

  const App501Cache({
    super.key,
    required this.showOnboarding,
    this.username,
    this.needsTosAcceptance = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget home;
    if (showOnboarding) {
      home = const OnboardingScreen();
    } else if (needsTosAcceptance && username != null) {
      home = TosAcceptanceScreen(username: username!);
    } else {
      home = const MapScreen();
    }

    return MaterialApp(
      title: '501 Cache',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: home,
    );
  }
}
