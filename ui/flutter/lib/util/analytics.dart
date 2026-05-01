class Config {
  static const bool isConfigured = false;
}

class Analytics {
  static final Analytics _instance = Analytics._internal();
  static Analytics get instance => _instance;

  Analytics._internal();

  Future<void> init() async {}
  Future<void> logAppOpen() async {}
  Future<void> logEvent(String name, [Map<String, dynamic>? params]) async {}
}
