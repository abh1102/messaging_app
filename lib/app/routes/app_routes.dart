abstract final class AppRoutes {
  static const login = '/login';
  static const signup = '/signup';
  static const designer = '/designer';
  static const home = '/home';
  static const homeSection = '/home/section/:name';
  static const settingsSection = '/home/settings/:name';

  static String section(String name) =>
      '/home/section/${Uri.encodeComponent(name)}';
  static String setting(String name) =>
      '/home/settings/${Uri.encodeComponent(name)}';
}
