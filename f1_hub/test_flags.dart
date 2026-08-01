import 'dart:convert';
import 'dart:io';

void main() async {
  final client = HttpClient();
  final request = await client.getUrl(Uri.parse('https://api.openf1.org/v1/meetings?year=2024'));
  final response = await request.close();
  final stringData = await response.transform(utf8.decoder).join();
  final List<dynamic> data = jsonDecode(stringData);
  
  for (var meeting in data) {
    String code = meeting['country_code'] ?? '';
    String emoji = flagEmoji(code);
    print('${meeting['meeting_name']}: Code=$code, Emoji=$emoji');
  }
}

String flagEmoji(String countryCode) {
  if (countryCode.isEmpty) return '🏁';
  final code = countryCode.toUpperCase();
  try {
    return code.codeUnits
        .map((c) => String.fromCharCode(0x1F1E0 + c - 0x41))
        .join();
  } catch (_) {
    return '🏁';
  }
}
