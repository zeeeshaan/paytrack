import 'package:supabase_flutter/supabase_flutter.dart';

class AppSupabaseClient {
  static SupabaseClient get instance => Supabase.instance.client;
}
