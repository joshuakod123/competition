import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:go_router/go_router.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart'; // (이전 답변 코드 사용)
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart'; // (이전 답변 코드 사용)

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NaverMapSdk.instance.initialize(clientId: 'xkdndjhu9s');
  await Supabase.initialize(url: 'https://gucesbgtveoqhiwyceae.supabase.co', anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd1Y2VzYmd0dmVvcWhpd3ljZWFlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ3NjM1MTAsImV4cCI6MjA4MDMzOTUxMH0._-fRZkViMzIYhdiEveJKHV7EhxNuAJnXwoq8z1y5Cu4');

  runApp(const DeukGeunApp());
}

final _router = GoRouter(
  initialLocation: '/', // 앱 켜지면 '/' 부터 시작
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()), // 스플래시
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
    GoRoute(path: '/home', builder: (context, state) => const MainHomeScreen()),
  ],
);

class DeukGeunApp extends StatelessWidget {
  const DeukGeunApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '득근지구',
      routerConfig: _router,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
    );
  }
}