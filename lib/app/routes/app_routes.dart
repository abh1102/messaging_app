abstract final class AppRoutes {
  static const login = '/login';
  static const signup = '/signup';
  static const designer = '/designer';
  static const home = '/home';
  static const homeSection = '/home/section/:name';
  static const settingsSection = '/home/settings/:name';
  static const chatDetail = '/chat/detail';
  static const messageRequests = '/chat/requests';
  static const createGroup = '/chat/group/create';
  static const groupSettings = '/chat/group/settings';
  static const chatMedia = '/chat/media';
  static const starredMessages = '/chat/starred';

  static String section(String name) =>
      '/home/section/${Uri.encodeComponent(name)}';
  static String setting(String name) =>
      '/home/settings/${Uri.encodeComponent(name)}';
}
