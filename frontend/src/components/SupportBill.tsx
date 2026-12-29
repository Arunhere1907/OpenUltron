import { useEffect, useState, type ReactNode } from 'react';
import { X } from 'lucide-react';
import { errorText, saveQr } from '../lib/brain';
import { onNativePhone, onPhone } from '../lib/phone';

// Tips: UPI in India, USDT (ERC-20) everywhere else. No link that opens a UPI app: PhonePe declines payments to a person that start from one.
const UPI = 'openultron@ybl';
const USDT = '0x0FCC9898c5b9a3AC2961a05bAcd983405F3Bc584';
export const WAYS = {
  upi: { sign: '₹', cup: 'chai', tips: ['21', '51', '101'], more: ['', 'a snack', 'a lunch'], cups: ['a chai', 'चाय', 'a coffee', 'কফি', 'चहा', 'காபி', 'ચા', 'టీ'], id: UPI, idName: 'UPI ID', other: 'Outside India? Tip with crypto', qr: '/support/upi.png', alt: 'UPI QR code' },
  usdt: { sign: '$', cup: 'coffee', tips: ['5', '10', '25'], more: ['', 'a lunch', 'a dinner'], cups: ['a coffee', 'un café', 'ein Kaffee', 'コーヒー', 'un caffè', '커피', 'кофе', '咖啡', 'قهوة'], id: USDT, idName: 'address', other: 'In India? Tip with UPI', qr: '/support/usdt-erc20.png', alt: 'QR code for the USDT (ERC-20) address' },
};
// The smallest tip is one cup, in the words of the people who see it (cups above).
const inIndia = () => /^Asia\/(Kolkata|Calcutta)$/.test(Intl.DateTimeFormat().resolvedOptions().timeZone);

/** A short ask for a tip: the QR code first, then small amounts. */
export function SupportBill({ title, onClose, foot, children }: { title?: string; onClose: () => void; foot?: ReactNode; children: ReactNode }) {
  const [by, setBy] = useState<keyof typeof WAYS>(() => (inIndia() ? 'upi' : 'usdt'));
  const [pick, setPick] = useState(-1); // no amount is chosen for you
  const [said, setSaid] = useState('');
  const way = WAYS[by];
  const [cup, setCup] = useState(0);
  useEffect(() => {
    if (window.matchMedia?.('(prefers-reduced-motion:reduce)').matches) return;
    const id = window.setInterval(() => setCup((c) => c + 1), 1600);
    return () => clearInterval(id);
  }, []);
  const tip = way.tips[pick] ? way.sign + way.tips[pick] : ''; // '' = any amount
  const type = tip ? `type ${tip}` : 'type any amount';
  return (
    <div className="jv-scrim jv-tour-scrim" onClick={onClose}>
      <section className={`jv-panel jv-bill ${foot ? 'jv-bill-footed' : ''}`} role="dialog" aria-modal="true" aria-label="Support Ultron" onClick={(e) => e.stopPropagation()}>
        <button className="jv-icon jv-bill-x" onClick={onClose} aria-label="Close" autoFocus>
          <X size={18} />
        </button>
        <div className="jv-bill-ask">
          <h2>{title ?? `Buy me a ${way.cup} ☕`}</h2>
          <p>Ultron is free, and one person builds it. {title ? `If you like it, buy me a ${way.cup} ☕` : 'If it helps you, a small tip keeps it going.'}</p>
          <div className="jv-pay">
            <img src={way.qr} alt={way.alt} />
            <div>
              <b>{by === 'upi' ? way.id : 'USDT (ERC-20)'}</b>
              <p role="status">
                {said ||
                  (by === 'usdt'
                    ? `Send ${way.tips[pick] ?? 'any amount of'} USDT on the Ethereum (ERC-20) network.`
                    : onPhone()
                      ? `Save the QR code, pick it from the gallery in your UPI app, and ${type}.`
                      : `Scan with any UPI app and ${type}.`)}
              </p>
              {by === 'upi' && onNativePhone() && (
                <button className="jv-reset jv-go" onClick={() => void saveQr().then(() => setSaid(`Saved to your gallery. In your UPI app, ${type}.`)).catch((e) => setSaid(errorText(e)))}>
                  Download QR
                </button>
              )}
              <button className="jv-reset" onClick={() => void navigator.clipboard.writeText(way.id).then(() => setSaid(`Copied: ${way.id}`)).catch(() => setSaid(way.id))}>
                Copy {way.idName}
              </button>
              <button className="jv-later" onClick={() => (setBy(by === 'upi' ? 'usdt' : 'upi'), setPick(-1), setSaid(''))}>
                {way.other}
              </button>
            </div>
          </div>
          <div className="jv-tips" role="group" aria-label="Tip">
            {way.tips.map((n, i) => (
              <button key={i} aria-pressed={i === pick} aria-label={`${way.sign}${n}, ${way.more[i] || way.cups[0]}`} onClick={() => (setPick(i === pick ? -1 : i), setSaid(''))}>
                {way.sign}
                {n}
                <small>{way.more[i] || way.cups[cup % way.cups.length]}</small>
              </button>
            ))}
          </div>
          <div className="jv-bill-free">
            {children}
            <button className="jv-reset" onClick={onClose}>
              Not this time
            </button>
          </div>
        </div>
        {foot && <div className="jv-bill-foot">{foot}</div>}
      </section>
    </div>
  );
}
