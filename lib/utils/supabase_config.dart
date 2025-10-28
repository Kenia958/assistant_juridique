import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://uvkqhvvlrwhrnnhsrmpb.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV2a3FodnZscndocm5uaHNybXBiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc5ODI4MDksImV4cCI6MjA3MzU1ODgwOX0.Rq0vuBK8Hnnxb52jX3RPN-AOCoQq_qwqOnic0jPm56A';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}