abstract final class ApiConstants {
  // Mobile mengambil data melalui Django REST Framework.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const String catalogPlantsPath = '/api/catalog/plants/';

  static String catalogPlantDetailPath(String slug) {
    return '$catalogPlantsPath$slug/';
  }

  static const String authRegisterPath = '/api/auth/register/';
  static const String authLoginPath = '/api/auth/login/';
  static const String authLogoutPath = '/api/auth/logout/';
  static const String authProfilePath = '/api/auth/profile/';
  static const String authProfilesPath = '/api/auth/profiles/';
  static const String forumQuestionsPath = '/api/forum/question/';
  static const String quizTodayPath = '/api/v1/quiz/';
  static const String quizAnswerPath = '/api/v1/quiz/jawab/';

  static String authProfileDetailPath(int id) {
    return '$authProfilesPath$id/';
  }

  static String forumQuestionDetailPath(int id) {
    return '$forumQuestionsPath$id/';
  }

  static String forumQuestionAnswersPath(int questionId) {
    return '${forumQuestionDetailPath(questionId)}answer/';
  }

  static String forumAnswerDeletePath(int answerId) {
    return '/api/forum/answer/$answerId/delete/';
  }

  static String forumAnswerUpvotePath(int answerId) {
    return '/api/forum/answer/$answerId/upvote/';
  }
}
