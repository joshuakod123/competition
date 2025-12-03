import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:go_router/go_router.dart';
import '../services/naver_service.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  // 초기 문구
  String _currentAddress = "지도를 클릭하여 위치를 지정해주세요";
  String _currentDistrict = "";
  bool _isSearching = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("거주지 선택"),
        actions: [
          // 동네가 선택되었을 때만 '완료' 버튼 활성화
          TextButton(
            onPressed: _currentDistrict.isNotEmpty
                ? () {
              // 이전 화면(회원가입)으로 데이터(주소, 동네)를 가지고 돌아감
              context.pop({
                'address': _currentAddress,
                'district': _currentDistrict,
              });
            }
                : null,
            child: const Text("완료", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. 네이버 지도 (전체 화면)
          NaverMap(
            options: const NaverMapViewOptions(
              initialCameraPosition: NCameraPosition(
                target: NLatLng(37.5665, 126.9780), // 서울 시청
                zoom: 15,
              ),
              locationButtonEnable: true, // 내 위치 찾기 버튼
            ),
            onMapTapped: (point, latLng) async {
              // 지도 클릭 시 로딩 표시
              setState(() => _isSearching = true);

              try {
                // 좌표 -> 주소 변환 (NaverService 호출)
                final result = await NaverService.coordToAddress(
                  latLng.latitude,
                  latLng.longitude,
                );

                if (mounted) {
                  setState(() {
                    _currentAddress = result['fullAddress'] ?? "주소 확인 불가";
                    _currentDistrict = result['district'] ?? "";
                    _isSearching = false;
                  });
                }
              } catch (e) {
                if (mounted) {
                  setState(() {
                    _currentAddress = "통신 오류 발생";
                    _isSearching = false;
                  });
                }
              }
            },
          ),

          // 2. 주소 표시 카드 (상단)
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)
                ],
              ),
              child: Column(
                children: [
                  if (_isSearching)
                    const LinearProgressIndicator(minHeight: 2)
                  else
                    const SizedBox(height: 2),
                  const SizedBox(height: 10),
                  Text(
                    _currentAddress,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  if (_currentDistrict.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      "선택된 동네: $_currentDistrict",
                      style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}