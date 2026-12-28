enum AppEnvironment {
  dev,
  staging,
  prod;

  static AppEnvironment fromString(String value) {
    return switch (value.toLowerCase().trim()) {
      'prod' || 'production' => AppEnvironment.prod,
      'stage' || 'staging' => AppEnvironment.staging,
      _ => AppEnvironment.dev,
    };
  }
}

final class EnvConfig {
  final AppEnvironment environment;
  final String apiBaseUrl;
  final String weatherApiUrl;
  final int syncIntervalSeconds;
  final int maxSyncRetries;
  final bool enableVerboseLogging;

  EnvConfig._({
    required this.environment,
    required this.apiBaseUrl,
    required this.weatherApiUrl,
    required this.syncIntervalSeconds,
    required this.maxSyncRetries,
    required this.enableVerboseLogging,
  });

  factory EnvConfig.fromEnvironment() {
    const rawEnv = String.fromEnvironment('ENV', defaultValue: 'dev');
    final env = AppEnvironment.fromString(rawEnv);

    final defaultApiUrl = switch (env) {
      AppEnvironment.dev => 'https://httpbin.org',
      AppEnvironment.staging => 'https://httpbin.org',
      AppEnvironment.prod => 'https://api.fieldops.io',
    };

    const customApiUrl = String.fromEnvironment('API_URL');
    const weatherUrl = String.fromEnvironment(
      'WEATHER_API_URL',
      defaultValue: 'https://api.open-meteo.com/v1',
    );
    const syncInterval = int.fromEnvironment('SYNC_INTERVAL_SEC', defaultValue: 30);
    const maxRetries = int.fromEnvironment('MAX_SYNC_RETRIES', defaultValue: 5);

    return EnvConfig._(
      environment: env,
      apiBaseUrl: customApiUrl.isNotEmpty ? customApiUrl : defaultApiUrl,
      weatherApiUrl: weatherUrl,
      syncIntervalSeconds: syncInterval,
      maxSyncRetries: maxRetries,
      enableVerboseLogging: env != AppEnvironment.prod,
    );
  }

  bool get isProduction => environment == AppEnvironment.prod;
  bool get isStaging => environment == AppEnvironment.staging;
  bool get isDev => environment == AppEnvironment.dev;
}
