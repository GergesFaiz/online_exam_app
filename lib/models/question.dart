import 'dart:math';
import 'package:html_unescape/html_unescape.dart';

class Question {
  final String id;
  final String text;
  final List<String> options;
  final int correctAnswerIndex;

  Question._({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final unescape = HtmlUnescape();
    final incorrectAnswers = (json['incorrect_answers'] as List).map((e) => unescape.convert(e.toString())).toList();
    final correctAnswer = unescape.convert(json['correct_answer'].toString());
    
    final options = [...incorrectAnswers, correctAnswer];
    // Randomize the order of options
    options.shuffle(Random());

    // Find the index of the correct answer after shuffling
    final correctAnswerIndex = options.indexOf(correctAnswer);

    return Question._(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // No unique ID from API, so generating one.
      text: unescape.convert(json['question'].toString()),
      options: options,
      correctAnswerIndex: correctAnswerIndex,
    );
  }
}
