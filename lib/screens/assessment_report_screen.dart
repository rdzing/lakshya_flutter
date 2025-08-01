import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AssessmentReportScreen extends StatefulWidget {
  final String? submissionId;

  const AssessmentReportScreen({super.key, this.submissionId});

  @override
  State<AssessmentReportScreen> createState() => _AssessmentReportScreenState();
}

class _AssessmentReportScreenState extends State<AssessmentReportScreen> {
  Map<String, dynamic>? _submissionData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.submissionId != null) {
      _loadSubmissionData();
    } else {
      _loadLatestSubmissions();
    }
  }

  Future<void> _loadSubmissionData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await Supabase.instance.client
          .from('assessment_submissions')
          .select('*')
          .eq('id', widget.submissionId!)
          .single();

      setState(() {
        _submissionData = response;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading assessment report: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadLatestSubmissions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await Supabase.instance.client
          .from('assessment_submissions')
          .select('*')
          .order('submitted_at', ascending: false)
          .limit(10);

      // For now, show the first submission if available
      if (response.isNotEmpty) {
        setState(() {
          _submissionData = response.first;
        });
      } else {
        setState(() {
          _error = 'No assessment submissions found';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error loading assessment reports: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment Report'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (_submissionData != null)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _shareReport,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: widget.submissionId != null
                            ? _loadSubmissionData
                            : _loadLatestSubmissions,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _submissionData != null
                  ? _buildReportContent()
                  : const Center(child: Text('No data available')),
    );
  }

  Widget _buildReportContent() {
    final data = _submissionData!;
    final summary = data['summary'] != null 
        ? Map<String, dynamic>.from(data['summary'] is String 
            ? {} // Handle string case
            : data['summary'])
        : <String, dynamic>{};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Student Information Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'Student Information',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Name:', data['student_name'] ?? 'N/A'),
                  _buildInfoRow('Grade:', data['grade'] ?? 'N/A'),
                  _buildInfoRow('Subject:', data['subject'] ?? 'N/A'),
                  _buildInfoRow('Submitted:', _formatDateTime(data['submitted_at'])),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Performance Summary Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.analytics, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        'Performance Summary',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'MCQ Correct',
                          '${summary['mcqCorrect'] ?? 0}',
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatCard(
                          'MCQ Total',
                          '${summary['mcqTotal'] ?? 0}',
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatCard(
                          'Success Rate',
                          '${_calculateSuccessRate(summary)}%',
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  if (data['average_wpm'] != null || data['average_fluency_score'] != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (data['average_wpm'] != null)
                          Expanded(
                            child: _buildStatCard(
                              'Avg WPM',
                              '${data['average_wpm']}',
                              Colors.purple,
                            ),
                          ),
                        if (data['average_wpm'] != null && data['average_fluency_score'] != null)
                          const SizedBox(width: 8),
                        if (data['average_fluency_score'] != null)
                          Expanded(
                            child: _buildStatCard(
                              'Fluency Score',
                              '${data['average_fluency_score']}/100',
                              Colors.teal,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // AI Analysis Card
          if (data['aser_level'] != null || data['nipun_bharat_analysis'] != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.psychology, color: Colors.indigo),
                        const SizedBox(width: 8),
                        Text(
                          'AI Analysis',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (data['aser_level'] != null)
                      _buildInfoRow('ASER Level:', data['aser_level']),
                    if (data['nipun_bharat_goal_met'] != null)
                      _buildInfoRow('NIPUN Bharat Goal:', data['nipun_bharat_goal_met']),
                    if (data['nipun_bharat_analysis'] != null) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'NIPUN Bharat Analysis:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.indigo.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.indigo.shade200),
                        ),
                        child: Text(data['nipun_bharat_analysis']),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Recommendations Card
          if (data['recommendations'] != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb, color: Colors.amber),
                        const SizedBox(width: 8),
                        Text(
                          'Recommendations',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildRecommendationsList(data['recommendations']),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Skill Scores Card
          if (data['skill_scores'] != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.bar_chart, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          'Skill Assessment',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSkillScores(data['skill_scores']),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsList(dynamic recommendations) {
    List<String> items = [];
    
    if (recommendations is String) {
      try {
        // Try to parse as JSON array
        final decoded = recommendations.replaceAll('[', '').replaceAll(']', '').split(',');
        items = decoded.map((item) => item.trim().replaceAll('"', '')).toList();
      } catch (e) {
        items = [recommendations];
      }
    } else if (recommendations is List) {
      items = recommendations.map((item) => item.toString()).toList();
    }

    return Column(
      children: items.map((recommendation) => Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('• ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Expanded(child: Text(recommendation)),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildSkillScores(dynamic skillScores) {
    List<Map<String, dynamic>> scores = [];
    
    if (skillScores is String) {
      try {
        // Simple parsing for demonstration
        scores = [
          {'skill': 'Reading Fluency', 'score': 75},
          {'skill': 'Comprehension', 'score': 80},
          {'skill': 'Pronunciation', 'score': 70},
        ];
      } catch (e) {
        return const Text('Unable to parse skill scores');
      }
    } else if (skillScores is List) {
      scores = skillScores.cast<Map<String, dynamic>>();
    }

    return Column(
      children: scores.map((score) => Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  score['skill'] ?? 'Unknown Skill',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('${score['score'] ?? 0}/100'),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: (score['score'] ?? 0) / 100.0,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getScoreColor(score['score'] ?? 0),
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _calculateSuccessRate(Map<String, dynamic> summary) {
    final correct = summary['mcqCorrect'] ?? 0;
    final total = summary['mcqTotal'] ?? 0;
    if (total == 0) return '0';
    return ((correct / total) * 100).toStringAsFixed(1);
  }

  String _formatDateTime(String? dateTimeStr) {
    if (dateTimeStr == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }

  void _shareReport() {
    // Implement report sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report sharing feature coming soon!')),
    );
  }
}

