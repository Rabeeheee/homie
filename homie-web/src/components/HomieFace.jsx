import { useState, useEffect, useRef } from 'react';

// ── Animated OLED-style Homie Face (SVG) ────────────────────────────────
// Mirrors the Flutter CustomPaint HomieFaceWidget with blink + mood faces

export default function HomieFace({ mood = 'normal', size = 160 }) {
  const [blinkProgress, setBlinkProgress] = useState(1);
  const blinkTimer = useRef(null);
  const mounted = useRef(true);

  useEffect(() => {
    mounted.current = true;
    startBlinkLoop();
    return () => {
      mounted.current = false;
      clearTimeout(blinkTimer.current);
    };
  }, []);

  function startBlinkLoop() {
    function doBlink() {
      if (!mounted.current) return;
      const delay = 2800 + Math.random() * 2000;
      blinkTimer.current = setTimeout(() => {
        if (!mounted.current) return;
        // Close eyes
        setBlinkProgress(0.05);
        setTimeout(() => {
          if (!mounted.current) return;
          // Open eyes
          setBlinkProgress(1);
          doBlink();
        }, 200);
      }, delay);
    }
    doBlink();
  }

  const cx = size / 2;
  const cy = size / 2;
  const r = size * 0.42;
  const eyeY = cy - r * 0.18;
  const eyeOffX = r * 0.32;
  const eyeW = r * 0.22;
  const eyeH = r * 0.28 * blinkProgress;

  const m = mood.toLowerCase();

  return (
    <div className="homie-face-container">
      <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`}>
        {/* Glow */}
        <defs>
          <filter id="glow">
            <feGaussianBlur stdDeviation="8" result="coloredBlur"/>
            <feMerge>
              <feMergeNode in="coloredBlur"/>
              <feMergeNode in="SourceGraphic"/>
            </feMerge>
          </filter>
        </defs>

        {/* Face circle */}
        <circle cx={cx} cy={cy} r={r} fill="#111111" stroke="white" strokeWidth="2.5" filter="url(#glow)" />

        {/* Mood-specific face parts */}
        {m === 'happy' && <HappyFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} />}
        {m === 'sad' && <SadFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} bp={blinkProgress} />}
        {m === 'surprised' && <SurprisedFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} bp={blinkProgress} />}
        {m === 'angry' && <AngryFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} bp={blinkProgress} />}
        {m === 'thinking' && <ThinkingFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} bp={blinkProgress} />}
        {m === 'wink' && <WinkFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} bp={blinkProgress} />}
        {m === 'love' && <LoveFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} />}
        {(m === 'sleepy' || m === 'sleep') && <SleepFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} />}
        {!['happy','sad','surprised','angry','thinking','wink','love','sleepy','sleep'].includes(m) &&
          <NormalFace cx={cx} cy={cy} r={r} eyeY={eyeY} eyeOffX={eyeOffX} eyeW={eyeW} eyeH={eyeH} bp={blinkProgress} />}
      </svg>
    </div>
  );
}

// ── Normal Face ─────────────────────────────────────────────────────────
function NormalFace({ cx, cy, r, eyeY, eyeOffX, eyeW, eyeH }) {
  const mouthY = cy + r * 0.3;
  return (
    <g>
      <ellipse cx={cx - eyeOffX} cy={eyeY} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      <ellipse cx={cx + eyeOffX} cy={eyeY} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      <path
        d={`M ${cx - r * 0.22} ${mouthY} Q ${cx} ${mouthY + r * 0.04} ${cx + r * 0.22} ${mouthY}`}
        stroke="white" strokeWidth="2.2" strokeLinecap="round" fill="none"
      />
    </g>
  );
}

// ── Happy Face ──────────────────────────────────────────────────────────
function HappyFace({ cx, cy, r, eyeY, eyeOffX, eyeW, eyeH }) {
  const mouthY = cy + r * 0.26;
  return (
    <g>
      {/* Happy arc eyes */}
      <path
        d={`M ${cx - eyeOffX - eyeW * 0.55} ${eyeY} A ${eyeW * 0.55} ${eyeH * 0.6} 0 0 1 ${cx - eyeOffX + eyeW * 0.55} ${eyeY}`}
        stroke="white" strokeWidth="2.5" strokeLinecap="round" fill="none"
      />
      <path
        d={`M ${cx + eyeOffX - eyeW * 0.55} ${eyeY} A ${eyeW * 0.55} ${eyeH * 0.6} 0 0 1 ${cx + eyeOffX + eyeW * 0.55} ${eyeY}`}
        stroke="white" strokeWidth="2.5" strokeLinecap="round" fill="none"
      />
      {/* Big smile */}
      <path
        d={`M ${cx - r * 0.28} ${mouthY} Q ${cx} ${mouthY + r * 0.22} ${cx + r * 0.28} ${mouthY}`}
        stroke="white" strokeWidth="2.2" strokeLinecap="round" fill="none"
      />
    </g>
  );
}

// ── Sad Face ────────────────────────────────────────────────────────────
function SadFace({ cx, cy, r, eyeY, eyeOffX, eyeW, eyeH }) {
  const mouthY = cy + r * 0.38;
  return (
    <g>
      <ellipse cx={cx - eyeOffX} cy={eyeY + r * 0.05} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      <ellipse cx={cx + eyeOffX} cy={eyeY + r * 0.05} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      {/* Frown */}
      <path
        d={`M ${cx - r * 0.24} ${mouthY} Q ${cx} ${mouthY - r * 0.16} ${cx + r * 0.24} ${mouthY}`}
        stroke="white" strokeWidth="2.2" strokeLinecap="round" fill="none"
      />
      {/* Tear */}
      <ellipse cx={cx - eyeOffX} cy={eyeY + r * 0.18} rx={2} ry={3.5} fill="#AAAAAA" />
    </g>
  );
}

// ── Surprised Face ──────────────────────────────────────────────────────
function SurprisedFace({ cx, cy, r, eyeY, eyeOffX, eyeW, bp }) {
  const bigEyeH = r * 0.36 * bp;
  const mouthY = cy + r * 0.32;
  return (
    <g>
      <ellipse cx={cx - eyeOffX} cy={eyeY} rx={eyeW * 0.575} ry={bigEyeH * 0.575} fill="white" />
      <ellipse cx={cx + eyeOffX} cy={eyeY} rx={eyeW * 0.575} ry={bigEyeH * 0.575} fill="white" />
      {/* O mouth */}
      <ellipse cx={cx} cy={mouthY} rx={r * 0.1} ry={r * 0.12}
        stroke="white" strokeWidth="2.2" fill="none"
      />
    </g>
  );
}

// ── Angry Face ──────────────────────────────────────────────────────────
function AngryFace({ cx, cy, r, eyeY, eyeOffX, eyeW, eyeH }) {
  const mouthY = cy + r * 0.38;
  return (
    <g>
      <ellipse cx={cx - eyeOffX} cy={eyeY} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      <ellipse cx={cx + eyeOffX} cy={eyeY} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      {/* Angry brows */}
      <line x1={cx - eyeOffX - eyeW * 0.5} y1={eyeY - eyeH * 0.9} x2={cx - eyeOffX + eyeW * 0.3} y2={eyeY - eyeH * 0.5}
        stroke="white" strokeWidth="2.5" strokeLinecap="round" />
      <line x1={cx + eyeOffX + eyeW * 0.5} y1={eyeY - eyeH * 0.9} x2={cx + eyeOffX - eyeW * 0.3} y2={eyeY - eyeH * 0.5}
        stroke="white" strokeWidth="2.5" strokeLinecap="round" />
      {/* Angry frown */}
      <path
        d={`M ${cx - r * 0.24} ${mouthY} Q ${cx} ${mouthY - r * 0.12} ${cx + r * 0.24} ${mouthY}`}
        stroke="white" strokeWidth="2.2" strokeLinecap="round" fill="none"
      />
    </g>
  );
}

// ── Thinking Face ───────────────────────────────────────────────────────
function ThinkingFace({ cx, cy, r, eyeY, eyeOffX, eyeW, eyeH }) {
  const mouthY = cy + r * 0.32;
  return (
    <g>
      <ellipse cx={cx - eyeOffX} cy={eyeY} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      <ellipse cx={cx + eyeOffX} cy={eyeY} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      {/* Pupils looking up-right */}
      <circle cx={cx - eyeOffX + 2} cy={eyeY - 2} r={3} fill="black" />
      <circle cx={cx + eyeOffX + 2} cy={eyeY - 2} r={3} fill="black" />
      {/* Squiggly mouth */}
      <path
        d={`M ${cx - r * 0.18} ${mouthY} Q ${cx - r * 0.08} ${mouthY - 5} ${cx} ${mouthY} Q ${cx + r * 0.08} ${mouthY + 5} ${cx + r * 0.18} ${mouthY}`}
        stroke="white" strokeWidth="2.2" strokeLinecap="round" fill="none"
      />
      {/* Thought dots */}
      <circle cx={cx + r * 0.42} cy={cy - r * 0.15} r={3} fill="white" />
      <circle cx={cx + r * 0.52} cy={cy - r * 0.3} r={4.5} fill="white" />
      <circle cx={cx + r * 0.62} cy={cy - r * 0.47} r={6} fill="white" />
    </g>
  );
}

// ── Wink Face ───────────────────────────────────────────────────────────
function WinkFace({ cx, cy, r, eyeY, eyeOffX, eyeW, eyeH }) {
  const mouthY = cy + r * 0.3;
  return (
    <g>
      {/* Left eye normal */}
      <ellipse cx={cx - eyeOffX} cy={eyeY} rx={eyeW / 2} ry={eyeH / 2} fill="white" />
      {/* Right eye wink */}
      <path
        d={`M ${cx + eyeOffX - eyeW * 0.5} ${eyeY} A ${eyeW * 0.5} ${eyeH * 0.35} 0 0 1 ${cx + eyeOffX + eyeW * 0.5} ${eyeY}`}
        stroke="white" strokeWidth="2.5" strokeLinecap="round" fill="none"
      />
      {/* Smirk */}
      <path
        d={`M ${cx - r * 0.1} ${mouthY} Q ${cx + r * 0.1} ${mouthY + r * 0.12} ${cx + r * 0.24} ${mouthY - r * 0.04}`}
        stroke="white" strokeWidth="2.2" strokeLinecap="round" fill="none"
      />
    </g>
  );
}

// ── Love Face ───────────────────────────────────────────────────────────
function LoveFace({ cx, cy, r, eyeY, eyeOffX, eyeW }) {
  const mouthY = cy + r * 0.3;
  const hs = eyeW * 0.55;
  return (
    <g>
      {/* Heart eyes */}
      <Heart cx={cx - eyeOffX} cy={eyeY} size={hs} />
      <Heart cx={cx + eyeOffX} cy={eyeY} size={hs} />
      {/* Smile */}
      <path
        d={`M ${cx - r * 0.26} ${mouthY} Q ${cx} ${mouthY + r * 0.18} ${cx + r * 0.26} ${mouthY}`}
        stroke="white" strokeWidth="2.2" strokeLinecap="round" fill="none"
      />
    </g>
  );
}

function Heart({ cx, cy, size }) {
  const s = size;
  return (
    <path
      d={`M ${cx} ${cy + s * 0.3}
          C ${cx - s * 1.0} ${cy - s * 0.5} ${cx - s * 1.8} ${cy + s * 0.2} ${cx} ${cy + s * 1.2}
          C ${cx + s * 1.8} ${cy + s * 0.2} ${cx + s * 1.0} ${cy - s * 0.5} ${cx} ${cy + s * 0.3} Z`}
      fill="white"
    />
  );
}

// ── Sleep Face ──────────────────────────────────────────────────────────
function SleepFace({ cx, cy, r, eyeY, eyeOffX, eyeW }) {
  const mouthY = cy + r * 0.32;
  return (
    <g>
      {/* Closed eyes */}
      <line x1={cx - eyeOffX - eyeW * 0.5} y1={eyeY} x2={cx - eyeOffX + eyeW * 0.5} y2={eyeY}
        stroke="white" strokeWidth="2" strokeLinecap="round" />
      <line x1={cx + eyeOffX - eyeW * 0.5} y1={eyeY} x2={cx + eyeOffX + eyeW * 0.5} y2={eyeY}
        stroke="white" strokeWidth="2" strokeLinecap="round" />
      {/* Relaxed mouth */}
      <path
        d={`M ${cx - r * 0.16} ${mouthY} Q ${cx} ${mouthY + r * 0.06} ${cx + r * 0.16} ${mouthY}`}
        stroke="white" strokeWidth="2.2" strokeLinecap="round" fill="none"
      />
      {/* Zzz */}
      <text x={cx + r * 0.45} y={cy - r * 0.2} fill="#AAAAAA" fontSize="10" fontWeight="bold" fontFamily="var(--font)">z</text>
      <text x={cx + r * 0.52} y={cy - r * 0.35} fill="#AAAAAA" fontSize="12" fontWeight="bold" fontFamily="var(--font)">z</text>
      <text x={cx + r * 0.58} y={cy - r * 0.52} fill="#AAAAAA" fontSize="14" fontWeight="bold" fontFamily="var(--font)">z</text>
    </g>
  );
}
