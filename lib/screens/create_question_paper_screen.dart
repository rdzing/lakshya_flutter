import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_ll_up/models/question_model.dart';

class CreateQuestionPaperScreen extends StatefulWidget {
  final String? paperIdToEdit;

  const CreateQuestionPaperScreen({super.key, this.paperIdToEdit});

  @override
  State<CreateQuestionPaperScreen> createState() =>
      _CreateQuestionPaperScreenState();
}

class _CreateQuestionPaperScreenState extends State<CreateQuestionPaperScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  String _paperTitle = '';
  String _selectedGrade = '';
  String _selectedSubject = '';
  String _selectedMonth = '';

  List<Question> _questions = [];
  Question? _currentQuestion;

  bool _isAddingQuestion = false;
  String? _editingQuestionId;
  bool _isSavingPaper = false;
  bool _isUploading = false;
  bool _isEditMode = false;
  bool _isLoadingPaper = false;

  XFile? _currentQuestionImageFile;
  String? _currentQuestionImagePreview;
  Map<String, XFile?> _mcqOptionImageFiles = {};
  Map<String, String?> _mcqOptionImagePreviews = {};

  final List<String> _grades = ['Grade 1', 'Grade 2'];
  final List<String> _subjects = ['English', 'Telugu', 'Numeracy'];
  final List<String> _months = [
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
    'January',
    'February',
    'March',
  ];

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.paperIdToEdit != null;
    _isLoadingPaper = widget.paperIdToEdit != null;
    if (_isEditMode) {
      _fetchPaper();
    } else {
      _resetCurrentQuestion();
    }
  }

  Future<void> _fetchPaper() async {
    try {
      final response = await Supabase.instance.client
          .from('questionPapers')
          .select('*')
          .eq('id', widget.paperIdToEdit!)
          .single();

      final data = response;

      setState(() {
        _paperTitle = data['paperTitle'];
        _selectedGrade = data['selectedGrade'];
        _selectedSubject = data['selectedSubject'];
        _selectedMonth = data['selectedMonth'];
        _questions = (data['questions'] as List)
            .map((q) => Question.fromJson(q))
            .toList();
      });
    } catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to fetch paper: $error')));
      Navigator.of(context).pop(); // Go back if paper not found/loaded
    } finally {
      setState(() {
        _isLoadingPaper = false;
      });
      _resetCurrentQuestion();
    }
  }

  void _resetCurrentQuestion() {
    setState(() {
      _currentQuestion = Question(
        instruction: '',
        description: '',
        isFluencyQuestion: false,
        mcqOptions: [
          MCQOption(text: '', isCorrect: false, showTextWithImage: true),
        ],
        showExpectedSentence: true,
        evaluateWPM: true,
        evaluateAccuracy: true,
        evaluateProblematicWords: true,
      );
      _currentQuestionImageFile = null;
      _currentQuestionImagePreview = null;
      _mcqOptionImageFiles = {};
      _mcqOptionImagePreviews = {};
    });
  }

  void _handleCurrentQuestionChange(String field, dynamic value) {
    setState(() {
      if (_currentQuestion != null) {
        switch (field) {
          case 'instruction':
            _currentQuestion = _currentQuestion!.copyWith(instruction: value);
            break;
          case 'description':
            _currentQuestion = _currentQuestion!.copyWith(description: value);
            break;
          case 'questionImageUrl':
            _currentQuestion = _currentQuestion!.copyWith(
              questionImageUrl: value,
            );
            break;
          case 'supportingText':
            _currentQuestion = _currentQuestion!.copyWith(
              supportingText: value,
            );
            break;
          case 'isFluencyQuestion':
            _currentQuestion = _currentQuestion!.copyWith(
              isFluencyQuestion: value,
            );
            break;
          case 'expectedSentence':
            _currentQuestion = _currentQuestion!.copyWith(
              expectedSentence: value,
            );
            break;
          case 'showExpectedSentence':
            _currentQuestion = _currentQuestion!.copyWith(
              showExpectedSentence: value,
            );
            break;
          case 'evaluateWPM':
            _currentQuestion = _currentQuestion!.copyWith(evaluateWPM: value);
            break;
          case 'evaluateAccuracy':
            _currentQuestion = _currentQuestion!.copyWith(
              evaluateAccuracy: value,
            );
            break;
          case 'evaluateProblematicWords':
            _currentQuestion = _currentQuestion!.copyWith(
              evaluateProblematicWords: value,
            );
            break;
        }
      }
    });
  }

  void _handleMcqOptionChange(String optionId, String field, dynamic value) {
    setState(() {
      if (_currentQuestion != null) {
        _currentQuestion = _currentQuestion!.copyWith(
          mcqOptions: _currentQuestion!.mcqOptions.map((opt) {
            if (opt.id == optionId) {
              switch (field) {
                case 'text':
                  return opt.copyWith(text: value);
                case 'optionImageUrl':
                  return opt.copyWith(optionImageUrl: value);
                case 'isCorrect':
                  return opt.copyWith(isCorrect: value);
                case 'showTextWithImage':
                  return opt.copyWith(showTextWithImage: value);
              }
            }
            return opt;
          }).toList(),
        );
      }
    });
  }

  void _addMcqOption() {
    setState(() {
      _currentQuestion!.mcqOptions.add(
        MCQOption(text: '', isCorrect: false, showTextWithImage: true),
      );
    });
  }

  void _removeMcqOption(String optionId) {
    if (_currentQuestion!.mcqOptions.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('At least one option is required for MCQ.'),
        ),
      );
      return;
    }
    setState(() {
      _currentQuestion!.mcqOptions.removeWhere((opt) => opt.id == optionId);
      _mcqOptionImageFiles.remove(optionId);
      _mcqOptionImagePreviews.remove(optionId);
    });
  }

  Future<void> _pickImage(String type, String? optionId) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (type == 'question') {
          _currentQuestionImageFile = image;
          _currentQuestionImagePreview = image.path;
          _handleCurrentQuestionChange(
            'questionImageUrl',
            null,
          ); // Clear existing URL
        } else if (type == 'option' && optionId != null) {
          _mcqOptionImageFiles[optionId] = image;
          _mcqOptionImagePreviews[optionId] = image.path;
          _handleMcqOptionChange(
            optionId,
            'optionImageUrl',
            null,
          ); // Clear existing URL
        }
      });
    }
  }

  Future<String> _uploadImageToSupabase(XFile file, String path) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}-${file.name.replaceAll(' ', '_')}';
    final filePath = '$path/$fileName';

    final Uint8List fileBytes = await file.readAsBytes();

    await Supabase.instance.client.storage
        .from('leap12') // SUPABASE_IMAGE_BUCKET
        .uploadBinary(
          filePath,
          fileBytes,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
        );

    // If uploadBinary throws, it will be caught by the caller. Otherwise, response is the file path.

    final publicUrlResponse = Supabase.instance.client.storage
        .from('leap12')
        .getPublicUrl(filePath);

    // Return the public URL directly (assuming it's a String)
    return publicUrlResponse;
  }

  bool _validateQuestion(Question question) {
    if (question.instruction.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Instruction is required.')));
      return false;
    }
    if (question.description.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question Description is required.')),
      );
      return false;
    }
    if (question.isFluencyQuestion) {
      if (question.expectedSentence?.trim().isEmpty ?? true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Expected Sentence is required for fluency questions.',
            ),
          ),
        );
        return false;
      }
    } else {
      if (question.mcqOptions.every(
        (opt) =>
            opt.text.trim().isEmpty &&
            (opt.optionImageUrl?.trim().isEmpty ?? true) &&
            (_mcqOptionImageFiles[opt.id] == null),
      )) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Each MCQ option must have text or an uploaded image.',
            ),
          ),
        );
        return false;
      }
      if (question.mcqOptions.every((opt) => !opt.isCorrect)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('At least one MCQ option must be marked as correct.'),
          ),
        );
        return false;
      }
    }
    return true;
  }

  Future<void> _addQuestionToList() async {
    if (_currentQuestion == null || !_validateQuestion(_currentQuestion!))
      return;

    setState(() {
      _isUploading = true;
    });

    try {
      Question questionToAdd = _currentQuestion!;

      if (_currentQuestionImageFile != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uploading Question Image...')),
        );
        final uploadedUrl = await _uploadImageToSupabase(
          _currentQuestionImageFile!,
          'question_images',
        );
        questionToAdd = questionToAdd.copyWith(questionImageUrl: uploadedUrl);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Question Image Uploaded!')),
        );
      }

      List<MCQOption> updatedMcqOptions = [];
      for (var opt in questionToAdd.mcqOptions) {
        final optionFile = _mcqOptionImageFiles[opt.id];
        if (optionFile != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Uploading Image for Option ${opt.id}...')),
          );
          final uploadedUrl = await _uploadImageToSupabase(
            optionFile,
            'option_images',
          );
          updatedMcqOptions.add(opt.copyWith(optionImageUrl: uploadedUrl));
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Option Image Uploaded!')));
        } else {
          updatedMcqOptions.add(opt);
        }
      }
      questionToAdd = questionToAdd.copyWith(mcqOptions: updatedMcqOptions);

      setState(() {
        _questions.add(questionToAdd);
        _resetCurrentQuestion();
        _isAddingQuestion = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Question Added to Paper!')));
    } catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add question: $error')));
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<void> _updateQuestionInList() async {
    if (_currentQuestion == null ||
        !_validateQuestion(_currentQuestion!) ||
        _editingQuestionId == null)
      return;

    setState(() {
      _isUploading = true;
    });

    try {
      Question questionToUpdate = _currentQuestion!;

      if (_currentQuestionImageFile != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uploading Question Image...')),
        );
        final uploadedUrl = await _uploadImageToSupabase(
          _currentQuestionImageFile!,
          'question_images',
        );
        questionToUpdate = questionToUpdate.copyWith(
          questionImageUrl: uploadedUrl,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Question Image Uploaded!')),
        );
      }

      List<MCQOption> updatedMcqOptions = [];
      for (var opt in questionToUpdate.mcqOptions) {
        final optionFile = _mcqOptionImageFiles[opt.id];
        if (optionFile != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Uploading Image for Option ${opt.id}...')),
          );
          final uploadedUrl = await _uploadImageToSupabase(
            optionFile,
            'option_images',
          );
          updatedMcqOptions.add(opt.copyWith(optionImageUrl: uploadedUrl));
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Option Image Uploaded!')));
        } else {
          updatedMcqOptions.add(opt);
        }
      }
      questionToUpdate = questionToUpdate.copyWith(
        mcqOptions: updatedMcqOptions,
      );

      setState(() {
        final index = _questions.indexWhere((q) => q.id == _editingQuestionId);
        if (index != -1) {
          _questions[index] = questionToUpdate;
        }
        _resetCurrentQuestion();
        _editingQuestionId = null;
        _isAddingQuestion = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question Updated in Paper!')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update question: $error')),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _startEditQuestion(String questionId) {
    final questionToEdit = _questions.firstWhere((q) => q.id == questionId);
    setState(() {
      _currentQuestion = questionToEdit.copyWith(); // Create a copy to edit
      _editingQuestionId = questionId;
      _isAddingQuestion = true;
      _currentQuestionImageFile = null;
      _currentQuestionImagePreview = null;
      _mcqOptionImageFiles = {};
      _mcqOptionImagePreviews = {};
    });
  }

  void _cancelQuestionForm() {
    setState(() {
      _isAddingQuestion = false;
      _resetCurrentQuestion();
      _editingQuestionId = null;
    });
  }

  void _removeQuestionFromList(String questionId) {
    setState(() {
      _questions.removeWhere((q) => q.id == questionId);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Question Removed from Paper.')),
    );
  }

  void _moveQuestion(int index, String direction) {
    if ((direction == 'up' && index == 0) ||
        (direction == 'down' && index == _questions.length - 1)) {
      return;
    }

    setState(() {
      final newQuestions = List<Question>.from(_questions);
      final targetIndex = direction == 'up' ? index - 1 : index + 1;
      final temp = newQuestions[index];
      newQuestions[index] = newQuestions[targetIndex];
      newQuestions[targetIndex] = temp;
      _questions = newQuestions;
    });
  }

  Future<void> _savePaper() async {
    if (_paperTitle.trim().isEmpty ||
        _selectedGrade.isEmpty ||
        _selectedSubject.isEmpty ||
        _selectedMonth.isEmpty ||
        _questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please fill all paper details and add at least one question.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSavingPaper = true;
    });

    final paperPayload = {
      'paperTitle': _paperTitle,
      'selectedGrade': _selectedGrade,
      'selectedSubject': _selectedSubject,
      'selectedMonth': _selectedMonth,
      'questions': _questions.map((q) => q.toJson()).toList(),
    };

    try {
      if (_isEditMode) {
        await Supabase.instance.client
            .from('questionPapers')
            .update(paperPayload)
            .eq('id', widget.paperIdToEdit!);
      } else {
        await Supabase.instance.client.from('questionPapers').insert({
          ...paperPayload,
          'createdAt': DateTime.now().toIso8601String(),
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Paper Updated Successfully!'
                : 'Paper Saved Successfully!',
          ),
        ),
      );
      Navigator.of(context).pop(); // Go back to dashboard or manage papers
    } catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save paper: $error')));
    } finally {
      setState(() {
        _isSavingPaper = false;
      });
    }
  }

  bool get _isFluencySubject =>
      _selectedSubject == 'English' || _selectedSubject == 'Telugu';

  @override
  Widget build(BuildContext context) {
    if (_isLoadingPaper || _currentQuestion == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16.0),
              Text('Loading Question Editor...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${_isEditMode ? 'Edit' : 'Create'} Question Paper'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Card(
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Paper Details',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      initialValue: _paperTitle,
                      decoration: const InputDecoration(
                        labelText: 'Paper Title',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => setState(() => _paperTitle = value),
                      validator: (value) =>
                          value!.isEmpty ? 'Paper Title is required' : null,
                    ),
                    const SizedBox(height: 16.0),
                    DropdownButtonFormField<String>(
                      value: _selectedGrade.isEmpty ? null : _selectedGrade,
                      decoration: const InputDecoration(
                        labelText: 'Select Grade',
                        border: OutlineInputBorder(),
                      ),
                      items: _grades.map((grade) {
                        return DropdownMenuItem(
                          value: grade,
                          child: Text(grade),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => _selectedGrade = value!),
                      validator: (value) =>
                          value == null ? 'Grade is required' : null,
                    ),
                    const SizedBox(height: 16.0),
                    DropdownButtonFormField<String>(
                      value: _selectedSubject.isEmpty ? null : _selectedSubject,
                      decoration: const InputDecoration(
                        labelText: 'Select Subject',
                        border: OutlineInputBorder(),
                      ),
                      items: _subjects.map((subject) {
                        return DropdownMenuItem(
                          value: subject,
                          child: Text(subject),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => _selectedSubject = value!),
                      validator: (value) =>
                          value == null ? 'Subject is required' : null,
                    ),
                    const SizedBox(height: 16.0),
                    DropdownButtonFormField<String>(
                      value: _selectedMonth.isEmpty ? null : _selectedMonth,
                      decoration: const InputDecoration(
                        labelText: 'Select Month',
                        border: OutlineInputBorder(),
                      ),
                      items: _months.map((month) {
                        return DropdownMenuItem(
                          value: month,
                          child: Text(month),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => _selectedMonth = value!),
                      validator: (value) =>
                          value == null ? 'Month is required' : null,
                    ),
                  ],
                ),
              ),
            ),
            Card(
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Questions (${_questions.length})',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        if (!_isAddingQuestion)
                          ElevatedButton.icon(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                setState(() => _isAddingQuestion = true);
                              }
                            },
                            icon: const Icon(Icons.add_circle),
                            label: const Text('Add New Question'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    if (_questions.isEmpty && !_isAddingQuestion)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No questions added yet. Click "Add New Question" to start.',
                          ),
                        ),
                      ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _questions.length,
                      itemBuilder: (context, index) {
                        final question = _questions[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Q${index + 1}: ${question.instruction}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Text(question.description),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () =>
                                          _startEditQuestion(question.id),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () =>
                                          _removeQuestionFromList(question.id),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.arrow_upward),
                                      onPressed: () =>
                                          _moveQuestion(index, 'up'),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.arrow_downward),
                                      onPressed: () =>
                                          _moveQuestion(index, 'down'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    if (_isAddingQuestion && _currentQuestion != null)
                      Card(
                        margin: const EdgeInsets.only(top: 16.0),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _editingQuestionId != null
                                    ? 'Edit Question'
                                    : 'New Question',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16.0),
                              TextFormField(
                                initialValue: _currentQuestion!.instruction,
                                decoration: const InputDecoration(
                                  labelText: 'Instruction (one-line)',
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (value) =>
                                    _handleCurrentQuestionChange(
                                      'instruction',
                                      value,
                                    ),
                                validator: (value) => value!.isEmpty
                                    ? 'Instruction is required'
                                    : null,
                              ),
                              const SizedBox(height: 16.0),
                              TextFormField(
                                initialValue: _currentQuestion!.description,
                                decoration: const InputDecoration(
                                  labelText: 'Question Description',
                                  border: OutlineInputBorder(),
                                ),
                                maxLines: 3,
                                onChanged: (value) =>
                                    _handleCurrentQuestionChange(
                                      'description',
                                      value,
                                    ),
                                validator: (value) => value!.isEmpty
                                    ? 'Description is required'
                                    : null,
                              ),
                              const SizedBox(height: 16.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Questions (${_questions.length})',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        if (!_isAddingQuestion)
                          ElevatedButton.icon(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                setState(() => _isAddingQuestion = true);
                              }
                            },
                            icon: const Icon(Icons.add_circle),
                            label: const Text('Add New Question'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    // Fluency Question UI (when adding/editing a question)
                    if (_isAddingQuestion || _editingQuestionId != null)
                      Card(
                        color: Colors.green.shade50,
                        margin: const EdgeInsets.only(bottom: 16.0),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Switch(
                                    value: _currentQuestion?.isFluencyQuestion ?? false,
                                    onChanged: (val) => _handleCurrentQuestionChange('isFluencyQuestion', val),
                                    activeColor: Colors.green,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Fluency Question (Student reads aloud)',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                                  ),
                                ],
                              ),
                              if (_currentQuestion?.isFluencyQuestion ?? false) ...[
                                const SizedBox(height: 16),
                                Text(
                                  'Expected Sentence to Read/Evaluate',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  minLines: 2,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    hintText: 'Enter the sentence the student needs to read, or the ideal answer for evaluation',
                                    border: OutlineInputBorder(),
                                  ),
                                  controller: TextEditingController(text: _currentQuestion?.expectedSentence ?? ''),
                                  onChanged: (val) => _handleCurrentQuestionChange('expectedSentence', val),
                                ),
                                const SizedBox(height: 8),
                                CheckboxListTile(
                                  value: _currentQuestion?.showExpectedSentence ?? true,
                                  onChanged: (val) => _handleCurrentQuestionChange('showExpectedSentence', val),
                                  title: const Text('Show sentence to student during assessment'),
                                  controlAffinity: ListTileControlAffinity.leading,
                                ),
                                const SizedBox(height: 8),
                                Text('Speech Evaluation Parameters:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                CheckboxListTile(
                                  value: _currentQuestion?.evaluateWPM ?? true,
                                  onChanged: (val) => _handleCurrentQuestionChange('evaluateWPM', val),
                                  title: const Text('Words Per Minute (WPM)'),
                                  controlAffinity: ListTileControlAffinity.leading,
                                ),
                                CheckboxListTile(
                                  value: _currentQuestion?.evaluateAccuracy ?? true,
                                  onChanged: (val) => _handleCurrentQuestionChange('evaluateAccuracy', val),
                                  title: const Text('Accuracy Score'),
                                  controlAffinity: ListTileControlAffinity.leading,
                                ),
                                CheckboxListTile(
                                  value: _currentQuestion?.evaluateProblematicWords ?? true,
                                  onChanged: (val) => _handleCurrentQuestionChange('evaluateProblematicWords', val),
                                  title: const Text('Identify Problematic Words'),
                                  controlAffinity: ListTileControlAffinity.leading,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    if (_questions.isEmpty && !_isAddingQuestion)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No questions added yet. Click "Add New Question" to start.',
                          ),
                        ),
                      ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _questions.length,
                      itemBuilder: (context, index) {
                        final question = _questions[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Q${index + 1}: ${question.instruction}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Text(question.description),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () =>
                                          _startEditQuestion(question.id),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () =>
                                          _removeQuestionFromList(question.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                                            value,
                                          ),
                                    ),
                                    const Text('Speech Evaluation Parameters:'),
                                    CheckboxListTile(
                                      title: const Text(
                                        'Words Per Minute (WPM)',
                                      ),
                                      value: _currentQuestion!.evaluateWPM,
                                      onChanged: (value) =>
                                          _handleCurrentQuestionChange(
                                            'evaluateWPM',
                                            value,
                                          ),
                                    ),
                                    CheckboxListTile(
                                      title: const Text('Accuracy Score'),
                                      value: _currentQuestion!.evaluateAccuracy,
                                      onChanged: (value) =>
                                          _handleCurrentQuestionChange(
                                            'evaluateAccuracy',
                                            value,
                                          ),
                                    ),
                                    CheckboxListTile(
                                      title: const Text(
                                        'Identify Problematic Words',
                                      ),
                                      value: _currentQuestion!
                                          .evaluateProblematicWords,
                                      onChanged: (value) =>
                                          _handleCurrentQuestionChange(
                                            'evaluateProblematicWords',
                                            value,
                                          ),
                                    ),
                                  ],
                                )
                              else if (!_currentQuestion!
                                  .isFluencyQuestion) // MCQ Options
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Multiple Choice Options'),
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount:
                                          _currentQuestion!.mcqOptions.length,
                                      itemBuilder: (context, index) {
                                        final option =
                                            _currentQuestion!.mcqOptions[index];
                                        return Card(
                                          margin: const EdgeInsets.symmetric(
                                            vertical: 8.0,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(16.0),
                                            child: Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    Checkbox(
                                                      value: option.isCorrect,
                                                      onChanged: (value) =>
                                                          _handleMcqOptionChange(
                                                            option.id,
                                                            'isCorrect',
                                                            value,
                                                          ),
                                                    ),
                                                    Expanded(
                                                      child: TextFormField(
                                                        initialValue:
                                                            option.text,
                                                        decoration: InputDecoration(
                                                          labelText:
                                                              'Option ${index + 1} text',
                                                          border:
                                                              const OutlineInputBorder(),
                                                        ),
                                                        onChanged: (value) =>
                                                            _handleMcqOptionChange(
                                                              option.id,
                                                              'text',
                                                              value,
                                                            ),
                                                      ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons.delete,
                                                      ),
                                                      onPressed: () =>
                                                          _removeMcqOption(
                                                            option.id,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                _buildImagePicker(
                                                  'option',
                                                  _mcqOptionImagePreviews[option
                                                          .id] ??
                                                      option.optionImageUrl,
                                                  (file) => _pickImage(
                                                    'option',
                                                    option.id,
                                                  ),
                                                ),
                                                if (option.optionImageUrl !=
                                                        null ||
                                                    _mcqOptionImagePreviews[option
                                                            .id] !=
                                                        null)
                                                  CheckboxListTile(
                                                    title: const Text(
                                                      'Display text alongside image during assessment',
                                                    ),
                                                    value: option
                                                        .showTextWithImage,
                                                    onChanged: (value) =>
                                                        _handleMcqOptionChange(
                                                          option.id,
                                                          'showTextWithImage',
                                                          value,
                                                        ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: _addMcqOption,
                                      icon: const Icon(Icons.add),
                                      label: const Text('Add Option'),
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 16.0),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: _cancelQuestionForm,
                                    child: const Text('Cancel'),
                                  ),
                                  const SizedBox(width: 8.0),
                                  ElevatedButton(
                                    onPressed: _isUploading
                                        ? null
                                        : (_editingQuestionId != null
                                              ? _updateQuestionInList
                                              : _addQuestionToList),
                                    child: _isUploading
                                        ? const CircularProgressIndicator()
                                        : Text(
                                            _editingQuestionId != null
                                                ? 'Update Question'
                                                : 'Add Question to Paper',
                                          ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _isSavingPaper || _isUploading || _questions.isEmpty
                  ? null
                  : _savePaper,
              child: _isSavingPaper
                  ? const CircularProgressIndicator()
                  : Text(_isEditMode ? 'Update Paper' : 'Save Entire Paper'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker(
    String type,
    String? imageUrl,
    Function(XFile?) onPick,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          type == 'question'
              ? 'Upload Question Image (Optional)'
              : 'Option Image (Optional)',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8.0),
        if (imageUrl != null && imageUrl.isNotEmpty)
          Image.network(
            imageUrl,
            height: type == 'question' ? 150 : 75,
            width: type == 'question' ? 200 : 100,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: type == 'question' ? 150 : 75,
              width: type == 'question' ? 200 : 100,
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image),
            ),
          ),
        const SizedBox(height: 8.0),
        ElevatedButton.icon(
          onPressed: () => onPick(null), // Pass null to trigger image picker
          icon: const Icon(Icons.upload_file),
          label: Text(imageUrl != null ? 'Change Image' : 'Select Image'),
        ),
      ],
    );
  }
}

extension on Question {
  Question copyWith({
    String? instruction,
    String? description,
    String? questionImageUrl,
    String? supportingText,
    bool? isFluencyQuestion,
    List<MCQOption>? mcqOptions,
    String? expectedSentence,
    bool? showExpectedSentence,
    bool? evaluateWPM,
    bool? evaluateAccuracy,
    bool? evaluateProblematicWords,
  }) {
    return Question(
      id: id,
      instruction: instruction ?? this.instruction,
      description: description ?? this.description,
      questionImageUrl: questionImageUrl ?? this.questionImageUrl,
      supportingText: supportingText ?? this.supportingText,
      isFluencyQuestion: isFluencyQuestion ?? this.isFluencyQuestion,
      mcqOptions: mcqOptions ?? this.mcqOptions,
      expectedSentence: expectedSentence ?? this.expectedSentence,
      showExpectedSentence: showExpectedSentence ?? this.showExpectedSentence,
      evaluateWPM: evaluateWPM ?? this.evaluateWPM,
      evaluateAccuracy: evaluateAccuracy ?? this.evaluateAccuracy,
      evaluateProblematicWords:
          evaluateProblematicWords ?? this.evaluateProblematicWords,
    );
  }
}

extension on MCQOption {
  MCQOption copyWith({
    String? text,
    String? optionImageUrl,
    bool? isCorrect,
    bool? showTextWithImage,
  }) {
    return MCQOption(
      id: id,
      text: text ?? this.text,
      optionImageUrl: optionImageUrl ?? this.optionImageUrl,
      isCorrect: isCorrect ?? this.isCorrect,
      showTextWithImage: showTextWithImage ?? this.showTextWithImage,
    );
  }
}
