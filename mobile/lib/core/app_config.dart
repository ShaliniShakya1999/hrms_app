/// Runtime configuration for the mobile client.
///
/// Mirrors `runtimeConfig.public.apiBaseUrl` from the Nuxt frontend. The base
/// URL is mutable because a physical device needs the LAN address of the
/// Laravel server, which changes between networks and can be edited from the
/// login screen.
class AppConfig {
  const AppConfig._();

  static const String appName = 'HRMS Enterprise';
  static const String appTagline = 'Decoupled SaaS Monorepo';

  static const String defaultApiBaseUrl = 'http://192.168.1.33:8000/api/v1';

  static String apiBaseUrl = defaultApiBaseUrl;

  static const String currencySymbol = r'$';

  static const Duration requestTimeout = Duration(seconds: 20);
}
