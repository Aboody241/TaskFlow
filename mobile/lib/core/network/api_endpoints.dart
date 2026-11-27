/// Authoritative API endpoints matching backend/taskflow_backend_docs/API_CONTRACT.md
class ApiEndpoints {
  const ApiEndpoints._();

  // Authentication
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String changePassword = '/auth/change-password';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // Projects
  static const String projects = '/projects';
  static String project(String id) => '/projects/$id';

  // Tasks
  static const String tasks = '/tasks';
  static String task(String id) => '/tasks/$id';
  static String taskStatus(String id) => '/tasks/$id/status';

  // Dashboard
  static const String dashboard = '/dashboard';
}
