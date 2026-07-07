/// App-wide constants for the Homie AI Chat companion app.
/// These values are derived from the ESP32 firmware.
class AppConstants {
  AppConstants._();

  // Default device IP (ESP32 AP mode / Local Mock Server)
  static const String defaultDeviceIp = 'localhost:3000';
  static const String defaultBaseUrl = 'http://localhost:3000';

  // Storage keys
  static const String keyDeviceIp = 'device_ip';
  static const String keyLastStatus = 'last_status';

  // Polling
  static const Duration statusPollInterval = Duration(seconds: 3);
  static const Duration aiPollInterval = Duration(milliseconds: 800);
  static const Duration connectTimeout = Duration(seconds: 8);
  static const Duration receiveTimeout = Duration(seconds: 10);

  // ── 10 Modes (from firmware HomieMode enum) ───────────────────────────
  static const List<String> modes = [
    'Emotion',      // 0 - MODE_EMOTION
    'Clock',        // 1 - MODE_CLOCK
    'Weather',      // 2 - MODE_WEATHER
    'World Clock',  // 3 - MODE_WORLDCLOCK
    'Forecast',     // 4 - MODE_FORECAST
    'Game',         // 5 - MODE_GAME
    'Focus',        // 6 - MODE_FOCUS
    'Web Input',    // 7 - MODE_WEB_INPUT
    'Web Alert',    // 8 - MODE_WEB_ALERT
    'AI Chat',      // 9 - MODE_AI_CHAT
  ];

  // Mode icons for the UI
  static const List<String> modeIcons = [
    '😊', '🕐', '🌤️', '🌍', '📊', '🎮', '🎯', '💬', '🔔', '🤖',
  ];

  // ── 32 Moods (from firmware Mood enum, 0–31) ──────────────────────────
  static const List<String> moods = [
    'Normal',       // 0
    'Happy',        // 1
    'Surprised',    // 2
    'Sleepy',       // 3
    'Angry',        // 4
    'Sad',          // 5
    'Excited',      // 6
    'Love',         // 7
    'Suspicious',   // 8
    'Wink',         // 9
    'Laughing',     // 10
    'Crying',       // 11
    'Shocked',      // 12
    'Silly',        // 13
    'Bored',        // 14
    'Confused',     // 15
    'Hungry',       // 16
    'Tongue',       // 17
    'Annoyed',      // 18
    'Determined',   // 19
    'Smug',         // 20
    'Worried',      // 21
    'Yawn',         // 22
    'Joyful',       // 23
    'Ecstatic',     // 24
    'Devastated',   // 25
    'Hopeful',      // 26
    'Nervous',      // 27
    'Relief',       // 28
    'Mischievous',  // 29
    'Proud',        // 30
    'Grumpy',       // 31
  ];

  // Emoji per mood index for visual display
  static const List<String> moodEmojis = [
    '🙂',  // 0  Normal
    '😄',  // 1  Happy
    '😲',  // 2  Surprised
    '😴',  // 3  Sleepy
    '😠',  // 4  Angry
    '😢',  // 5  Sad
    '🤩',  // 6  Excited
    '🥰',  // 7  Love
    '🤨',  // 8  Suspicious
    '😉',  // 9  Wink
    '😂',  // 10 Laughing
    '😭',  // 11 Crying
    '😱',  // 12 Shocked
    '🤪',  // 13 Silly
    '😑',  // 14 Bored
    '😕',  // 15 Confused
    '🤤',  // 16 Hungry
    '😋',  // 17 Tongue
    '😤',  // 18 Annoyed
    '😤',  // 19 Determined
    '😏',  // 20 Smug
    '😟',  // 21 Worried
    '🥱',  // 22 Yawn
    '😁',  // 23 Joyful
    '🤯',  // 24 Ecstatic
    '💔',  // 25 Devastated
    '🙏',  // 26 Hopeful
    '😰',  // 27 Nervous
    '😌',  // 28 Relief
    '😈',  // 29 Mischievous
    '🦁',  // 30 Proud
    '😡',  // 31 Grumpy
  ];

  // Quick reply chips for chat
  static const List<String> quickReplies = [
    '😂 Joke',
    '😊 Mood',
    '🔬 Science',
    '🎵 Music',
    '📰 News',
    '🌍 Trivia',
  ];

  // Emoji map for animType from AI response (used by detectAnimType in firmware)
  static const Map<String, String> animTypeEmoji = {
    'happy': '😄',
    'sad': '😢',
    'love': '🥰',
    'surprised': '😲',
    'angry': '😠',
    'thinking': '🤔',
    'laughing': '😂',
    'excited': '🤩',
    'sleepy': '😴',
    'confused': '😕',
    'wink': '😉',
    'text': '🙂',
    'normal': '🙂',
  };

  // Brand info (locked in firmware)
  static const String creatorName = 'Jamsheed.K';
  static const String creatorBrand = 'cubiec.in';
}
