import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:go_router/go_router.dart';

// 화면들 import
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/map_picker_screen.dart'; // 🟢 새로 만든 파일 import

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. 네이버 지도 초기화
  await NaverMapSdk.instance.initialize(
    clientId: 'xkdndjhu9s',
    onAuthFailed: (ex) {
      print("********* 네이버 지도 인증 실패: $ex *********");
    },
  );

  // 2. Supabase 초기화
  await Supabase.initialize(
    url: 'https://gucesbgtveoqhiwyceae.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd1Y2VzYmd0dmVvcWhpd3ljZWFlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ3NjM1MTAsImV4cCI6MjA4MDMzOTUxMH0._-fRZkViMzIYhdiEveJKHV7EhxNuAJnXwoq8z1y5Cu4',
  );

  runApp(const DeukGeunApp());
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
    GoRoute(path: '/home', builder: (context, state) => const MainHomeScreen()),

    // 🟢 [추가] 지도 선택 화면 라우트
    GoRoute(
        path: '/map_picker',
        builder: (context, state) => const MapPickerScreen()
    ),
  ],
);

class DeukGeunApp extends StatelessWidget {
  const DeukGeunApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '득근지구',
      routerConfig: _router,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
    );
  }
}