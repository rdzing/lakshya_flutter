import 'package:flutter/material.dart';
import 'package:flutter_ll_up/screens/assessment_interface_screen_new.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TeacherAssessmentListScreen extends StatefulWidget {
  const TeacherAssessmentListScreen({super.key});

  @override
  State<TeacherAssessmentListScreen> createState() =>
      _TeacherAssessmentListScreenState();
}

class _TeacherAssessmentListScreenState
    extends State<TeacherAssessmentListScreen> {
  String _selectedGrade = '';
  String _selectedSubject = '';
  String _studentName = '';
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _papers = [];

  final List<String> _grades = ['Grade 1', 'Grade 2'];
  final List<String> _subjects = ['English', 'Telugu', 'Numeracy'];

  @override
  void initState() {
    super.initState();
  }

  Future<void> _fetchPapers() async {
    if (_selectedGrade.isEmpty || _selectedSubject.isEmpty) return;
    setState(() {
      _isLoading = true;
      _papers = [];
    });
    try {
      final response = await Supabase.instance.client
          .from('questionPapers')
          .select('*')
          .eq('selectedGrade', _selectedGrade)
          .eq('selectedSubject', _selectedSubject);
      setState(() {
        _papers = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to fetch papers: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startAssessment(Map<String, dynamic> paper) {
    if (_studentName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the student name.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AssessmentInterfaceScreen(
          studentName: _studentName.trim(),
          grade: paper['selectedGrade'],
          subject: paper['selectedSubject'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available Assessments')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Student Name'),
              onChanged: (val) {
                setState(() {
                  _studentName = val;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedGrade.isEmpty ? null : _selectedGrade,
                    decoration: const InputDecoration(labelText: 'Grade'),
                    items: _grades
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedGrade = v!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedSubject.isEmpty ? null : _selectedSubject,
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: _subjects
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedSubject = v!;
                      });
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _fetchPapers,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (!_isLoading &&
                _papers.isEmpty &&
                _selectedGrade.isNotEmpty &&
                _selectedSubject.isNotEmpty)
              const Center(
                child: Text('No papers found for selected grade/subject.'),
              ),
            if (!_isLoading && _papers.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: _papers.length,
                  itemBuilder: (context, idx) {
                    final paper = _papers[idx];
                    return Card(
                      child: ListTile(
                        title: Text(paper['paperTitle'] ?? 'Untitled'),
                        subtitle: Text(
                          'Month: ${paper['selectedMonth'] ?? ''}',
                        ),
                        trailing: ElevatedButton(
                          onPressed: () => _startAssessment(paper),
                          child: const Text('Start Assessment'),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
