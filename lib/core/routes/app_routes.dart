/// Central, string-typed route table (brief §3: "All navigation through
/// Get.toNamed() with named routes declared in a central AppRoutes class").
///
/// `_Paths` keeps the literal path segments in one spot so deep-link parsing
/// and `GetPage` registration cannot drift apart.
abstract final class AppRoutes {
  AppRoutes._();

  static const String auth = '/auth';
  static const String dashboard = '/dashboard';
  static const String tasks = '/tasks';

  /// Detail routes are also the deep-link targets (Task 5):
  ///   pulsetrack://habit/:id    -> /habit/:id
  ///   pulsetrack://focus/:id    -> /focus/:id
  static const String habitDetail = '/habit/:id';
  static const String focusSession = '/focus/:id';

  static String habitDetailFor(String id) => '/habit/$id';
  static String focusSessionFor(String id) => '/focus/$id';
}
