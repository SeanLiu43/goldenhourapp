// sky.jsx — sky-gradient phase system, line icons, rating display.
// The sky is the protagonist of this app; these gradients carry the mood.

// ─── Sky palettes ────────────────────────────────────────────────────
// Each "skin" remaps the two hero phases (golden + blue). Picked via tweak.
const SKY_SKINS = {
  classic: {
    goldenEve: ['#ffd27a', '#f59a52', '#dd5a38', '#9a3a55', '#412a60', '#191c42'],
    goldenMorn: ['#ffe0a0', '#f6ab63', '#e07048', '#8f4a6a', '#3a3470', '#161b40'],
    blueEve: ['#f0926b', '#8a5a8c', '#4a4a8e', '#283a72', '#141c46', '#0c1234'],
    blueMorn: ['#e7b18c', '#7d6aa0', '#41538f', '#243a74', '#13204a', '#0b1438'],
  },
  peach: {
    goldenEve: ['#ffe1b0', '#ffb27a', '#f57d6b', '#c8567f', '#6a3f7e', '#241c4a'],
    goldenMorn: ['#ffeac6', '#ffc08a', '#f78f76', '#cf6488', '#6e4787', '#221d4c'],
    blueEve: ['#ffb38f', '#d27a9a', '#7a5c9e', '#3f4a8e', '#1f2456', '#0f1538'],
    blueMorn: ['#ffc6a3', '#c98aa8', '#6f63a0', '#384a8c', '#1c2654', '#0d1436'],
  },
  cool: {
    goldenEve: ['#ffd9a8', '#e6a778', '#b87a82', '#6a5c9e', '#34407e', '#141a44'],
    goldenMorn: ['#ffe3bb', '#e7b489', '#bc8593', '#6961a4', '#33437f', '#131a42'],
    blueEve: ['#c79a9a', '#8a7aa8', '#52589a', '#2c3878', '#161f50', '#0a1030'],
    blueMorn: ['#cfa8a8', '#8f80ad', '#565ea0', '#2f3c80', '#192254', '#0b1234'],
  },
};

// Phases that don't change with skin
const STATIC_PHASES = {
  day: ['#3f86cf', '#62a4dd', '#9ecdec', '#c9e6f4', '#dcf0f7', '#e6f4fa'],
  night: ['#26345f', '#1a2750', '#121d44', '#0c1538', '#080f2a', '#060a1f'],
  overcast: ['#5a626e', '#697079', '#7a818b', '#8a919b', '#99a0a9', '#a6adb5'],
};

function skyStops(phase, skin = 'classic') {
  if (STATIC_PHASES[phase]) return STATIC_PHASES[phase];
  return (SKY_SKINS[skin] || SKY_SKINS.classic)[phase] || SKY_SKINS.classic.goldenEve;
}

// A full sky scene used as a hero background. Glow rises from the horizon.
function SkyScene({ phase = 'goldenEve', skin = 'classic', children, radius = 0,
                    showSun = true, style = {} }) {
  const s = skyStops(phase, skin);
  const isNight = phase === 'night' || phase === 'blueEve' || phase === 'blueMorn';
  const grad = `radial-gradient(135% 95% at 50% 112%, ${s[0]} 0%, ${s[1]} 16%, ${s[2]} 34%, ${s[3]} 56%, ${s[4]} 78%, ${s[5]} 100%)`;
  return (
    <div style={{
      position: 'relative', overflow: 'hidden', borderRadius: radius,
      background: grad, ...style,
    }}>
      {/* sun / moon disc near horizon */}
      {showSun && phase !== 'overcast' && (
        <div style={{
          position: 'absolute', left: '50%', bottom: isNight ? '34%' : '14%',
          transform: 'translateX(-50%)',
          width: isNight ? 56 : 96, height: isNight ? 56 : 96, borderRadius: '50%',
          background: isNight
            ? 'radial-gradient(circle at 38% 35%, #fdf6e0, #e8e0c4 60%, #cfc7a8)'
            : 'radial-gradient(circle, #fff6df 0%, #ffe9b8 45%, rgba(255,220,150,0) 72%)',
          boxShadow: isNight
            ? '0 0 40px 6px rgba(240,236,210,0.35)'
            : '0 0 90px 30px rgba(255,210,140,0.55)',
        }} />
      )}
      {/* overcast haze */}
      {phase === 'overcast' && (
        <div style={{ position: 'absolute', inset: 0,
          background: 'repeating-linear-gradient(178deg, rgba(255,255,255,0.05) 0 14px, rgba(0,0,0,0.03) 14px 30px)' }} />
      )}
      {/* faint stars at night/blue */}
      {isNight && (
        <div style={{ position: 'absolute', inset: 0, opacity: 0.7 }}>
          {STAR_FIELD.map((st, i) => (
            <div key={i} style={{
              position: 'absolute', left: st.x + '%', top: st.y + '%',
              width: st.s, height: st.s, borderRadius: '50%', background: '#fff',
              opacity: st.o,
            }} />
          ))}
        </div>
      )}
      {/* horizon darkening at the very bottom */}
      <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: '26%',
        background: 'linear-gradient(180deg, rgba(0,0,0,0), rgba(0,0,0,0.28))' }} />
      <div style={{ position: 'relative', zIndex: 2, height: '100%' }}>{children}</div>
    </div>
  );
}

