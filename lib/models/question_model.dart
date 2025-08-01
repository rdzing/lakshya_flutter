import 'package:uuid/uuid.dart';

var uuid = const Uuid();

class MCQOption {
  String id;
  String text;
  String? optionImageUrl;
  bool isCorrect;
  bool showTextWithImage;

  MCQOption({
    String? id,
    required this.text,
    this.optionImageUrl,
    required this.isCorrect,
    required this.showTextWithImage,
  }) : id = id ?? uuid.v4();

  factory MCQOption.fromJson(Map<String, dynamic> json) {
    return MCQOption(
      id: json["id"],
      text: json["text"],
      optionImageUrl: json["optionImageUrl"],
      isCorrect: json["isCorrect"],
      showTextWithImage: json["showTextWithImage"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "text": text,
      "optionImageUrl": optionImageUrl,
      "isCorrect": isCorrect,
      "showTextWithImage": showTextWithImage,
    };
  }
}

class Question {
  String id;
  String instruction;
  String description;
  String? questionImageUrl;
  String? supportingText;
  bool isFluencyQuestion;
  List<MCQOption> mcqOptions;
  String? expectedSentence;
  bool showExpectedSentence;
  bool evaluateWPM;
  bool evaluateAccuracy;
  bool evaluateProblematicWords;

  Question({
    String? id,
    required this.instruction,
    required this.description,
    this.questionImageUrl,
    this.supportingText,
    required this.isFluencyQuestion,
    required this.mcqOptions,
    this.expectedSentence,
    required this.showExpectedSentence,
    required this.evaluateWPM,
    required this.evaluateAccuracy,
    required this.evaluateProblematicWords,
  }) : id = id ?? uuid.v4();

  factory Question.fromJson(Map<String, dynamic> json) {
    var mcqOptionsList = json["mcqOptions"] as List;
    List<MCQOption> mcqOptions = mcqOptionsList
        .map((optionJson) => MCQOption.fromJson(optionJson))
        .toList();

    return Question(
      id: json["id"],
      instruction: json["instruction"],
      description: json["description"],
      questionImageUrl: json["questionImageUrl"],
      supportingText: json["supportingText"],
      isFluencyQuestion: json["isFluencyQuestion"],
      mcqOptions: mcqOptions,
      expectedSentence: json["expectedSentence"],
      showExpectedSentence: json["showExpectedSentence"],
      evaluateWPM: json["evaluateWPM"],
      evaluateAccuracy: json["evaluateAccuracy"],
      evaluateProblematicWords: json["evaluateProblematicWords"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "instruction": instruction,
      "description": description,
      "questionImageUrl": questionImageUrl,
      "supportingText": supportingText,
      "isFluencyQuestion": isFluencyQuestion,
      "mcqOptions": mcqOptions.map((option) => option.toJson()).toList(),
      "expectedSentence": expectedSentence,
      "showExpectedSentence": showExpectedSentence,
      "evaluateWPM": evaluateWPM,
      "evaluateAccuracy": evaluateAccuracy,
      "evaluateProblematicWords": evaluateProblematicWords,
    };
  }
}

class QuestionPaper {
  String id;
  String paperTitle;
  String selectedGrade;
  String selectedSubject;
  String selectedMonth;
  List<Question> questions;
  DateTime createdAt;

  QuestionPaper({
    String? id,
    required this.paperTitle,
    required this.selectedGrade,
    required this.selectedSubject,
    required this.selectedMonth,
    required this.questions,
    required this.createdAt,
  }) : id = id ?? uuid.v4();

  factory QuestionPaper.fromJson(Map<String, dynamic> json) {
    var questionsList = json["questions"] as List;
    List<Question> questions = questionsList
        .map((questionJson) => Question.fromJson(questionJson))
        .toList();

    return QuestionPaper(
      id: json["id"],
      paperTitle: json["paperTitle"],
      selectedGrade: json["selectedGrade"],
      selectedSubject: json["selectedSubject"],
      selectedMonth: json["selectedMonth"],
      questions: questions,
      createdAt: DateTime.parse(json["createdAt"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "paperTitle": paperTitle,
      "selectedGrade": selectedGrade,
      "selectedSubject": selectedSubject,
      "selectedMonth": selectedMonth,
      "questions": questions.map((question) => question.toJson()).toList(),
      "createdAt": createdAt.toIso8601String(),
    };
  }
}


