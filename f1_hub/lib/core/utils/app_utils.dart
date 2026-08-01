class AppUtils {
  /// OpenF1 uses 3-letter codes (e.g. BHR, GBR, ITA). Map these to 2-letter ISO codes or directly to emojis.
  static const Map<String, String> _flagMap = {
    'BRN': '🇧🇭', 'KSA': '🇸🇦', 'BHR': '🇧🇭', 'SAU': '🇸🇦', 'AUS': '🇦🇺', 'JPN': '🇯🇵', 'CHN': '🇨🇳',
    'USA': '🇺🇸', 'ITA': '🇮🇹', 'MON': '🇲🇨', 'CAN': '🇨🇦', 'ESP': '🇪🇸',
    'AUT': '🇦🇹', 'GBR': '🇬🇧', 'HUN': '🇭🇺', 'BEL': '🇧🇪', 'NED': '🇳🇱',
    'AZE': '🇦🇿', 'SGP': '🇸🇬', 'MEX': '🇲🇽', 'BRA': '🇧🇷', 'QAT': '🇶🇦',
    'UAE': '🇦🇪', 'FRA': '🇫🇷', 'GER': '🇩🇪', 'POR': '🇵🇹', 'TUR': '🇹🇷',
  };

  /// Country code → flag emoji mapping
  static String getFlagEmoji(String countryCode) {
    if (countryCode.isEmpty) return '🏁';
    
    final code = countryCode.toUpperCase();
    if (_flagMap.containsKey(code)) {
      return _flagMap[code]!;
    }
    
    // Fallback for 2-letter ISO codes (just in case)
    if (code.length == 2) {
      try {
        return code.codeUnits
            .map((c) => String.fromCharCode(0x1F1E6 + c - 0x41)) // 0x1F1E6 is regional indicator A
            .join();
      } catch (_) {}
    }
    
    return '🏁';
  }
}
