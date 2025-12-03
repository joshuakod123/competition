import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import '../services/naver_service.dart'; // 위에서 만든 서비스 임포트

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nicknameController = TextEditingController();

  String _selectedAddress = "";
  String _selectedDistrict = "";
  bool _isLoading = false;

  // 네이버 지도 모달 열기
  void _openAddressSearchMap() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          child: Stack(
            children: [
              NaverMap(
                options: const NaverMapViewOptions(
                  // 초기 위치: 서울 시청
                  initialCameraPosition: NCameraPosition(target: NLatLng(37.5665, 126.9780), zoom: 14),
                  mapType: NMapType.basic,
                ),
                onMapTapped: (point, latLng) async {
                  // 1. 클릭한 좌표로 주소 변환 요청 (HTTP 통신)
                  final result = await NaverService.coordToAddress(latLng.latitude, latLng.longitude);

                  if (mounted) {
                    setState(() {
                      _selectedAddress = result['fullAddress']!;
                      _selectedDistrict = result['district']!;
                    });
                    Navigator.pop(context); // 모달 닫기

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("선택된 동네: $_selectedDistrict")),
                    );
                  }
                },
              ),
              Positioned(
                top: 40, left: 20, right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black12)],
                  ),
                  child: const Text(
                    "지도를 클릭하여 거주지를 선택해주세요.\n(클릭 시 자동 입력)",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _signUp() async {
    if (_selectedDistrict.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("거주지를 지도에서 선택해주세요!")));
      return;
    }
    setState(() => _isLoading = true);

    try {
      final authResponse = await Supabase.instance.client.auth.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        data: {'nickname': _nicknameController.text}, // 메타데이터 저장
      );

      if (authResponse.user != null) {
        // 프로필 테이블 업데이트
        await Supabase.instance.client.from('profiles').update({
          'nickname': _nicknameController.text,
          'address': _selectedAddress,
          'district': _selectedDistrict,
        }).eq('id', authResponse.user!.id);

        if(mounted) context.go('/home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("에러: $e")));
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("회원가입")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // ... (입력 필드들 UI는 이전과 동일, 생략 가능하지만 필요하면 작성) ...
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "이메일", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "비밀번호", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _nicknameController, decoration: const InputDecoration(labelText: "닉네임", border: OutlineInputBorder())),
            const SizedBox(height: 24),

            // 주소 선택 영역 (디자인 개선)
            GestureDetector(
              onTap: _openAddressSearchMap,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border.all(color: Colors.blueAccent),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.map, color: Colors.blueAccent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedAddress.isEmpty ? "지도에서 우리 동네 찾기 (클릭)" : _selectedAddress,
                        style: TextStyle(
                          color: _selectedAddress.isEmpty ? Colors.grey : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _signUp,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                child: _isLoading ? const CircularProgressIndicator() : const Text("가입하고 득근하러 가기"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}