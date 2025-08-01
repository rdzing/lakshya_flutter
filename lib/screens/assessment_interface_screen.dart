import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_ll_up/models/question_model.dart';
// import 'package:flutter_ll_up/supabase_config.dart';
import 'package:uuid/uuid.dart';
import 'package:record/record.dart';
// import 'package:flutter_ll_up/widgets/guiding_character.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_ll_up/services/ai_service.dart';
import 'package:flutter_ll_up/widgets/guiding_character.dart';
import 'package:flutter_ll_up/screens/assessment_report_screen.dart';

var uuid = const Uuid();

class StudentAnswer {
  String questionId;
  String? selectedOptionId;
  String? recordedAudioPath;
  // Placeholder for fluency result
  Map<String, dynamic>? fluencyResult;

  StudentAnswer({
    required this.questionId,
    this.selectedOptionId,
    this.recordedAudioPath,
    this.fluencyResult,
  });

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'selectedOptionId': selectedOptionId,
      'recordedAudioPath': recordedAudioPath,
      'fluencyResult': fluencyResult,
    };
  }

  factory StudentAnswer.fromJson(Map<String, dynamic> json) {
    return StudentAnswer(
      questionId: json['questionId'],
      selectedOptionId: json['selectedOptionId'],
      recordedAudioPath: json['recordedAudioPath'],
      fluencyResult: json['fluencyResult'],
    );
  }
}

class AssessmentInterfaceScreen extends StatefulWidget {
  final String studentName;
  final String grade;
  final String subject;

  const AssessmentInterfaceScreen({
    super.key,
    required this.studentName,
    required this.grade,
    required this.subject,
  });

  @override
  State<AssessmentInterfaceScreen> createState() =>
      _AssessmentInterfaceScreenState();
}

class _AssessmentInterfaceScreenState extends State<AssessmentInterfaceScreen> {

  bool _isLoadingPaper = true;
  bool _isSubmitting = false;
  QuestionPaper? _assessmentPaper;
  int _currentQuestionIndex = 0;
  List<StudentAnswer> _studentAnswers = [];
  String? _error;

  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AIService _aiService = AIService();
  bool _isRecording = false;
  String? _currentRecordingPath;
  bool _isEvaluatingFluency = false;

