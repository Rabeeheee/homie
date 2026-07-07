import { createContext, useContext, useReducer, useCallback } from 'react';

// ── Initial State ──────────────────────────────────────────────────────
const initialState = {
  // Status
  status: null,
  statusLoading: true,
  statusError: null,

  // Chat
  messages: [],
  chatState: 'idle', // idle | sending | thinking | error
  chatError: null,

  // Memories
  memories: [],
  memoriesLoading: true,
  memoriesError: null,

  // Reminders
  reminders: [],
  remindersLoading: true,
  remindersError: null,

  // Modes
  activeMode: 9,
  activeMood: 1,

  // Toast
  toasts: [],
};

// ── Action Types ───────────────────────────────────────────────────────
const ACTIONS = {
  // Status
  STATUS_LOADING: 'STATUS_LOADING',
  STATUS_LOADED: 'STATUS_LOADED',
  STATUS_ERROR: 'STATUS_ERROR',

  // Chat
  CHAT_ADD_USER_MSG: 'CHAT_ADD_USER_MSG',
  CHAT_SET_SENDING: 'CHAT_SET_SENDING',
  CHAT_SET_THINKING: 'CHAT_SET_THINKING',
  CHAT_ADD_BOT_MSG: 'CHAT_ADD_BOT_MSG',
  CHAT_ERROR: 'CHAT_ERROR',
  CHAT_CLEAR: 'CHAT_CLEAR',

  // Memories
  MEMORIES_LOADING: 'MEMORIES_LOADING',
  MEMORIES_LOADED: 'MEMORIES_LOADED',
  MEMORIES_ERROR: 'MEMORIES_ERROR',

  // Reminders
  REMINDERS_LOADING: 'REMINDERS_LOADING',
  REMINDERS_LOADED: 'REMINDERS_LOADED',
  REMINDERS_ERROR: 'REMINDERS_ERROR',

  // Modes
  SET_ACTIVE_MODE: 'SET_ACTIVE_MODE',
  SET_ACTIVE_MOOD: 'SET_ACTIVE_MOOD',

  // Toast
  ADD_TOAST: 'ADD_TOAST',
  REMOVE_TOAST: 'REMOVE_TOAST',
};

// ── Reducer ────────────────────────────────────────────────────────────
function reducer(state, action) {
  switch (action.type) {
    // Status
    case ACTIONS.STATUS_LOADING:
      return { ...state, statusLoading: true };
    case ACTIONS.STATUS_LOADED:
      return {
        ...state,
        status: action.payload,
        statusLoading: false,
        statusError: null,
        activeMode: action.payload.mode ?? state.activeMode,
        activeMood: action.payload.mood ?? state.activeMood,
      };
    case ACTIONS.STATUS_ERROR:
      return { ...state, statusLoading: false, statusError: action.payload };

    // Chat
    case ACTIONS.CHAT_ADD_USER_MSG:
      return {
        ...state,
        messages: [...state.messages, {
          text: action.payload,
          isUser: true,
          animType: 'normal',
          provider: '',
          timestamp: Date.now(),
        }],
      };
    case ACTIONS.CHAT_SET_SENDING:
      return { ...state, chatState: 'sending' };
    case ACTIONS.CHAT_SET_THINKING:
      return { ...state, chatState: 'thinking' };
    case ACTIONS.CHAT_ADD_BOT_MSG:
      return {
        ...state,
        chatState: 'idle',
        messages: [...state.messages, {
          text: action.payload.response,
          isUser: false,
          animType: action.payload.animType || 'normal',
          provider: action.payload.provider || '',
          timestamp: Date.now(),
        }],
      };
    case ACTIONS.CHAT_ERROR:
      return { ...state, chatState: 'error', chatError: action.payload };
    case ACTIONS.CHAT_CLEAR:
      return { ...state, messages: [], chatState: 'idle', chatError: null };

    // Memories
    case ACTIONS.MEMORIES_LOADING:
      return { ...state, memoriesLoading: true };
    case ACTIONS.MEMORIES_LOADED:
      return { ...state, memories: action.payload, memoriesLoading: false, memoriesError: null };
    case ACTIONS.MEMORIES_ERROR:
      return { ...state, memoriesLoading: false, memoriesError: action.payload };

    // Reminders
    case ACTIONS.REMINDERS_LOADING:
      return { ...state, remindersLoading: true };
    case ACTIONS.REMINDERS_LOADED:
      return { ...state, reminders: action.payload, remindersLoading: false, remindersError: null };
    case ACTIONS.REMINDERS_ERROR:
      return { ...state, remindersLoading: false, remindersError: action.payload };

    // Modes
    case ACTIONS.SET_ACTIVE_MODE:
      return { ...state, activeMode: action.payload };
    case ACTIONS.SET_ACTIVE_MOOD:
      return { ...state, activeMood: action.payload };

    // Toast
    case ACTIONS.ADD_TOAST:
      return { ...state, toasts: [...state.toasts, { id: Date.now(), ...action.payload }] };
    case ACTIONS.REMOVE_TOAST:
      return { ...state, toasts: state.toasts.filter(t => t.id !== action.payload) };

    default:
      return state;
  }
}

// ── Context ────────────────────────────────────────────────────────────
const StoreContext = createContext(null);

export function StoreProvider({ children }) {
  const [state, dispatch] = useReducer(reducer, initialState);

  const addToast = useCallback((message, type = 'info') => {
    const id = Date.now();
    dispatch({ type: ACTIONS.ADD_TOAST, payload: { message, type } });
    setTimeout(() => dispatch({ type: ACTIONS.REMOVE_TOAST, payload: id }), 3500);
  }, []);

  return (
    <StoreContext.Provider value={{ state, dispatch, ACTIONS, addToast }}>
      {children}
    </StoreContext.Provider>
  );
}

export function useStore() {
  const ctx = useContext(StoreContext);
  if (!ctx) throw new Error('useStore must be used within StoreProvider');
  return ctx;
}

export { ACTIONS };
