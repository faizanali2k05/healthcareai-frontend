import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ogfhqowjmomnrntcqlyw.database.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9nZmhxb3dqbW9tbnJudGNxbHl3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE2ODg3NjksImV4cCI6MjA4NzI2NDc2OX0.j3RTb7aleoJT_su02Pe4O8AIGUM-zpJxUJFO4Rr8Q04',
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      title: 'AI Healthcare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: session != null ? MainNavigation() : LoginScreen(),
    );
  }
}