  final GlobalKey<GuidingCharacterState> _guidingCharacterKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fetchPaper();
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _fetchPaper() async {
    setState(() {
      _isLoadingPaper = true;
      _error = null;
    });
    try {
      final response = await Supabase.instance.client
          .from("questionPapers")
          .select("*")
          .eq("selectedGrade", widget.grade)
          .eq("selectedSubject", widget.subject);

      if (response.isEmpty) {
        setState(() {
          _error =
              "No question papers found for ${widget.grade}, Subject: ${widget.subject}.";
        });
        return;
      }

      final List<Question> allQuestions = [];
      for (var paperData in response) {
        final paper = QuestionPaper.fromJson(paperData);
        allQuestions.addAll(paper.questions);
      }

      if (allQuestions.isEmpty) {
        setState(() {
          _error =
              "Found papers for ${widget.grade} ${widget.subject}, but they have no questions.";
        });
        return;
      }

      // Shuffle questions (Fisher-Yates shuffle)
      allQuestions.shuffle();

      final combinedPaper = QuestionPaper(
        paperTitle: "${widget.grade} ${widget.subject} Assessment",
        selectedGrade: widget.grade,
        selectedSubject: widget.subject,
        selectedMonth: DateTime.now().month.toString(), // Simplified month
        questions: allQuestions,
        createdAt: DateTime.now(),
      );

      setState(() {
        _assessmentPaper = combinedPaper;
        _studentAnswers = allQuestions
            .map((q) => StudentAnswer(questionId: q.id))
            .toList();
      });
      _guidingCharacterKey.currentState?.updateMessage(
        "Welcome to the assessment! Let's begin.",
      );
    } catch (e) {
      setState(() {
        _error = "Failed to load question paper: $e";
      });
    } finally {
      setState(() {
        _isLoadingPaper = false;
      });
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        // Generate a file path for the recording
        final filePath =
            '/tmp/assessment_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(const RecordConfig(), path: filePath);
        setState(() {
          _isRecording = true;
          _currentRecordingPath = filePath;
        });
        final state = _guidingCharacterKey.currentState;
        if (state != null) {
          state.updateMessage("Recording started. Speak clearly!");
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to start recording: $e")));
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _audioRecorder.stop();
      if (_currentRecordingPath != null) {
        setState(() {
          _isRecording = false;
          _studentAnswers[_currentQuestionIndex].recordedAudioPath =
              _currentRecordingPath;
        });
        final state = _guidingCharacterKey.currentState;
        if (state != null) {
          state.updateMessage("Recording stopped. Evaluating your fluency...");
        }
        _evaluateFluency(); // Trigger evaluation after recording stops
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to stop recording: $e")));
    }
  }

  Future<void> _playRecording() async {
    if (_studentAnswers[_currentQuestionIndex].recordedAudioPath != null) {
      Source urlSource = DeviceFileSource(
        _studentAnswers[_currentQuestionIndex].recordedAudioPath!,
      );
      await _audioPlayer.play(urlSource);
      _guidingCharacterKey.currentState?.updateMessage(
        "Playing back your recording.",
      );
    }
  }

  void _evaluateFluency() async {
    setState(() {
      _isEvaluatingFluency = true;
    });
    final currentQuestion = _assessmentPaper!.questions[_currentQuestionIndex];
    if (currentQuestion.expectedSentence != null &&
        _studentAnswers[_currentQuestionIndex].recordedAudioPath != null) {
      try {
        final result = await _aiService.evaluateStudentFluency(
          expectedSentence: currentQuestion.expectedSentence!,
          recordedAudioPath:
              _studentAnswers[_currentQuestionIndex].recordedAudioPath!,
        );
        setState(() {
          _studentAnswers[_currentQuestionIndex].fluencyResult = result;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Fluency evaluation complete.")),
        );
        _guidingCharacterKey.currentState?.updateMessage(
          "Fluency evaluation complete! You did great.",
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to evaluate fluency: $e")),
        );
        _guidingCharacterKey.currentState?.updateMessage(
          "Oops, something went wrong with fluency evaluation.",
        );
      }
    }
    setState(() {
      _isEvaluatingFluency = false;
    });
  }
  void _handleAnswerSelect(String questionId, String selectedOptionId) {
    setState(() {
      _studentAnswers[_currentQuestionIndex].selectedOptionId = selectedOptionId;
    });
    final state = _guidingCharacterKey.currentState;
    if (state != null) {
      state.updateMessage("Good choice!");
    }
    // TODO: Add feedback audio for correct/incorrect answers
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _assessmentPaper!.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      final state = _guidingCharacterKey.currentState;
      if (state != null) {
        state.updateMessage("Next question!");
      }
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
      final state = _guidingCharacterKey.currentState;
      if (state != null) {
        state.updateMessage("Going back to the previous question.");
      }
    }
  }

  Future<void> _submitAssessment() async {
    setState(() {
      _isSubmitting = true;
    });
    final state = _guidingCharacterKey.currentState;
    if (state != null) {
      state.updateMessage("Submitting your assessment...");
    }
    try {
      // Upload recorded audio files to Supabase Storage
      for (var i = 0; i < _studentAnswers.length; i++) {
        final answer = _studentAnswers[i];
        if (answer.recordedAudioPath != null) {
          // In a real app, you'd read the file bytes and upload.
          // For now, we'll just use the path as a placeholder.
        }
      }

      // Prepare submission payload
      final submissionPayload = {
        "student_name": widget.studentName,
        "grade": widget.grade,
        "subject": widget.subject,
        "question_paper_id": _assessmentPaper!.id,
        "submitted_at": DateTime.now().toIso8601String(),
        "answers": _studentAnswers.map((e) => e.toJson()).toList(),
        // Add summary and AI report data here (placeholders for now)
        "summary": {"mcqCorrect": 0, "mcqIncorrect": 0, "mcqTotal": 0},
      };

      // Generate AI report
      final reportData = await _aiService.generateStudentReport(
        submission: submissionPayload,
        questionPaper: _assessmentPaper!.toJson(),
      );

      submissionPayload.addAll({
        "aser_level": reportData["aserLevel"],
        "nipun_bharat_analysis": reportData["nipunBharatAnalysis"],
        "nipun_bharat_goal_met": reportData["nipunBharatGoalMet"],
        "recommendations": reportData["recommendations"],
        "skill_scores": reportData["skillScores"],
      });

      await Supabase.instance.client
          .from("assessment_submissions")
          .insert(submissionPayload);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Assessment submitted successfully!")),
      );
      if (state != null) {
        state.updateMessage("Assessment submitted successfully! Great job!");
      }
      
      // Navigate to assessment report screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const AssessmentReportScreen(),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to submit assessment: $e")));
      if (state != null) {
        state.updateMessage("Failed to submit assessment. Please try again.");
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

@override
Widget build(BuildContext context) {
  if (_isLoadingPaper) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }

  if (_error != null) {
    return Scaffold(
      appBar: AppBar(title: const Text("Assessment Error")),
      body: Center(child: Text(_error!)),
    );
  }

  if (_assessmentPaper == null || _assessmentPaper!.questions.isEmpty) {
    return Scaffold(
      appBar: AppBar(title: const Text("No Questions")),
      body: const Center(
        child: Text("No questions available for this assessment."),
      ),
    );
  }

  final currentQuestion = _assessmentPaper!.questions[_currentQuestionIndex];
  final currentStudentAnswer = _studentAnswers[_currentQuestionIndex];

  return Scaffold(
    appBar: AppBar(
      title: Text(
        "Question ${_currentQuestionIndex + 1} of ${_assessmentPaper!.questions.length}",
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GuidingCharacter(
            key: _guidingCharacterKey,
            initialMessage:
                "Hello! I am your guiding elephant. Let's start the assessment!",
          ),
          const SizedBox(height: 16.0),
          Text(
            currentQuestion.instruction,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8.0),
          Text(
            currentQuestion.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (currentQuestion.questionImageUrl != null)
            Image.network(currentQuestion.questionImageUrl!),
          if (currentQuestion.supportingText != null)
            Text(currentQuestion.supportingText!),
          const SizedBox(height: 16.0),
          if (currentQuestion.isFluencyQuestion)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Expected Sentence: ${currentQuestion.expectedSentence}"),
                ElevatedButton(
                  onPressed: _isRecording ? _stopRecording : _startRecording,
                  child: Text(
                    _isRecording ? "Stop Recording" : "Start Recording",
                  ),
                ),
                if (currentStudentAnswer.recordedAudioPath != null)
                  ElevatedButton(
                    onPressed: _playRecording,
                    child: const Text("Play Recording"),
                  ),
                if (_isEvaluatingFluency) const CircularProgressIndicator(),
                if (currentStudentAnswer.fluencyResult != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Transcribed: ${currentStudentAnswer.fluencyResult!["transcribedText"]}",
                      ),
                      Text(
                        "WPM: ${currentStudentAnswer.fluencyResult!["wordsPerMinute"]}",
                      ),
                      Text(
                        "Accuracy: ${currentStudentAnswer.fluencyResult!["accuracy"]}",
                      ),
                    ],
                  ),
              ],
            )
          else
            Column(
              children: currentQuestion.mcqOptions.map((option) {
                return RadioListTile<String>(
                  title: Text(option.text),
                  value: option.id,
                  groupValue: currentStudentAnswer.selectedOptionId,
                  onChanged: (value) {
                    if (value != null) {
                      _handleAnswerSelect(currentQuestion.id, value);
                    }
                  },
                );
              }).toList(),
            ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: _currentQuestionIndex > 0 ? _previousQuestion : null,
                child: const Text("Previous"),
              ),
              ElevatedButton(
                onPressed:
                    _currentQuestionIndex <
                        _assessmentPaper!.questions.length - 1
                    ? _nextQuestion
                    : _submitAssessment,
                child: Text(
                  _currentQuestionIndex < _assessmentPaper!.questions.length - 1
                      ? "Next"
                      : "Submit Assessment",
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

// End of _AssessmentInterfaceScreenState
