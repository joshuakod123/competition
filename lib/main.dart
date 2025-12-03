import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:go_router/go_router.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. 네이버 맵 초기화 (네이티브 설정이 우선이지만, Dart 레벨에서도 확실히 초기화)
  // forceUpdate: true 옵션은 지도가 안 뜰 때 강제로 다시 로드하는 꿀팁입니다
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