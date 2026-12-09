import 'dart:collection';

import 'package:flutter/material.dart';

import '../../data/models/guided_answer_model.dart';
import '../../data/models/guided_question_model.dart';
import '../../data/models/question_response_model.dart';
import '../../domain/entities/add_item_data.dart';
import '../../domain/repository/add_items_repository.dart';

class QuestionProvider extends ChangeNotifier {
  QuestionProvider(this._repository);

  final AddItemRepository _repository;

  static const int _safetyMaxRounds = 5;

  bool _isGenerateLoading = false;
  bool get isGenerateLoading => _isGenerateLoading;

  void setIsGenerateLoading(bool value) {
    _isGenerateLoading = value;
    notifyListeners();
  }

  bool _loading = false;
  bool get isLoading => _loading;

  bool _ploading = false;
  bool get postLoading => _ploading;

  bool _taskGenerating = false;
  bool get taskGenerating => _taskGenerating;

  String _error = '';
  String get message => _error;

  String _qItemId = '';
  String get qItemId => _qItemId;

  String _category = ItemCategory.vehicle;
  String get category => _category;

  bool get isGuidedFlow => _category != ItemCategory.vehicle;

  QuestionsResponse? _questionResponse;
  QuestionsResponse? get questionResponse => _questionResponse;

  QuestionsResponse? _answeredResponse;
  QuestionsResponse? get answeredResponse => _answeredResponse;

  int _round = 1;
  int get round => _round;

  bool _guidedLoaded = false;

  bool get guidedLoaded => _guidedLoaded;

  List<GuidedQuestion> _pending = const [];

  List<GuidedQuestion> get pendingQuestions => UnmodifiableListView(_pending);

  final List<AnsweredQuestion> _answered = [];

  List<AnsweredQuestion> get answeredQuestions =>
      UnmodifiableListView(_answered);

  bool get guidedFinished => _guidedLoaded && _pending.isEmpty;

  void reset() {
    _clearFlow();
    _isGenerateLoading = false;
    notifyListeners();
  }

  void _clearFlow() {
    _loading = false;
    _ploading = false;
    _taskGenerating = false;
    _error = '';
    _qItemId = '';
    _category = ItemCategory.vehicle;
    _questionResponse = null;
    _answeredResponse = null;
    _round = 1;
    _guidedLoaded = false;
    _pending = const [];
    _answered.clear();
  }

  Future<void> start({
    required String itemId,
    required String category,
  }) async {
    _clearFlow();
    _qItemId = itemId;
    _category = category;
    notifyListeners();

    if (isGuidedFlow) {
      await _loadGuidedQuestions(itemId);
    } else {
      await getQuestion(itemId);
    }
  }

  Future<void> setQId(String id) =>
      start(itemId: id, category: ItemCategory.vehicle);

  Future<void> getQuestion(String id) async {
    _loading = true;
    _error = '';
    notifyListeners();

    final result = await _repository.getQuestion(id);

    if (_qItemId != id) return;

    if (result != null) {
      _questionResponse = result;
    } else {
      _error = 'Failed to load questions';
    }

    _loading = false;
    notifyListeners();
  }

  Future<bool> answerQuestions(List<String> answers) async {
    if (_ploading) return false;

    final itemId = _qItemId;
    _ploading = true;
    _error = '';
    notifyListeners();

    final result = await _repository.answerQuestions(
      itemId: itemId,
      answers: answers,
    );

    if (_qItemId != itemId) return false;

    if (result != null) {
      _answeredResponse = result;
    } else {
      _error = 'Failed to answer questions';
    }

    _ploading = false;
    notifyListeners();

    return result != null;
  }

  Future<void> _loadGuidedQuestions(String itemId) async {
    _loading = true;
    _error = '';
    notifyListeners();

    final result = await _repository.getGuidedQuestions(itemId);

    if (_qItemId != itemId) return;

    if (result != null) {
      _ingest(result);
      _guidedLoaded = true;
    } else {
      _error = 'Failed to load questions';
    }

    _loading = false;
    notifyListeners();
  }

  Future<bool> submitGuidedAnswers(List<GuidedAnswer> answers) async {
    if (_ploading) return false;

    final itemId = _qItemId;
    final submitted = List<GuidedQuestion>.of(_pending);

    _ploading = true;
    _error = '';
    notifyListeners();

    final result = await _repository.submitGuidedAnswers(
      itemId: itemId,
      answers: answers,
    );

    if (_qItemId != itemId) return false;

    var accepted = false;
    if (result != null) {
      _rememberSubmitted(submitted, answers);
      _ingest(result);
      accepted = true;
    } else {
      _error = 'Failed to submit answers';
    }

    _ploading = false;
    notifyListeners();
    return accepted;
  }

  void _ingest(GuidedQuestionsResponse response) {
    _round = response.round;

    final pending = <GuidedQuestion>[];
    for (final question in response.questions) {
      if (question.isAnswered) {
        _addAnswered(
          AnsweredQuestion(
            id: question.id,
            round: question.round,
            question: question.text,
            answer: question.skipped ? 'Skipped' : formatAnswer(question.answer),
            skipped: question.skipped,
          ),
        );
      } else {
        pending.add(question);
      }
    }

    _pending = response.round > _safetyMaxRounds ? const [] : pending;
  }

  void _rememberSubmitted(
      List<GuidedQuestion> questions,
      List<GuidedAnswer> answers,
      ) {
    final byQuestionId = {for (final a in answers) a.questionId: a};

    for (final question in questions) {
      final answer = byQuestionId[question.questionId];
      final skipped = answer == null || answer.isSkipped;
      _addAnswered(
        AnsweredQuestion(
          id: question.id,
          round: question.round,
          question: question.text,
          answer: (answer == null || answer.isSkipped)
              ? 'Skipped'
              : answer.displayValue,
          skipped: skipped,
        ),
      );
    }
  }

  void _addAnswered(AnsweredQuestion item) {
    if (_answered.any((existing) => existing.id == item.id)) return;
    _answered.add(item);
  }

  Future<bool> generateTasks() async {
    if (_taskGenerating) return false;

    final itemId = _qItemId;
    _taskGenerating = true;
    _error = '';
    notifyListeners();

    final success = await _repository.generateTasks(itemId: itemId);

    if (!success) {
      _error = 'Failed to generate tasks';
    }

    _taskGenerating = false;
    notifyListeners();

    return success;
  }
}