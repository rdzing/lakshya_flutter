import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_ll_up/models/question_model.dart';
import 'package:flutter_ll_up/screens/create_question_paper_screen.dart';

class QuestionPaperManagementScreen extends StatefulWidget {
  const QuestionPaperManagementScreen({super.key});

  @override
  State<QuestionPaperManagementScreen> createState() => _QuestionPaperManagementScreenState();
}

class _QuestionPaperManagementScreenState extends State<QuestionPaperManagementScreen> {
  List<QuestionPaper> _questionPapers = [];
  List<QuestionPaper> _filteredPapers = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedGrade = '';
  String _selectedSubject = '';

  final List<String> _grades = ['All', 'Grade 1', 'Grade 2'];
  final List<String> _subjects = ['All', 'English', 'Telugu', 'Numeracy'];

  @override
  void initState() {
    super.initState();
    _loadQuestionPapers();
  }

  Future<void> _loadQuestionPapers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await Supabase.instance.client
          .from('questionPapers')
          .select('*')
          .order('createdAt', ascending: false);

      final papers = response.map((json) => QuestionPaper.fromJson(json)).toList();
      
      setState(() {
        _questionPapers = papers;
        _filteredPapers = papers;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading question papers: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterPapers() {
    setState(() {
      _filteredPapers = _questionPapers.where((paper) {
        final matchesSearch = _searchQuery.isEmpty ||
            paper.paperTitle.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesGrade = _selectedGrade.isEmpty || 
            _selectedGrade == 'All' || 
            paper.selectedGrade == _selectedGrade;
        final matchesSubject = _selectedSubject.isEmpty || 
            _selectedSubject == 'All' || 
            paper.selectedSubject == _selectedSubject;
        
        return matchesSearch && matchesGrade && matchesSubject;
      }).toList();
    });
  }

  Future<void> _deletePaper(String paperId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Question Paper'),
        content: const Text('Are you sure you want to delete this question paper? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await Supabase.instance.client
            .from('questionPapers')
            .delete()
            .eq('id', paperId);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Question paper deleted successfully')),
        );
        _loadQuestionPapers();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting question paper: $e')),
        );
      }
    }
  }

  Future<void> _duplicatePaper(QuestionPaper paper) async {
    try {
      final duplicatedPaper = QuestionPaper(
        paperTitle: '${paper.paperTitle} (Copy)',
        selectedGrade: paper.selectedGrade,
        selectedSubject: paper.selectedSubject,
        selectedMonth: paper.selectedMonth,
        questions: paper.questions,
        createdAt: DateTime.now(),
      );

      await Supabase.instance.client
          .from('questionPapers')
          .insert(duplicatedPaper.toJson());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question paper duplicated successfully')),
      );
      _loadQuestionPapers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error duplicating question paper: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Question Paper Management'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadQuestionPapers,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.grey.shade100,
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search question papers',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    _searchQuery = value;
                    _filterPapers();
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedGrade.isEmpty ? 'All' : _selectedGrade,
                        decoration: const InputDecoration(
                          labelText: 'Grade',
                          border: OutlineInputBorder(),
                        ),
                        items: _grades.map((grade) => DropdownMenuItem(
                          value: grade,
                          child: Text(grade),
                        )).toList(),
                        onChanged: (value) {
                          _selectedGrade = value == 'All' ? '' : value!;
                          _filterPapers();
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSubject.isEmpty ? 'All' : _selectedSubject,
                        decoration: const InputDecoration(
                          labelText: 'Subject',
                          border: OutlineInputBorder(),
                        ),
                        items: _subjects.map((subject) => DropdownMenuItem(
                          value: subject,
                          child: Text(subject),
                        )).toList(),
                        onChanged: (value) {
                          _selectedSubject = value == 'All' ? '' : value!;
                          _filterPapers();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Results Summary
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Showing ${_filteredPapers.length} of ${_questionPapers.length} papers',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CreateQuestionPaperScreen(),
                      ),
                    );
                    if (result == true) {
                      _loadQuestionPapers();
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('New Paper'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Question Papers List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredPapers.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.description, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'No question papers found',
                              style: TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Create a new paper or adjust your filters',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _filteredPapers.length,
                        itemBuilder: (context, index) {
                          final paper = _filteredPapers[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16.0),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              paper.paperTitle,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${paper.selectedGrade} • ${paper.selectedSubject} • ${paper.selectedMonth}',
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          switch (value) {
                                            case 'edit':
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => CreateQuestionPaperScreen(
                                                    paperIdToEdit: paper.id,
                                                  ),
                                                ),
                                              ).then((result) {
                                                if (result == true) {
                                                  _loadQuestionPapers();
                                                }
                                              });
                                              break;
                                            case 'duplicate':
                                              _duplicatePaper(paper);
                                              break;
                                            case 'delete':
                                              _deletePaper(paper.id);
                                              break;
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                Icon(Icons.edit, size: 16),
                                                SizedBox(width: 8),
                                                Text('Edit'),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'duplicate',
                                            child: Row(
                                              children: [
                                                Icon(Icons.copy, size: 16),
                                                SizedBox(width: 8),
                                                Text('Duplicate'),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(Icons.delete, size: 16, color: Colors.red),
                                                SizedBox(width: 8),
                                                Text('Delete', style: TextStyle(color: Colors.red)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      _buildInfoChip(
                                        '${paper.questions.length} Questions',
                                        Colors.blue,
                                      ),
                                      const SizedBox(width: 8),
                                      _buildInfoChip(
                                        '${paper.questions.where((q) => q.isFluencyQuestion).length} Fluency',
                                        Colors.green,
                                      ),
                                      const SizedBox(width: 8),
                                      _buildInfoChip(
                                        '${paper.questions.where((q) => !q.isFluencyQuestion).length} MCQ',
                                        Colors.orange,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Created: ${_formatDate(paper.createdAt)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';
    return '${date.day}/${date.month}/${date.year}';
  }
}

