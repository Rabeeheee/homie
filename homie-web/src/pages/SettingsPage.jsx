import { useState, useEffect } from 'react';
import { api } from '../api.js';
import { STORAGE_KEY_DEVICE_IP, DEFAULT_DEVICE_IP } from '../constants.js';

export default function SettingsPage() {
  return (
    <div className="page">
      <div className="page-header">
        <h2>Settings</h2>
      </div>
      <div className="settings-grid">
        <DeviceIpSection />
        <TimeSyncSection />
        <CitySection />
        <WifiSection />
        <MessageSection />
        <AlertSection />
      </div>
    </div>
  );
}

// ── Device IP ─────────────────────────────────────────────────────────
function DeviceIpSection() {
  const [ip, setIp] = useState('');
  const [saving, setSaving] = useState(false);
  const [toast, setToast] = useState('');

  useEffect(() => {
    const saved = localStorage.getItem(STORAGE_KEY_DEVICE_IP) || DEFAULT_DEVICE_IP;
    setIp(saved);
  }, []);

  function handleSave() {
    if (!ip.trim()) return;
    setSaving(true);
    localStorage.setItem(STORAGE_KEY_DEVICE_IP, ip.trim());
    setTimeout(() => {
      setSaving(false);
      setToast('Saved! API base URL updated.');
      setTimeout(() => setToast(''), 3000);
    }, 400);
  }

  return (
    <div className="glass-card">
      <div className="card-title">Device Connection</div>
      <div className="form-group">
        <label className="form-label">Device IP Address</label>
        <div className="input-with-icon">
          <span className="input-icon">🔌</span>
          <input
            className="input"
            type="text"
            placeholder="192.168.4.1 or localhost:3000"
            value={ip}
            onChange={e => setIp(e.target.value)}
          />
        </div>
      </div>
      <button
        className="btn btn-primary"
        style={{ width: '100%' }}
        onClick={handleSave}
        disabled={saving}
      >
        {saving ? 'Saving...' : 'Save & Connect'}
      </button>
      {toast && (
        <p style={{ marginTop: 10, fontSize: 12, color: 'var(--success)' }}>{toast}</p>
      )}
    </div>
  );
}

// ── Time Sync ─────────────────────────────────────────────────────────
function TimeSyncSection() {
  const [syncing, setSyncing] = useState(false);
  const [result, setResult] = useState('');

  async function handleSync() {
    setSyncing(true);
    setResult('');
    try {
      const now = new Date();
      await api.sendMobileTime(now.getHours(), now.getMinutes(), now.getSeconds());
      await api.syncTimeWeather();
      setResult('✅ Time synced successfully');
    } catch {
      setResult('❌ Failed to sync');
    }
    setSyncing(false);
  }

  return (
    <div className="glass-card">
      <div className="card-title">Time</div>
      <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 14, color: 'var(--text-primary)' }}>Sync device time</div>
          <div style={{ fontSize: 12, color: 'var(--text-secondary)', marginTop: 4 }}>
            Sends current browser time to Homie
          </div>
          {result && <div style={{ fontSize: 12, marginTop: 6 }}>{result}</div>}
        </div>
        <button className="btn btn-primary" onClick={handleSync} disabled={syncing}>
          {syncing ? '...' : 'Sync'}
        </button>
      </div>
    </div>
  );
}

// ── City ──────────────────────────────────────────────────────────────
function CitySection() {
  const [city, setCity] = useState('');
  const [result, setResult] = useState('');

  async function handleSet() {
    if (!city.trim()) return;
    setResult('');
    try {
      await api.setCity(city.trim());
      setResult('✅ City updated');
      setTimeout(() => setResult(''), 3000);
    } catch {
      setResult('❌ Failed');
    }
  }

  return (
    <div className="glass-card">
      <div className="card-title">Weather City</div>
      <div className="setting-row">
        <div className="input-with-icon" style={{ flex: 1 }}>
          <span className="input-icon">🏙️</span>
          <input
            className="input"
            type="text"
            placeholder="e.g. London"
            value={city}
            onChange={e => setCity(e.target.value)}
            onKeyDown={e => e.key === 'Enter' && handleSet()}
          />
        </div>
        <button className="btn btn-primary" onClick={handleSet}>Set</button>
      </div>
      {result && <p style={{ marginTop: 8, fontSize: 12 }}>{result}</p>}
    </div>
  );
}

