import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseClient client = Supabase.instance.client;

  static Future<void> initialize() {
    return Supabase.initialize(
      url: 'https://awcjmqsnajfqraeerxvi.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF3Y2ptcXNuYWpmcXJhZWVyeHZpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ2ODExMDAsImV4cCI6MjA5MDI1NzEwMH0.N75hQdCJcKkBK7vZsVVTXv_l0jnZHcRpnGIBX_jvFow',
    );
  }
}
