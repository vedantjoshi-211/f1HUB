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

  /// Nationality string (e.g. "Dutch", "British") to flag emoji
  static String getFlagFromNationality(String nationality) {
    final n = nationality.toLowerCase();
    if (n.contains('dutch') || n == 'netherlands') return '🇳🇱';
    if (n.contains('british') || n == 'united kingdom') return '🇬🇧';
    if (n.contains('monegasque') || n == 'monaco') return '🇲🇨';
    if (n.contains('spanish') || n == 'spain') return '🇪🇸';
    if (n.contains('australian') || n == 'australia') return '🇦🇺';
    if (n.contains('french') || n == 'france') return '🇫🇷';
    if (n.contains('canadian') || n == 'canada') return '🇨🇦';
    if (n.contains('japanese') || n == 'japan') return '🇯🇵';
    if (n.contains('mexican') || n == 'mexico') return '🇲🇽';
    if (n.contains('american') || n == 'usa' || n == 'united states') return '🇺🇸';
    if (n.contains('finnish') || n == 'finland') return '🇫🇮';
    if (n.contains('german') || n == 'germany') return '🇩🇪';
    if (n.contains('thai') || n == 'thailand') return '🇹🇭';
    if (n.contains('chinese') || n == 'china') return '🇨🇳';
    if (n.contains('danish') || n == 'denmark') return '🇩🇰';
    if (n.contains('new zealander') || n == 'new zealand') return '🇳🇿';
    if (n.contains('italian') || n == 'italy') return '🇮🇹';
    return '🏁';
  }

  /// Get Cloudinary driver image URL based on name
  static String getDriverImageUrl(String firstName, String lastName) {
    if (firstName.isEmpty || lastName.isEmpty) return '';
    
    // Convert to lowercase, remove accents (if necessary, though OpenF1 is usually basic Latin)
    // Replace spaces with hyphens in case of double names (e.g., de vries)
    String cleanFirst = firstName.toLowerCase().replaceAll(' ', '-').replaceAll("'", "");
    final cleanLast = lastName.toLowerCase().replaceAll(' ', '-').replaceAll("'", "");
    
    // Handle "Andrea Kimi Antonelli" mapping to "kimi-antonelli"
    if (cleanFirst == 'andrea-kimi' && cleanLast == 'antonelli') {
      cleanFirst = 'kimi';
    }
    
    return 'https://res.cloudinary.com/vx2yuyap/image/upload/f_auto,q_auto/${cleanFirst}-${cleanLast}-f1-driver-profile-picture.png';
  }
}
