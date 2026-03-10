import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  Future<void> signIn(String email, String password) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signUp(String email, String password, {String? name}) async {
    await supabase.auth.signUp(
      email: email,
      password: password,
      data: name != null ? {'display_name': name} : null,
    );
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await supabase.auth.resetPasswordForEmail(email);
  }

  Future<void> updateProfile({String? name, String? avatarUrl}) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['display_name'] = name;
    if (avatarUrl != null) data['avatar_url'] = avatarUrl;
    
    await supabase.auth.updateUser(
      UserAttributes(data: data),
    );
  }

  Future<String> uploadAvatar(File imageFile) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = 'avatars/$fileName';
    
    await supabase.storage.from('avatars').upload(
      path,
      imageFile,
      fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
    );
    
    return supabase.storage.from('avatars').getPublicUrl(path);
  }

  String? get userId => supabase.auth.currentUser?.id;
  String? get userName => supabase.auth.currentUser?.userMetadata?['display_name'] ?? 'User';
  String? get avatarUrl => supabase.auth.currentUser?.userMetadata?['avatar_url'];
  String? get userEmail => supabase.auth.currentUser?.email;
}