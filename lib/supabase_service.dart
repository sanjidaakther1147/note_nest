import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  // --- AUTH ---
  Future<AuthResponse> signUp(String email, String password) async {
    return await supabase.auth.signUp(email: email, password: password);
  }

  Future<AuthResponse> login(String email, String password) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  User? get currentUser => supabase.auth.currentUser;

  // --- NOTES ---
  Future<List<dynamic>> fetchNotes() async {
    final response = await supabase
        .from('notes')
        .select()
        .order('created_at', ascending: false);
    return response;
  }

  Future<void> addNote(String subject, String title, String content) async {
    await supabase.from('notes').insert({
      'user_id': supabase.auth.currentUser!.id,
      'subject': subject,
      'title': title,
      'content': content,
    });
  }

  Future<void> updateNote(
    String id,
    String subject,
    String title,
    String content,
  ) async {
    await supabase
        .from('notes')
        .update({'subject': subject, 'title': title, 'content': content})
        .eq('id', id);
  }

  Future<void> deleteNote(String id) async {
    await supabase.from('notes').delete().eq('id', id);
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    await supabase
        .from('notes')
        .update({'is_favorite': isFavorite})
        .eq('id', id);
  }
}
