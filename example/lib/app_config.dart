/// App-wide configuration planted in [VeinPool.root].
class AppConfig {
  const AppConfig({
    this.appName = 'Vein Demo',
    this.version = '0.1.0',
  });

  final String appName;
  final String version;
}
