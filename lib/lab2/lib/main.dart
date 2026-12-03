import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/about/about_screen.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_repository.dart';
import 'features/catalogue/countries_cache.dart';
import 'features/catalogue/country.dart';
import 'features/catalogue/country_detail_screen.dart';
import 'features/catalogue/fake_catalogue_repository.dart';
import 'features/catalogue/http_catalogue_repository.dart';
import 'features/home/home_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip.dart';
import 'features/trips/trip_form_screen.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trips_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final region = await prefs.getString('region') ?? 'Europe';
  final avatar = await prefs.getString('avatarPath');

  const store = SecureStore();
  final token = await store.readToken();

  final CatalogueRepository catalogue;
  final TripRepository trips;
  if (Env.useFakes) {
    catalogue = FakeCatalogueRepository();
    trips = FakeTripRepository();
  } else {
    catalogue = HttpCatalogueRepository(
      ApiClient.live(store, host: Env.apiHost, withToken: false),
      CountriesCache(),
    );
    trips = HttpTripRepository(ApiClient.live(store, host: Env.tripsHost));
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            region: region,
            avatarPath: avatar,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(
          create: (_) => CatalogueModel(catalogue, region: region)..load(),
        ),
        ChangeNotifierProvider(create: (_) => TripsModel(trips)..load()),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  static Route<dynamic>? _route(RouteSettings s) => switch (s.name) {
    Routes.country => MaterialPageRoute<void>(
      settings: s,
      builder: (_) => CountryDetailScreen(s.arguments as Country),
    ),
    Routes.tripForm => MaterialPageRoute<Trip>(
      settings: s,
      builder: (_) => TripFormScreen(s.arguments as TripFormArgs),
    ),
    Routes.profile => MaterialPageRoute<void>(
      settings: s,
      builder: (_) => const ProfileScreen(),
    ),
    Routes.about => MaterialPageRoute<void>(
      settings: s,
      builder: (_) => const AboutScreen(),
    ),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;
    return MaterialApp(
      title: 'Travel Planner',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      onGenerateRoute: _route,
      home: signedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