const STAR_FIELD = Array.from({ length: 26 }).map(() => ({
  x: Math.random() * 100, y: Math.random() * 62,
  s: Math.random() * 1.6 + 0.8, o: Math.random() * 0.5 + 0.3,
}));

// ─── Rating display — stars / bars / score, gold=good ────────────────
function ratingColor(r) {
  if (r >= 5) return '#ffcf6b';
  if (r >= 4) return '#f5b860';
  if (r >= 3) return '#d7a86a';
  if (r >= 2) return '#9aa0ab';
  return '#7c828d';
}

function Rating({ value, max = 5, style = 'stars', size = 16, gap = 3, color }) {
  const col = color || ratingColor(value);
  if (style === 'score') {
    return (
      <span style={{ display: 'inline-flex', alignItems: 'baseline', gap: 2,
                     fontVariantNumeric: 'tabular-nums', color: col, fontWeight: 600 }}>
        <span style={{ fontSize: size * 1.5, lineHeight: 1 }}>{value.toFixed(1)}</span>
        <span style={{ fontSize: size * 0.7, opacity: 0.6 }}>/ {max}</span>
      </span>
    );
  }
  if (style === 'bars') {
    return (
      <span style={{ display: 'inline-flex', gap, alignItems: 'flex-end' }}>
        {Array.from({ length: max }).map((_, i) => (
          <span key={i} style={{
            width: size * 0.42, height: size * (0.5 + i * 0.16),
            borderRadius: 2, background: i < value ? col : 'rgba(255,255,255,0.16)',
          }} />
        ))}
      </span>
    );
  }
  // stars
  return (
    <span style={{ display: 'inline-flex', gap, color: col }}>
      {Array.from({ length: max }).map((_, i) => (
        <Star key={i} filled={i < value} size={size} color={col}/>
      ))}
    </span>
  );
}

function Star({ filled, size = 16, color = '#f5b860' }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" style={{ display: 'block' }}>
      <path d="M12 2.5l2.9 6.1 6.6.9-4.8 4.6 1.2 6.6L12 18.6 6.1 21.3l1.2-6.6L2.5 9.5l6.6-.9L12 2.5z"
            fill={filled ? color : 'none'}
            stroke={filled ? color : 'rgba(255,255,255,0.28)'} strokeWidth="1.4"
            strokeLinejoin="round"/>
    </svg>
  );
}

