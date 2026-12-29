import 'package:flutter/foundation.dart';
import '../models/country.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// MVVM ViewModel handling Quiz progression, scoring & Firestore stamp saving.
class QuizViewModel extends ChangeNotifier {
  final Country country;

  QuizViewModel({required this.country});

  int _currentQuestionIndex = 0;
  int? _selectedOptionIndex;
  bool _hasCheckedAnswer = false;
  int _score = 0;
  bool _isQuizCompleted = false;

  int get currentQuestionIndex => _currentQuestionIndex;
  int? get selectedOptionIndex => _selectedOptionIndex;
  bool get hasCheckedAnswer => _hasCheckedAnswer;
  int get score => _score;
  bool get isQuizCompleted => _isQuizCompleted;
  int get totalQuestions => country.quiz.length;
  QuizQuestion get currentQuestion => country.quiz[_currentQuestionIndex];
  double get progress =>
      totalQuestions == 0 ? 0.0 : (_currentQuestionIndex + 1) / totalQuestions;

  void selectOption(int index) {
    if (_hasCheckedAnswer) return;
    _selectedOptionIndex = index;
    notifyListeners();
  }

  void checkAnswer() {
    if (_selectedOptionIndex == null || _hasCheckedAnswer) return;
    _hasCheckedAnswer = true;
    if (_selectedOptionIndex == currentQuestion.correctIndex) {
      _score++;
    }
    notifyListeners();
  }

  Future<void> nextQuestion() async {
    if (_currentQuestionIndex < country.quiz.length - 1) {
      _currentQuestionIndex++;
      _selectedOptionIndex = null;
      _hasCheckedAnswer = false;
      notifyListeners();
      return;
    }

    _isQuizCompleted = true;
    country.isStampCollected = true;
    notifyListeners();

    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      await FirestoreService.instance.saveStamp(
        uid,
        country.id,
        quizScore: _score,
        totalQuestions: country.quiz.length,
      );
    }
  }

  void restartQuiz() {
    _currentQuestionIndex = 0;
    _selectedOptionIndex = null;
    _hasCheckedAnswer = false;
    _score = 0;
    _isQuizCompleted = false;
    notifyListeners();
  }
}
