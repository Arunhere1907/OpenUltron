import { useEffect, useState, type ReactNode } from 'react';
import { invoke } from '@tauri-apps/api/core';
import { unlocked } from '../lib/early';
import { checkKey, keysSupported, savedKey, saveKey, type License } from '../lib/license';
import { onIosApp } from '../lib/phone';

/** The iPhone app, before its public release: a supporter key opens it (lib/early.ts, 'iphone'). */
export function IosGate({ children }: { children: ReactNode }) {
  const [lic, setLic] = useState<License | null | undefined>(undefined); // undefined: checking
  const [key, setKey] = useState('');
  const [error, setError] = useState('');
  useEffect(() => {
    void checkKey(savedKey()).then(setLic);
  }, []);
  if (!onIosApp() || unlocked('iphone', lic ?? null)) return <>{children}</>;
  if (lic === undefined) return null; // a supporter never sees the lock flash

  const submit = async () => {
    const ok = await checkKey(key);
    if (!ok && !(await keysSupported())) return setError('This iPhone is too old to check keys. Ultron needs iOS 17 or newer.');
    if (!ok) return setError('That key is not valid, or it has run out.');
    saveKey(key);
    setLic(ok);
  };

  return (
    <div style={{ minHeight: '100vh', display: 'grid', placeItems: 'center', background: '#07080b', color: '#e8e8ea', fontFamily: 'system-ui, sans-serif', padding: 24 }}>
      <div style={{ width: '100%', maxWidth: 380, textAlign: 'center' }}>
        <div style={{ width: 72, height: 72, margin: '0 auto 20px', borderRadius: '50%', background: 'radial-gradient(circle, #ff3b3b 0%, #7a0d0d 55%, transparent 72%)', boxShadow: '0 0 40px #ff2a2a66' }} />
        <h1 style={{ fontSize: 22, margin: '0 0 8px', letterSpacing: 2 }}>EARLY ACCESS</h1>
        <p style={{ color: '#9a9aa2', margin: '0 0 20px', lineHeight: 1.5 }}>
          Ultron for iPhone reaches supporters first, then turns free for everyone. Pilot (Ultron using your apps) is Android-only: iOS doesn’t allow it. Paste your supporter key.
        </p>
        <textarea
          value={key}
          onChange={(e) => (setKey(e.target.value), setError(''))}
          placeholder="PRO1...."
          rows={3}
          spellCheck={false}
          aria-label="Supporter key"
          style={{ width: '100%', boxSizing: 'border-box', background: '#111318', color: '#e8e8ea', border: '1px solid #2a2d36', borderRadius: 10, padding: 12, fontFamily: 'monospace', fontSize: 12, resize: 'none' }}
        />
        {error && <p role="alert" style={{ color: '#ff6b6b', margin: '10px 0 0' }}>{error}</p>}
        <button
          onClick={() => void submit()}
          disabled={!key.trim()}
          style={{ width: '100%', marginTop: 14, padding: 12, border: 0, borderRadius: 10, background: '#d11f1f', color: '#fff', fontSize: 15, fontWeight: 600, opacity: key.trim() ? 1 : 0.5 }}
        >
          Unlock
        </button>
        <button onClick={() => void invoke('plugin:ultronbrain|open', { page: 'early' }).catch(() => undefined)} style={{ display: 'block', margin: '16px auto 0', background: 'none', border: 0, color: '#ff6b6b', fontSize: 15 }}>
          How to get a key
        </button>
      </div>
    </div>
  );
}
