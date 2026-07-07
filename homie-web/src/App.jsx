import { useState } from 'react';
import { StoreProvider, useStore } from './store.jsx';
import { NAV_ITEMS } from './constants.js';
import HomePage from './pages/HomePage.jsx';
import ChatPage from './pages/ChatPage.jsx';
import MemoriesPage from './pages/MemoriesPage.jsx';
import RemindersPage from './pages/RemindersPage.jsx';
import SettingsPage from './pages/SettingsPage.jsx';

function AppContent() {
  const [activeTab, setActiveTab] = useState('home');
  const { state, dispatch, ACTIONS } = useStore();

  const pages = {
    home: <HomePage />,
    chat: <ChatPage />,
    memories: <MemoriesPage />,
    reminders: <RemindersPage />,
    settings: <SettingsPage />,
  };

  // Remove expired toasts
  function removeToast(id) {
    dispatch({ type: ACTIONS.REMOVE_TOAST, payload: id });
  }

  return (
    <div className="app-layout">
      {/* ═══ Desktop Sidebar ═══════════════════════════════════════════ */}
      <aside className="sidebar">
        <div className="sidebar-brand">
          <h1>Homie<span> AI</span></h1>
        </div>
        <nav className="sidebar-nav">
          {NAV_ITEMS.map(item => (
            <button
              key={item.id}
              className={`nav-item ${activeTab === item.id ? 'active' : ''}`}
              onClick={() => setActiveTab(item.id)}
            >
              <span className="nav-icon">{item.icon}</span>
              {item.label}
            </button>
          ))}
        </nav>
        <div className="sidebar-footer">
          <p>Created by Jamsheed.K<br/>cubiec.in</p>
        </div>
      </aside>

      {/* ═══ Main Content ══════════════════════════════════════════════ */}
      <main className="main-content">
        {pages[activeTab]}
      </main>

      {/* ═══ Mobile Bottom Nav ═════════════════════════════════════════ */}
      <nav className="bottom-nav">
        <div className="bottom-nav-items">
          {NAV_ITEMS.map(item => (
            <button
              key={item.id}
              className={`bottom-nav-item ${activeTab === item.id ? 'active' : ''}`}
              onClick={() => setActiveTab(item.id)}
            >
              <span className="nav-icon">{item.icon}</span>
              {item.label}
            </button>
          ))}
        </div>
      </nav>

      {/* ═══ Toast Notifications ═══════════════════════════════════════ */}
      {state.toasts.length > 0 && (
        <div className="toast-container">
          {state.toasts.map(t => (
            <div
              key={t.id}
              className={`toast ${t.type}`}
              onClick={() => removeToast(t.id)}
            >
              {t.message}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

export default function App() {
  return (
    <StoreProvider>
      <AppContent />
    </StoreProvider>
  );
}
