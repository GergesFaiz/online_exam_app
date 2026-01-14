import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:online_exam_app/models/exam.dart';
import 'package:online_exam_app/models/question.dart';

class ExamRepository {
  Future<List<Exam>> fetchExams() async {
    await Future.delayed(const Duration(seconds: 1));
    return const [
      Exam(id: '9', title: 'General Knowledge', description: 'A variety of topics.'),
      Exam(id: '30', title: 'Computer Science', description: 'Test your computer knowledge.'),
      Exam(id: '17', title: 'Science & Nature', description: 'From biology to astronomy.'),
      Exam(id: '21', title: 'Sports', description: 'Test your sports trivia.'),
    ];
  }

  Future<List<Question>> fetchQuestions(String categoryId, {int amount = 10}) async {
    final url = 'https://opentdb.com/api.php?amount=$amount&category=$categoryId&type=multiple';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['response_code'] == 0) {
          final results = data['results'] as List;
          return results.map((json) => Question.fromJson(json)).toList();
        } else {
          throw Exception('API returned an error: ${data['response_code']}');
        }
      } else {
        throw Exception('Failed to load questions: ${response.statusCode}');
      }
    } catch (e) {
      // Consider more sophisticated error handling
      throw Exception('Failed to fetch questions: $e');
    }
  }
}
