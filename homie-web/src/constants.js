// App-wide constants matching the ESP32 firmware
export const DEFAULT_DEVICE_IP = 'localhost:3000';
export const DEFAULT_BASE_URL = 'http://localhost:3000';
export const STORAGE_KEY_DEVICE_IP = 'homie_device_ip';
export const STATUS_POLL_INTERVAL = 3000;
export const AI_POLL_INTERVAL = 1500;

export const MODES = [
  'Emotion', 'Clock', 'Weather', 'World Clock', 'Forecast',
  'Game', 'Focus', 'Web Input', 'Web Alert', 'AI Chat',
];

export const MODE_ICONS = [
  '😊', '🕐', '🌤️', '🌍', '📊', '🎮', '🎯', '💬', '🔔', '🤖',
];

export const MOODS = [
  'Normal', 'Happy', 'Surprised', 'Sleepy', 'Angry', 'Sad',
  'Excited', 'Love', 'Suspicious', 'Wink', 'Laughing', 'Crying',
  'Shocked', 'Silly', 'Bored', 'Confused', 'Hungry', 'Tongue',
  'Annoyed', 'Determined', 'Smug', 'Worried', 'Yawn', 'Joyful',
  'Ecstatic', 'Devastated', 'Hopeful', 'Nervous', 'Relief',
  'Mischievous', 'Proud', 'Grumpy',
];

export const MOOD_EMOJIS = [
  '🙂', '😄', '😲', '😴', '😠', '😢', '🤩', '🥰', '🤨', '😉',
  '😂', '😭', '😱', '🤪', '😑', '😕', '🤤', '😋', '😤', '😤',
  '😏', '😟', '🥱', '😁', '🤯', '💔', '🙏', '😰', '😌', '😈',
  '🦁', '😡',
];

export const QUICK_REPLIES = [
  '😂 Joke', '😊 Mood', '🔬 Science', '🎵 Music', '📰 News', '🌍 Trivia',
];

export const ANIM_TYPE_EMOJI = {
  happy: '😄', sad: '😢', love: '🥰', surprised: '😲',
  angry: '😠', thinking: '🤔', laughing: '😂', excited: '🤩',
  sleepy: '😴', confused: '😕', wink: '😉', text: '🙂',
  normal: '🙂', wave: '👋',
};

export const NAV_ITEMS = [
  { id: 'home', label: 'Home', icon: '🏠' },
  { id: 'chat', label: 'Chat', icon: '💬' },
  { id: 'memories', label: 'Memories', icon: '🧠' },
  { id: 'reminders', label: 'Reminders', icon: '⏰' },
  { id: 'settings', label: 'Settings', icon: '⚙️' },
];
