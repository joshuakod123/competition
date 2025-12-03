import 'dart:convert';
import 'package:http/http.dart' as http;

class NaverService {
  // 네이버 클라우드 플랫폼 Console에서 발급받은 키
  static const String _clientId = 'xkdndjhu9s';
  static const String _clientSecret = 'LK0NalxvhK909BRqEXalchiksIGvASNjCI76Q4tX';

  // 좌표(위도, 경도)를 받아서 행정동 주소(String)를 반환하는 함수
  static Future<Map<String, String>> coordToAddress(double lat, double lng) async {
    final url = Uri.parse(
        'https://naveropenapi.apigway.ntruss.com/map-reversegeocode/v2/gc'
            '?coords=$lng,$lat&output=json&orders=legalcode,admcode'
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'X-NCP-APIGW-API-KEY-ID': _clientId,
          'X-NCP-APIGW-API-KEY': _clientSecret,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // 데이터 파싱 (네이버 API 응답 구조에 맞춤)
        if (data['status']['code'] == 0) {
          final results = data['results'] as List;
          if (results.isNotEmpty) {
            final region = results[0]['region'];
            final area1 = region['area1']['name']; // 시 (예: 서울특별시)
            final area2 = region['area2']['name']; // 구 (예: 강남구)
            final area3 = region['area3']['name']; // 동 (예: 역삼동)

            return {
              'fullAddress': '$area1 $area2 $area3',
              'district': area3, // 득근지구 분석용 핵심 데이터
            };
          }
        }
      }
      return {'fullAddress': '주소 확인 불가', 'district': ''};
    } catch (e) {
      print("Naver API Error: $e");
      return {'fullAddress': '통신 오류', 'district': ''};
    }
  }
}