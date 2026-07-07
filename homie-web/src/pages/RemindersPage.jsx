import { useEffect } from 'react';
import { useStore, ACTIONS } from '../store.jsx';
import { api } from '../api.js';

export default function RemindersPage() {
  const { state, dispatch, addToast } = useStore();
  const { reminders, remindersLoading } = state;

  useEffect(() => {
    loadReminders();
  }, []);

  async function loadReminders() {
    dispatch({ type: ACTIONS.REMINDERS_LOADING });
    try {
      const data = await api.getReminders();
      dispatch({ type: ACTIONS.REMINDERS_LOADED, payload: Array.isArray(data) ? data : [] });
    } catch {
      dispatch({ type: ACTIONS.REMINDERS_ERROR, payload: 'Failed to load reminders' });
      addToast('Failed to load reminders', 'error');
    }
  }

  async function handleDelete(index) {
    try {
      await api.deleteReminder(index);
      addToast('Reminder deleted', 'success');
      loadReminders();
    } catch {
      addToast('Failed to delete reminder', 'error');
    }
  }

  function formatTime(hour, minute) {
    return `${String(hour).padStart(2, '0')}:${String(minute).padStart(2, '0')}`;
  }

  function formatDate(day, month, year) {
    if (!day || !month || !year) return '';
    return `${String(day).padStart(2, '0')}/${String(month).padStart(2, '0')}/${year}`;
  }

  return (
    <div className="page">
      <div className="page-header">
        <h2>Reminders</h2>
        <button className="btn-icon" onClick={loadReminders} title="Refresh">🔄</button>
      </div>

      {remindersLoading && (
        <div style={{ display: 'flex', justifyContent: 'center', padding: 60 }}>
          <div className="spinner" />
        </div>
      )}

      {!remindersLoading && reminders.length === 0 && (
        <div className="empty-state">
          <span className="emoji">⏰</span>
          <h3>No reminders</h3>
          <p>{"Ask Homie to set a reminder\nand it will appear here."}</p>
        </div>
      )}

      {!remindersLoading && reminders.length > 0 && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
          {reminders.map((r, i) => {
            const time = formatTime(r.hour, r.minute);
            const date = formatDate(r.day, r.month, r.year);
            return (
              <div className="reminder-tile" key={r.index ?? i}>
                <span style={{ fontSize: 20, paddingTop: 2, color: 'var(--text-secondary)' }}>⏰</span>
                <div className="reminder-body">
                  <div className="reminder-note">{r.note}</div>
                  {(time || date) && (
                    <div className="reminder-chips">
                      {time && <span className="reminder-chip">⏰ {time}</span>}
                      {date && <span className="reminder-chip">📅 {date}</span>}
                    </div>
                  )}
                </div>
                <button className="delete-btn" onClick={() => handleDelete(r.index)} title="Delete">
                  ✕
                </button>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
