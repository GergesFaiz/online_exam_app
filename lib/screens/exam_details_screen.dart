import 'package:flutter/material.dart';
import 'package:online_exam_app/data/exam_repository.dart';
import 'package:online_exam_app/models/exam.dart';
import 'package:online_exam_app/models/question.dart';
import 'package:online_exam_app/screens/results_screen.dart';

class ExamDetailsScreen extends StatefulWidget {
  final Exam exam;

  const ExamDetailsScreen({super.key, required this.exam});

  @override
  State<ExamDetailsScreen> createState() => _ExamDetailsScreenState();
}

class _ExamDetailsScreenState extends State<ExamDetailsScreen> {
  late Future<List<Question>> _questionsFuture;
  final ExamRepository _examRepository = ExamRepository();

  @override
  void initState() {
    super.initState();
    _questionsFuture = _examRepository.fetchQuestions(widget.exam.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exam.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: FutureBuilder<List<Question>>(
        future: _questionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error loading questions: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No questions found for this exam.'));
          } else {
            // Pass the exam object to the session
            return ExamSession(exam: widget.exam, questions: snapshot.data!);
          }
        },
      ),
    );
  }
}

class ExamSession extends StatefulWidget {
  final Exam exam; // Added exam
  final List<Question> questions;

  const ExamSession({super.key, required this.exam, required this.questions});

  @override
  State<ExamSession> createState() => _ExamSessionState();
}

class _ExamSessionState extends State<ExamSession> {
  int _currentQuestionIndex = 0;
  int? _selectedAnswerIndex;
  int _score = 0;

  void _selectAnswer(int index) {
    setState(() {
      _selectedAnswerIndex = index;
    });
  }

  void _nextQuestion() {
    if (_selectedAnswerIndex != null) {
      if (_selectedAnswerIndex == widget.questions[_currentQuestionIndex].correctAnswerIndex) {
        _score++;
      }
      if (_currentQuestionIndex < widget.questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _selectedAnswerIndex = null;
        });
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            // Pass the full exam object to the results screen
            builder: (context) => ResultsScreen(
              exam: widget.exam,
              score: _score,
              totalQuestions: widget.questions.length,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentQuestionIndex];
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question ${_currentQuestionIndex + 1} of ${widget.questions.length}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Text(
            question.text,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          ...List.generate(question.options.length, (index) {
            return _buildOption(index, question.options[index]);
          }),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedAnswerIndex != null ? _nextQuestion : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
              ),
              child: const Text('Next', style: TextStyle(color: Colors.white, fontSize: 18)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildOption(int index, String text) {
    final isSelected = _selectedAnswerIndex == index;
    return GestureDetector(
      onTap: () => _selectAnswer(index),
      child: Card(
        color: isSelected ? Colors.blueAccent.withOpacity(0.3) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: isSelected ? Colors.blueAccent : Colors.grey.shade300),
        ),
        margin: const EdgeInsets.only(bottom: 12.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            text,
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
