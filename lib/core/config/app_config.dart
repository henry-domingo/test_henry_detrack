class AppConfig {
  const AppConfig._();

  static const nearestAttractionUrl = String.fromEnvironment(
    'NEAREST_ATTRACTION_URL',
    defaultValue: 'https://nearestattraction-ts74p7mu3a-uc.a.run.app',
  );
}
