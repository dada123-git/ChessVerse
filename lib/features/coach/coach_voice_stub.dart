/// Ohne Browser: keine Sprachausgabe (nur Sprechblase).
void speak(String text,
    {required String lang,
    required double pitch,
    required double rate,
    required double volume,
    required bool female,
    int variant = 0,
    bool queue = false}) {}

void stop() {}
