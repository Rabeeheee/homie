import { useEffect, useState } from 'react';
import { useStore, ACTIONS } from '../store.jsx';
import { api } from '../api.js';

export default function MemoriesPage() {
  const { state, dispatch, addToast } = useStore();
  const { memories, memoriesLoading } = state;
  const [showClearModal, setShowClearModal] = useState(false);

  // ── Load memories ───────────────────────────────────────────────────
  useEffect(() => {
    loadMemories();
  }, []);

  async function loadMemories() {
    dispatch({ type: ACTIONS.MEMORIES_LOADING });
    try {
      const data = await api.getMemories();
      dispatch({ type: ACTIONS.MEMORIES_LOADED, payload: Array.isArray(data) ? data : [] });
    } catch {
      dispatch({ type: ACTIONS.MEMORIES_ERROR, payload: 'Failed to load memories' });
      addToast('Failed to load memories', 'error');
    }
  }

  async function handleDelete(index) {
    try {
      await api.deleteMemory(index);
      addToast('Memory deleted', 'success');
      loadMemories();
    } catch {
      addToast('Failed to delete memory', 'error');
    }
  }

  async function handleClearAll() {
    try {
      await api.clearMemories();
      setShowClearModal(false);
      addToast('All memories cleared', 'success');
      loadMemories();
    } catch {
      addToast('Failed to clear memories', 'error');
    }
  }

  return (
    <div className="page">
      <div className="page-header">
        <h2>Memories</h2>
        <div style={{ display: 'flex', gap: 8 }}>
          {memories.length > 0 && (
            <button className="btn-icon" onClick={() => setShowClearModal(true)} title="Clear all">
              🧹
            </button>
          )}
          <button className="btn-icon" onClick={loadMemories} title="Refresh">
            🔄
          </button>
        </div>
      </div>

      {memoriesLoading && (
        <div style={{ display: 'flex', justifyContent: 'center', padding: 60 }}>
          <div className="spinner" />
        </div>
      )}

      {!memoriesLoading && memories.length === 0 && (
        <div className="empty-state">
          <span className="emoji">🧠</span>
          <h3>No memories yet</h3>
          <p>{"Homie will remember important\nthings from your conversations."}</p>
        </div>
      )}

      {!memoriesLoading && memories.length > 0 && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
          {memories.map((mem, i) => (
            <div className="memory-tile" key={mem.index ?? i}>
              <span className="memory-index">{i + 1}</span>
              <div className="memory-body">
                {mem.key && <div className="memory-key">{mem.key}</div>}
                <div className="memory-value">{mem.value || '(No details)'}</div>
              </div>
              <button className="delete-btn" onClick={() => handleDelete(mem.index)} title="Delete">
                ✕
              </button>
            </div>
          ))}
        </div>
      )}

      {/* Clear All Modal */}
      {showClearModal && (
        <div className="modal-overlay" onClick={() => setShowClearModal(false)}>
          <div className="modal" onClick={e => e.stopPropagation()}>
            <h3>Clear All Memories?</h3>
            <p>This will permanently delete all stored memories.</p>
            <div className="modal-actions">
              <button className="btn btn-secondary" onClick={() => setShowClearModal(false)}>Cancel</button>
              <button className="btn btn-danger" onClick={handleClearAll}>Clear All</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
