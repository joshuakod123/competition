import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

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

  // 🟢 [핵심] 지도 화면으로 이동해서 주소 받아오기
  Future<void> _selectAddress() async {
    // '/map_picker'로 이동하고, 돌아올 때 데이터를 기다림 (await)
    final result = await context.push('/map_picker');

    // 받아온 데이터가 있으면 화면 업데이트
    if (result != null && result is Map<String, String>) {
      setState(() {
        _selectedAddress = result['address']!;
        _selectedDistrict = result['district']!;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("선택 완료: $_selectedDistrict")),
      );
    }
  }

  Future<void> _signUp() async {
    if (_selectedDistrict.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("거주지를 선택해주세요!")));
      return;
    }
    setState(() => _isLoading = true);

    try {
      final authResponse = await Supabase.instance.client.auth.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        data: {'nickname': _nicknameController.text},
      );

      if (authResponse.user != null) {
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
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "이메일", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "비밀번호", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _nicknameController, decoration: const InputDecoration(labelText: "닉네임", border: OutlineInputBorder())),
            const SizedBox(height: 24),

            // 🟢 주소 선택 버튼 (누르면 화면 이동)
            GestureDetector(
              onTap: _selectAddress,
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
                        _selectedAddress.isEmpty ? "지도에서 거주지 찾기 (클릭)" : _selectedAddress,
                        style: TextStyle(
                          color: _selectedAddress.isEmpty ? Colors.grey : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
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