// ─── Line icons ──────────────────────────────────────────────────────
function GIcon({ name, size = 22, color = 'currentColor', stroke = 1.7 }) {
  const st = { width: size, height: size, color, display: 'block', flexShrink: 0 };
  const p = { fill: 'none', stroke: 'currentColor', strokeWidth: stroke,
              strokeLinecap: 'round', strokeLinejoin: 'round' };
  switch (name) {
    case 'sun':
      return (<svg style={st} viewBox="0 0 24 24"><circle {...p} cx="12" cy="12" r="4.2"/><path {...p} d="M12 2.5v2.5M12 19v2.5M4.2 4.2l1.8 1.8M18 18l1.8 1.8M2.5 12H5M19 12h2.5M4.2 19.8l1.8-1.8M18 6l1.8-1.8"/></svg>);
    case 'sunrise':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M3 18h18M12 3v6M12 3l-3 3M12 3l3 3"/><path {...p} d="M6.5 18a5.5 5.5 0 0111 0"/></svg>);
    case 'sunset':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M3 18h18M12 9V3M12 9L9 6M12 9l3-3"/><path {...p} d="M6.5 18a5.5 5.5 0 0111 0"/></svg>);
    case 'moon':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M20 14.5A8 8 0 119.5 4 6.3 6.3 0 0020 14.5z"/></svg>);
    case 'horizon':
      return (<svg style={st} viewBox="0 0 24 24"><circle {...p} cx="12" cy="9" r="4"/><path {...p} d="M2 19h20M5 15.5h3M16 15.5h3"/></svg>);
    case 'cloud':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M7 18h9a4 4 0 000-8 5.5 5.5 0 00-10.6 1.5A3.5 3.5 0 007 18z"/></svg>);
    case 'eye':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7z"/><circle {...p} cx="12" cy="12" r="2.8"/></svg>);
    case 'pin':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M12 21s7-6 7-11a7 7 0 10-14 0c0 5 7 11 7 11z"/><circle {...p} cx="12" cy="10" r="2.6"/></svg>);
    case 'calendar':
      return (<svg style={st} viewBox="0 0 24 24"><rect {...p} x="3.5" y="5" width="17" height="16" rx="3"/><path {...p} d="M3.5 9.5h17M8 3v4M16 3v4"/></svg>);
    case 'gear':
      return (<svg style={st} viewBox="0 0 24 24"><circle {...p} cx="12" cy="12" r="3"/><path {...p} d="M12 2.5v3M12 18.5v3M4.2 4.2l2.1 2.1M17.7 17.7l2.1 2.1M2.5 12h3M18.5 12h3M4.2 19.8l2.1-2.1M17.7 6.3l2.1-2.1"/></svg>);
    case 'bell':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M6 9a6 6 0 0112 0c0 5 2 6 2 6H4s2-1 2-6z"/><path {...p} d="M10 19a2 2 0 004 0"/></svg>);
    case 'chevron':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M9 5l7 7-7 7"/></svg>);
    case 'back':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M15 5l-7 7 7 7"/></svg>);
    case 'search':
      return (<svg style={st} viewBox="0 0 24 24"><circle {...p} cx="11" cy="11" r="7"/><path {...p} d="M20 20l-4-4"/></svg>);
    case 'plus':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M12 5v14M5 12h14"/></svg>);
    case 'crosshair':
      return (<svg style={st} viewBox="0 0 24 24"><circle {...p} cx="12" cy="12" r="7"/><path {...p} d="M12 2v3M12 19v3M2 12h3M19 12h3"/><circle cx="12" cy="12" r="1.6" fill="currentColor" stroke="none"/></svg>);
    case 'wind':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M3 8h11a3 3 0 10-3-3M3 16h14a3 3 0 11-3 3"/></svg>);
    case 'info':
      return (<svg style={st} viewBox="0 0 24 24"><circle {...p} cx="12" cy="12" r="9"/><path {...p} d="M12 11v5M12 8h.01"/></svg>);
    case 'warn':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M12 3l9 16H3l9-16z"/><path {...p} d="M12 10v4M12 17h.01"/></svg>);
    case 'check':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M5 12l5 5 9-11"/></svg>);
    case 'spark':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M12 3l1.8 5.4L19 10l-5.2 1.6L12 17l-1.8-5.4L5 10l5.2-1.6L12 3z"/></svg>);
    case 'feedback':
      return (<svg style={st} viewBox="0 0 24 24"><path {...p} d="M4 5h16v11H9l-4 3V5z"/></svg>);
    default: return null;
  }
}

window.SkyScene = SkyScene;
window.skyStops = skyStops;
window.Rating = Rating;
window.ratingColor = ratingColor;
window.GIcon = GIcon;
window.SKY_SKINS = SKY_SKINS;
