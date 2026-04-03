import 'package:supabase_flutter/supabase_flutter.dart';

/// Centralized Supabase configuration.
class SupabaseService {
  static const String _supabaseUrl = 'https://ybeshnmczxgmeubhlxoa.supabase.co';
  static const String _supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InliZXNobm1jenhnbWV1YmhseG9hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ4NTU3NDAsImV4cCI6MjA5MDQzMTc0MH0.sqVDKODzQ7PKUdE34tHeke-VnDFY0tbq4lrb1iWC5TE';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
  }
}
