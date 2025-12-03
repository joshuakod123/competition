import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // 1. 브랜드 로고를 보여주기 위한 최소 대기 시간 (2초)
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // 2. Supabase 현재 세션 확인
    final session = Supabase.instance.client.auth.currentSession;

    // 3. 화면 이동
    if (session != null) {
      // 이미 로그인 됨 -> 홈으로
      context.go('/home');
    } else {
      // 로그인 안 됨 -> 로그인 페이지로
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueAccent, // 브랜드 컬러
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.fitness_center, size: 80, color: Colors.white),
            SizedBox(height: 20),
            Text(
              "득근지구",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2.0,
              ),
            ),
            SizedBox(height: 10),
            Text(
              "데이터로 증명하는 우리 동네 운동 계급도",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            SizedBox(height: 50),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}