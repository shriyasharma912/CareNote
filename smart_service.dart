class SmartService {

  static int getSuggestedTime(String condition) {

    String c = condition.toLowerCase().trim();

    // 🧪 TEST MODE
    if (c.contains("test")) {
      return 30; // 30 sec
    }

    // 🚨 CRITICAL
    if (c.contains("heart") ||
        c.contains("cardiac") ||
        c.contains("stroke") ||
        c.contains("attack") ||
        c.contains("emergency") ||
        c.contains("critical")) {
      return 43200; // 12 hrs
    }

    // ⚠️ MODERATE
    if (c.contains("asthma") ||
        c.contains("breathing") ||
        c.contains("infection") ||
        c.contains("covid") ||
        c.contains("moderate")) {
      return 86400; // 24 hrs
    }

    // 🤒 MILD
    if (c.contains("fever") ||
        c.contains("cold") ||
        c.contains("flu") ||
        c.contains("cough") ||
        c.contains("viral") ||
        c.contains("mild")) {
      return 129600; // 36 hrs
    }

    // 🍬 CHRONIC
    if (c.contains("diabetes") ||
        c.contains("sugar") ||
        c.contains("bp") ||
        c.contains("pressure") ||
        c.contains("hypertension") ||
        c.contains("thyroid") ||
        c.contains("chronic")) {
      return 172800; // 48 hrs
    }

    // 🧘 HEALTHY / DEFAULT
    if (c.isEmpty || c.contains("healthy")) {
      return 259200; // 72 hrs
    }

    // 🔁 FALLBACK (unknown condition)
    return 86400; // safe default → 24 hrs
  }
}