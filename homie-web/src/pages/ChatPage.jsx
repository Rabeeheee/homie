import { useState, useRef, useEffect, useCallback } from 'react';
import { useStore, ACTIONS } from '../store.jsx';
import { api } from '../api.js';
import { QUICK_REPLIES, ANIM_TYPE_EMOJI, AI_POLL_INTERVAL } from '../constants.js';

export default function ChatPage() {
  const { state, dispatch, addToast } = useStore();
  const [input, setInput] = useState('');
  const messagesEndRef = useRef(null);
  const pollTimer = useRef(null);

  const { messages, chatState } = state;
  const isThinking = chatState === 'thinking' || chatState === 'sending';

  // Auto-scroll to bottom
  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages, chatState]);

  // ── Send message + poll for AI response ─────────────────────────────
  const sendMessage = useCallback(async (text) => {
    const trimmed = text.trim();
    if (!trimmed || isThinking) return;

    setInput('');
    dispatch({ type: ACTIONS.CHAT_ADD_USER_MSG, payload: trimmed });
    dispatch({ type: ACTIONS.CHAT_SET_SENDING });

    try {
      await api.sendChat(trimmed);
      dispatch({ type: ACTIONS.CHAT_SET_THINKING });

      // Poll /aistatus
      pollTimer.current = setInterval(async () => {
        try {
          const data = await api.pollAiStatus();
          if (data && !data.thinking && data.hasResponse) {
            clearInterval(pollTimer.current);
            dispatch({
              type: ACTIONS.CHAT_ADD_BOT_MSG,
              payload: {
                response: data.response,
                animType: data.animType || 'normal',
                provider: data.provider || '',
              },
            });
          }
        } catch {
          clearInterval(pollTimer.current);
          dispatch({ type: ACTIONS.CHAT_ERROR, payload: 'Lost connection while waiting for response' });
          addToast('Failed to get AI response', 'error');
        }
      }, AI_POLL_INTERVAL);
    } catch {
      dispatch({ type: ACTIONS.CHAT_ERROR, payload: 'Failed to send message' });
      addToast('Failed to send message', 'error');
    }
  }, [isThinking, dispatch, addToast]);

  // Cleanup polling on unmount
  useEffect(() => {
    return () => clearInterval(pollTimer.current);
  }, []);

  function handleKeyDown(e) {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      sendMessage(input);
    }
  }

  function handleClear() {
    clearInterval(pollTimer.current);
    dispatch({ type: ACTIONS.CHAT_CLEAR });
  }

  return (
    <div className="page" style={{ display: 'flex', flexDirection: 'column', height: 'calc(100vh - 0px)', padding: 0 }}>
      {/* Header */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '20px 24px 12px' }}>
        <h2 style={{ fontSize: 24, fontWeight: 700 }}>Chat</h2>
        {messages.length > 0 && (
          <button className="btn-icon" onClick={handleClear} title="Clear chat">🗑️</button>
        )}
      </div>

      {/* Messages */}
      <div className="chat-messages">
        {messages.length === 0 && chatState === 'idle' && (
          <div className="empty-state" style={{ flex: 1 }}>
            <span className="emoji">🤖</span>
            <h3>Hey there!</h3>
            <p>Ask Homie anything…</p>
          </div>
        )}
        {messages.map((msg, i) => (
          <MessageBubble key={i} message={msg} />
        ))}
        {isThinking && <ThinkingBubble />}
        <div ref={messagesEndRef} />
      </div>

      {/* Quick Replies */}
      {!isThinking && (
        <div className="quick-replies">
          {QUICK_REPLIES.map((label, i) => (
            <button
              key={i}
              className="chip"
              onClick={() => sendMessage(label.split(' ').pop())}
            >
              {label}
            </button>
          ))}
        </div>
      )}

      {/* Input Bar */}
      <div className="chat-input-bar">
        <input
          className="input"
          type="text"
          placeholder="Ask Homie something..."
          value={input}
          onChange={e => setInput(e.target.value)}
          onKeyDown={handleKeyDown}
          disabled={isThinking}
        />
        <button
          className="send-btn"
          onClick={() => sendMessage(input)}
          disabled={isThinking || !input.trim()}
        >
          {isThinking ? '⏳' : '➤'}
        </button>
      </div>
    </div>
  );
}

// ── Message Bubble ──────────────────────────────────────────────────────
function MessageBubble({ message }) {
  const { text, isUser, animType, provider } = message;
  const emoji = ANIM_TYPE_EMOJI[animType?.toLowerCase()] || '🙂';

  return (
    <div className={`message-row ${isUser ? 'user' : 'bot'}`}>
      {!isUser && <div className="message-avatar">{emoji}</div>}
      <div className="message-content">
        <div className="message-bubble">{text}</div>
        {!isUser && provider && (
          <span className="message-provider">via {provider}</span>
        )}
      </div>
    </div>
  );
}

// ── Thinking Bubble ─────────────────────────────────────────────────────
function ThinkingBubble() {
  return (
    <div className="message-row bot">
      <div className="message-avatar">🤔</div>
      <div className="message-content">
        <div className="message-bubble">
          <div className="typing-dots">
            <span /><span /><span />
          </div>
        </div>
      </div>
    </div>
  );
}