// ── Wi-Fi ─────────────────────────────────────────────────────────────
function WifiSection() {
  const [ssid, setSsid] = useState('');
  const [pass, setPass] = useState('');
  const [showPass, setShowPass] = useState(false);
  const [saving, setSaving] = useState(false);
  const [result, setResult] = useState('');

  async function handleSave() {
    if (!ssid.trim()) return;
    setSaving(true);
    setResult('');
    try {
      await api.saveWifi(ssid.trim(), pass);
      setResult('✅ Wi-Fi credentials saved');
    } catch {
      setResult('❌ Failed to save');
    }
    setSaving(false);
  }

  return (
    <div className="glass-card">
      <div className="card-title">Wi-Fi Configuration</div>
      <div className="form-group">
        <div className="input-with-icon">
          <span className="input-icon">📶</span>
          <input
            className="input"
            type="text"
            placeholder="Network SSID"
            value={ssid}
            onChange={e => setSsid(e.target.value)}
          />
        </div>
      </div>
      <div className="form-group">
        <div style={{ position: 'relative' }}>
          <div className="input-with-icon">
            <span className="input-icon">🔒</span>
            <input
              className="input"
              type={showPass ? 'text' : 'password'}
              placeholder="Password"
              value={pass}
              onChange={e => setPass(e.target.value)}
              style={{ paddingRight: 48 }}
            />
          </div>
          <button
            onClick={() => setShowPass(!showPass)}
            style={{
              position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)',
              background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-tertiary)',
              fontSize: 16,
            }}
          >
            {showPass ? '🙈' : '👁️'}
          </button>
        </div>
      </div>
      <button
        className="btn btn-primary"
        style={{ width: '100%' }}
        onClick={handleSave}
        disabled={saving}
      >
        {saving ? 'Saving...' : '💾 Save Wi-Fi'}
      </button>
      {result && <p style={{ marginTop: 8, fontSize: 12 }}>{result}</p>}
    </div>
  );
}

// ── Send Message ──────────────────────────────────────────────────────
function MessageSection() {
  const [sender, setSender] = useState('');
  const [msg, setMsg] = useState('');
  const [result, setResult] = useState('');

  async function handleSend() {
    if (!msg.trim()) return;
    setResult('');
    try {
      await api.sendMessage(sender.trim() || 'Web', msg.trim());
      setResult('✅ Message sent');
      setMsg('');
      setTimeout(() => setResult(''), 3000);
    } catch {
      setResult('❌ Failed to send');
    }
  }

  return (
    <div className="glass-card">
      <div className="card-title">Send Message</div>
      <div className="form-group">
        <div className="input-with-icon">
          <span className="input-icon">👤</span>
          <input
            className="input"
            type="text"
            placeholder="Sender name"
            value={sender}
            onChange={e => setSender(e.target.value)}
          />
        </div>
      </div>
      <div className="form-group">
        <textarea
          className="input"
          placeholder="Your message..."
          value={msg}
          onChange={e => setMsg(e.target.value)}
          rows={3}
        />
      </div>
      <button className="btn btn-primary" style={{ width: '100%' }} onClick={handleSend}>
        Send Message
      </button>
      {result && <p style={{ marginTop: 8, fontSize: 12 }}>{result}</p>}
    </div>
  );
}

// ── Send Alert ────────────────────────────────────────────────────────
function AlertSection() {
  const [text, setText] = useState('');
  const [result, setResult] = useState('');

  async function handleSend() {
    if (!text.trim()) return;
    setResult('');
    try {
      await api.sendAlert(text.trim());
      setResult('✅ Alert sent');
      setText('');
      setTimeout(() => setResult(''), 3000);
    } catch {
      setResult('❌ Failed to send');
    }
  }

  return (
    <div className="glass-card">
      <div className="card-title">Send Alert</div>
      <div className="setting-row">
        <div className="input-with-icon" style={{ flex: 1 }}>
          <span className="input-icon">🔔</span>
          <input
            className="input"
            type="text"
            placeholder="Alert text..."
            value={text}
            onChange={e => setText(e.target.value)}
            onKeyDown={e => e.key === 'Enter' && handleSend()}
          />
        </div>
        <button className="btn btn-primary" onClick={handleSend} style={{ padding: '12px 16px' }}>
          ➤
        </button>
      </div>
      {result && <p style={{ marginTop: 8, fontSize: 12 }}>{result}</p>}
    </div>
  );
}
