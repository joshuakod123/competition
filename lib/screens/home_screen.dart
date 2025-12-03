import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});
  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // 각 탭에 들어갈 실제 화면들
    final List<Widget> screens = [
      // 1번 탭: 진짜 네이버 지도 (이제 뜹니다!)
      const NaverMap(
        options: NaverMapViewOptions(
          // 초기 위치: 서울 시청 (원하는 곳으로 변경 가능)
          initialCameraPosition: NCameraPosition(
            target: NLatLng(37.5665, 126.9780),
            zoom: 14,
          ),
          locationButtonEnable: true, // 내 위치 찾기 버튼
        ),
      ),
      const Center(child: Text("📊 비교 분석 (준비중)")),
      const Center(child: Text("🔎 동네 검색 (준비중)")),
      const Center(child: Text("💬 커뮤니티 (준비중)")),
      const Center(child: Text("👤 프로필 (준비중)")),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map), label: '지도'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: '분석'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: '검색'),
          BottomNavigationBarItem(icon: Icon(Icons.forum), label: '커뮤니티'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '프로필'),
        ],
      ),
    );
  }
}