import { useEffect, useRef } from 'react';
import { useStore, ACTIONS } from '../store.jsx';
import { api } from '../api.js';
import { MODES, MODE_ICONS, MOODS, MOOD_EMOJIS, STATUS_POLL_INTERVAL } from '../constants.js';
import HomieFace from '../components/HomieFace.jsx';

export default function HomePage() {
  const { state, dispatch, addToast } = useStore();
  const pollRef = useRef(null);

  // ── Status Polling (3s) ─────────────────────────────────────────────
  useEffect(() => {
    let active = true;

    async function poll() {
      try {
        const data = await api.getStatus();
        if (active) dispatch({ type: ACTIONS.STATUS_LOADED, payload: data });
      } catch {
        if (active) dispatch({ type: ACTIONS.STATUS_ERROR, payload: 'Cannot reach device' });
      }
    }

    poll();
    pollRef.current = setInterval(poll, STATUS_POLL_INTERVAL);
    return () => { active = false; clearInterval(pollRef.current); };
  }, [dispatch]);

  const { status, statusLoading, statusError, activeMode, activeMood } = state;
  const mood = status?.moodName?.toLowerCase() || 'normal';

  // ── Mode / Mood actions ─────────────────────────────────────────────
  async function handleSetMode(index) {
    dispatch({ type: ACTIONS.SET_ACTIVE_MODE, payload: index });
    try { await api.setMode(index); } catch { addToast('Failed to set mode', 'error'); }
  }

  async function handleSetMood(index) {
    dispatch({ type: ACTIONS.SET_ACTIVE_MOOD, payload: index });
    try { await api.setMood(index); } catch { addToast('Failed to set mood', 'error'); }
  }

  async function handleToggleBuzzer() {
    try {
      const res = await api.toggleBuzzer();
      addToast(typeof res === 'string' ? res : 'Buzzer toggled', 'success');
    } catch { addToast('Failed to toggle buzzer', 'error'); }
  }

  return (
    <div className="page">
      {/* Header */}
      <div className="page-header">
        <h2>
          Homie <span style={{ fontWeight: 400, color: 'var(--text-secondary)' }}>AI</span>
        </h2>
        <ConnectionBadge status={status} loading={statusLoading} error={statusError} />
      </div>

      {/* Animated Face */}
      <HomieFace mood={mood} size={160} />

      <div style={{ display: 'flex', flexDirection: 'column', gap: 16, marginTop: 8 }}>
        {/* Status Card */}
        <div className="glass-card">
          <div className="card-title">Device Status</div>
          {statusLoading && !status && (
            <div style={{ display: 'flex', justifyContent: 'center', padding: 20 }}>
              <div className="spinner" />
            </div>
          )}
          {statusError && !status && (
            <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <span style={{ fontSize: 20 }}>📡</span>
              <span style={{ color: 'var(--text-secondary)', fontSize: 13 }}>
                Cannot reach device. Check Wi-Fi & IP in Settings.
              </span>
            </div>
          )}
          {status && (
            <div>
              <StatusRow icon="🔧" label="Mode" value={status.modeName} />
              <StatusRow icon="😊" label="Mood" value={status.moodName} />
              <StatusRow icon="🌡️" label="Temperature" value={`${status.temp?.toFixed(1) ?? '—'}°C`} />
              <StatusRow icon="💧" label="Humidity" value={`${status.humidity ?? '—'}%`} />
              <StatusRow icon="🧠" label="Memories" value={`${status.memCount ?? 0}`} />
              {status.ssid && <StatusRow icon="📶" label="Wi-Fi" value={status.ssid} />}
              {status.city && <StatusRow icon="🏙️" label="City" value={status.city} />}
            </div>
          )}
        </div>

        {/* Quick Modes */}
        <div className="glass-card">
          <div className="card-title">
            Quick Modes
            <button className="btn-icon" onClick={handleToggleBuzzer} title="Toggle Buzzer">
              🔔
            </button>
          </div>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
            {MODES.map((m, i) => (
              <button
                key={i}
                className={`chip ${activeMode === i ? 'active' : ''}`}
                onClick={() => handleSetMode(i)}
              >
                {MODE_ICONS[i]} {m}
              </button>
            ))}
          </div>
        </div>

        {/* Moods Grid */}
        <div className="glass-card">
          <div className="card-title">Moods</div>
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fill, minmax(100px, 1fr))',
            gap: 8,
          }}>
            {MOODS.map((m, i) => (
              <button
                key={i}
                className={`mood-btn ${activeMood === i ? 'active' : ''}`}
                onClick={() => handleSetMood(i)}
              >
                {MOOD_EMOJIS[i]} {m}
              </button>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}

// ── Sub-components ────────────────────────────────────────────────────
function ConnectionBadge({ status, loading, error }) {
  let dotClass = 'loading';
  let label = '...';
  if (status) { dotClass = 'online'; label = 'Online'; }
  else if (error) { dotClass = 'offline'; label = 'Offline'; }
  return (
    <div className="connection-badge">
      <span className={`status-dot ${dotClass}`} />
      {label}
    </div>
  );
}

function StatusRow({ icon, label, value }) {
  return (
    <div className="status-row">
      <span className="s-icon">{icon}</span>
      <span className="s-label">{label}</span>
      <span className="s-value">{value}</span>
    </div>
  );
}
