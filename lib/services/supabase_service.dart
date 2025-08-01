import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_ll_up/models/question_model.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> insertQuestionPaper(QuestionPaper paper) async {
    await _supabase.from('questionPapers').insert(paper.toJson());
  }

  Future<List<QuestionPaper>> getQuestionPapers(String grade, String subject) async {
    final response = await _supabase
        .from('questionPapers')
        .select('*')
        .eq('selectedGrade', grade)
        .eq('selectedSubject', subject);

    return (response as List).map((json) => QuestionPaper.fromJson(json)).toList();
  }

  Future<void> submitAssessment(Map<String, dynamic> submissionPayload) async {
    await _supabase.from('assessment_submissions').insert(submissionPayload);
  }

  // Add other Supabase related methods here as needed
}


