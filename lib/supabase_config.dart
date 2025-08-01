import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://nnjubhfggwbumfyubqev.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5uanViaGZnZ3didW1meXVicWV2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTA0MTQ1MzgsImV4cCI6MjA2NTk5MDUzOH0.kG0j4JM28pBKoLA4NG7GJPke3uJ3YaQyjeQD1XMcmSg';

  static Future<void> initializeSupabase() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
}
