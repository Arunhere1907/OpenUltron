import { useState, type ReactNode } from 'react';
import { X } from 'lucide-react';
import { errorText, saveQr } from '../lib/brain';
import { onPhone } from '../lib/phone';
import type { Bill } from '../lib/supportStats';

// Tips: UPI in India, USDT (ERC-20) everywhere else. No link that opens a UPI app: PhonePe declines payments to a person that start from one.
const UPI = 'openultron@ybl';
const USDT = '0x0FCC9898c5b9a3AC2961a05bAcd983405F3Bc584';
const WAYS = {
  upi: { sign: '₹', tips: ['99', '299', '999'], id: UPI, idName: 'UPI ID', qr: '/support/upi.png', alt: 'UPI QR code', other: 'Outside India? Pay with USDT' },
  usdt: { sign: '$', tips: ['3', '10', '30'], id: USDT, idName: 'address', qr: '/support/usdt-erc20.png', alt: 'QR code for the USDT (ERC-20) address', other: 'In India? Pay with UPI' },
};
const FOR = ['a coffee', 'a lunch', 'a big help'];
const inIndia = () => /^Asia\/(Kolkata|Calcutta)$/.test(Intl.DateTimeFormat().resolvedOptions().timeZone);

/** Your month with Ultron as a receipt that adds up to zero, and a tip if you like. */
export function SupportBill({ bill, onClose, children }: { bill: Bill; onClose: () => void; children: ReactNode }) {
  const [by, setBy] = useState<keyof typeof WAYS>(() => (inIndia() ? 'upi' : 'usdt'));
  const [pick, setPick] = useState(1);
  const [paying, setPaying] = useState(false);
  const [said, setSaid] = useState('');
  const way = WAYS[by];
  const tip = way.tips[pick] ? way.sign + way.tips[pick] : ''; // '' = any amount
  const type = tip ? `type ${tip}` : 'type any amount you like';
  const row = ([name, n]: [string, string]) => (
    <div key={name}>
      <dt>{name}</dt>
      <dd>{n}</dd>
    </div>
  );
  return (
    <div className="jv-scrim jv-tour-scrim" onClick={onClose}>
      <section className="jv-panel jv-bill" role="dialog" aria-modal="true" aria-label="Support Ultron" onClick={(e) => e.stopPropagation()}>
        <button className="jv-icon jv-bill-x" onClick={onClose} aria-label="Close" autoFocus>
          <X size={18} />
        </button>
        <div className="jv-receipt">
          <b>ULTRON</b>
          <p>Your month, itemised</p>
          <dl>{bill.rows.map(row)}</dl>
          <dl>{([['Ads shown', '0'], ['Your data sold', '0']] as [string, string][]).map(row)}</dl>
          <dl className="jv-owe">{row(['YOU OWE', `${way.sign}0`])}</dl>
          <p>Tip: up to you</p>
        </div>
        <div className="jv-bill-ask">
          {paying ? (
            <>
              <h2>Thank you! Here’s how.</h2>
              <img src={way.qr} alt={way.alt} />
              <p role="status">
                {said ||
                  (by === 'usdt'
                    ? `Send ${way.tips[pick] ?? 'any amount of'} USDT on the Ethereum (ERC-20) network.`
                    : onPhone()
                      ? `Save the QR code, pick it from the gallery in your UPI app, and ${type}.`
                      : `Scan with any UPI app and ${type}.`)}
              </p>
              <div className="jv-bill-do">
                {by === 'upi' && onPhone() && (
                  <button className="jv-reset jv-go" onClick={() => void saveQr().then(() => setSaid(`Saved to your gallery. In your UPI app, ${type}.`)).catch((e) => setSaid(errorText(e)))}>
                    Download QR
                  </button>
                )}
                <button className="jv-reset" onClick={() => void navigator.clipboard.writeText(way.id).then(() => setSaid(`Copied: ${way.id}`)).catch(() => setSaid(way.id))}>
                  Copy {way.idName}
                </button>
                <button className="jv-reset" onClick={() => (setPaying(false), setSaid(''))}>
                  Back
                </button>
              </div>
              <button className="jv-later" onClick={() => (setBy(by === 'upi' ? 'usdt' : 'upi'), setSaid(''))}>
                {way.other}
              </button>
            </>
          ) : (
            <>
              <h2>Your bill is zero. It always will be.</h2>
              <p>One person builds me. If this month was worth something to you, leave a tip.</p>
              <div className="jv-tips" role="group" aria-label="Tip">
                {way.tips.map((n, i) => (
                  <button key={n} aria-pressed={i === pick} onClick={() => setPick(i)}>
                    {way.sign}
                    {n}
                    <small>{FOR[i]}</small>
                  </button>
                ))}
                <button aria-pressed={pick === 3} onClick={() => setPick(3)}>
                  Any
                  <small>you choose</small>
                </button>
              </div>
              <div className="jv-bill-do">
                <button className="jv-tip-go" onClick={() => setPaying(true)}>
                  {tip ? `Tip ${tip}` : 'Tip any amount'}
                </button>
                <button className="jv-reset" onClick={onClose}>
                  Not this time
                </button>
              </div>
              <div className="jv-bill-free">{children}</div>
            </>
          )}
        </div>
      </section>
    </div>
  );
}
