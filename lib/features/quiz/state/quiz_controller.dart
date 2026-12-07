import 'package:flutter/foundation.dart';
import 'package:tanampedia/core/network/api_exception.dart';

import '../data/models/quiz_question.dart';
import '../data/models/quiz_result.dart';
import '../data/quiz_repository.dart';

enum QuizState { initial, loading, ready, submitting, result, empty, error }

class QuizController extends ChangeNotifier {
  QuizController({
    QuizRepository? repository,
    required String? Function() tokenProvider,
    Future<void> Function()? onRewardReceived,
  })  : _repository = repository ?? QuizRepository(),
        _tokenProvider = tokenProvider,
        _onRewardReceived = onRewardReceived;

  final QuizRepository _repository;
  final String? Function() _tokenProvider;
  final Future<void> Function()? _onRewardReceived;

  QuizState state = QuizState.initial;
  QuizQuestion? question;
  QuizResult? result;
  String? answerToken;
  DateTime? nextReset;
  int? selectedOption;
  String errorMessage = '';
  bool _disposed = false;
  int _requestId = 0;

  bool get isLoading => state == QuizState.loading;
  bool get isSubmitting => state == QuizState.submitting;

  Future<void> loadTodayQuiz() async {
    final token = _tokenProvider();
    if (token == null || token.isEmpty) {
      _setError('Sesi tidak valid. Silakan login kembali.');
      return;
    }

    final requestId = ++_requestId;
    state = QuizState.loading;
    errorMessage = '';
    selectedOption = null;
    _notify();

    try {
      final response = await _repository.getTodayQuiz(token);
      if (_disposed || requestId != _requestId) return;
      question = response.question;
      result = response.result;
      answerToken = response.answerToken;
      nextReset = response.status.nextReset;
      if (result != null) {
        state = QuizState.result;
      } else if (question != null && answerToken != null) {
        state = QuizState.ready;
      } else {
        state = QuizState.empty;
      }
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;
      _setError(error.message);
    } catch (_) {
      if (_disposed || requestId != _requestId) return;
      _setError('Terjadi kesalahan tak terduga. Coba lagi.');
    }
    _notify();
  }

  void selectOption(int optionId) {
    if (state != QuizState.ready) return;
    selectedOption = optionId;
    _notify();
  }

  Future<void> submitAnswer() async {
    if (state != QuizState.ready || selectedOption == null || answerToken == null) {
      return;
    }
    final token = _tokenProvider();
    if (token == null || token.isEmpty) {
      _setError('Sesi tidak valid. Silakan login kembali.');
      return;
    }

    final requestId = ++_requestId;
    state = QuizState.submitting;
    errorMessage = '';
    _notify();
    try {
      final response = await _repository.submitAnswer(
        token: token,
        answerToken: answerToken!,
        optionId: selectedOption!,
      );
      if (_disposed || requestId != _requestId) return;
      result = response.result;
      nextReset = response.nextReset;
      state = QuizState.result;
      if (response.rewardReceived) await _onRewardReceived?.call();
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;
      _setError(error.message);
    } catch (_) {
      if (_disposed || requestId != _requestId) return;
      _setError('Terjadi kesalahan tak terduga. Coba lagi.');
    }
    _notify();
  }

  Future<void> retryQuiz() async {
    if (state != QuizState.result || result?.isCorrect == true) return;
    await loadTodayQuiz();
  }

  void _setError(String message) {
    state = QuizState.error;
    errorMessage = message;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.close();
    super.dispose();
  }
}
