import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:online_exam_app/models/exam.dart';
import 'package:online_exam_app/screens/exam_details_screen.dart';
import 'package:online_exam_app/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ResultsScreen extends StatefulWidget {
  final Exam exam;
  final int score;
  final int totalQuestions;

  const ResultsScreen({
    super.key,
    required this.exam,
    required this.score,
    required this.totalQuestions,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  @override
  void initState() {
    super.initState();
    _saveResult();
  }

  Future<void> _saveResult() async {
    if (widget.totalQuestions == 0) return; // Avoid saving empty results

    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('exam_history') ?? [];

    final resultData = {
      'examTitle': widget.exam.title,
      'score': widget.score,
      'totalQuestions': widget.totalQuestions,
      'date': DateTime.now().toIso8601String(),
    };

    history.add(jsonEncode(resultData));
    await prefs.setStringList('exam_history', history);
  }

  void _retryExam() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ExamDetailsScreen(exam: widget.exam),
      ),
    );
  }

  void _backToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double percentage = widget.totalQuestions > 0 ? (widget.score / widget.totalQuestions) * 100 : 0;
    final bool passed = percentage >= 50;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Results'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                passed ? 'Passed' : 'Failed',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: passed ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 150,
                width: 150,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(passed ? Colors.green : Colors.red),
                    ),
                    Center(
                      child: Text(
                        '${percentage.toStringAsFixed(0)}%',
                        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'You answered ${widget.score} out of ${widget.totalQuestions} questions correctly.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _retryExam,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                  child: const Text('Retry', style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _backToHome,
                child: const Text('Back to Home', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
