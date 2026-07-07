// HTTP API client – mirrors the Flutter DioClient with configurable base URL
import { DEFAULT_BASE_URL, STORAGE_KEY_DEVICE_IP } from './constants';

function getBaseUrl() {
  const saved = localStorage.getItem(STORAGE_KEY_DEVICE_IP);
  if (saved) {
    const trimmed = saved.trim();
    if (trimmed.startsWith('http')) return trimmed;
    return `http://${trimmed}`;
  }
  return DEFAULT_BASE_URL;
}

async function request(path, params = {}) {
  const base = getBaseUrl();
  const url = new URL(path, base);
  Object.entries(params).forEach(([k, v]) => url.searchParams.set(k, v));

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 10000);

  try {
    const res = await fetch(url.toString(), { signal: controller.signal });
    clearTimeout(timeout);

    const contentType = res.headers.get('content-type') || '';
    if (contentType.includes('application/json')) {
      return await res.json();
    }
    return await res.text();
  } catch (err) {
    clearTimeout(timeout);
    throw err;
  }
}

// ── API Methods ─────────────────────────────────────────────────────────
export const api = {
  getStatus: () => request('/status'),
  sendChat: (msg) => request('/aichat', { msg }),
  pollAiStatus: () => request('/aistatus'),
  getMemories: () => request('/memories'),
  deleteMemory: (index) => request('/delmemory', { index }),
  clearMemories: () => request('/clearmemories'),
  getReminders: () => request('/reminders'),
  deleteReminder: (index) => request('/delreminder', { index }),
  setMode: (value) => request('/mode', { value }),
  setMood: (value) => request('/mood', { value }),
  toggleBuzzer: () => request('/buzzer'),
  setCity: (name) => request('/city', { name }),
  syncTimeWeather: () => request('/synctimeweather'),
  sendMobileTime: (hour, min, sec) => request('/mobiletime', { hour, min, sec }),
  saveWifi: (ssid, pass) => request('/savewifi', { ssid, pass }),
  sendMessage: (sender, msg) => request('/message', { sender, msg }),
  sendAlert: (text) => request('/alert', { text }),
};
