class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');
  static const apiHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'restcountries.com',
  );
  static const tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: 'YOUR_PROJECT_ID.mockapi.io',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
