// Prints the SideStore / AltStore source for the iPhone app: node sidestore-source.mjs Ultron.ipa <build>
// SideStore reads it from the ios-early pre-release and offers the .ipa next to it as an update.
import { readFileSync, statSync } from 'node:fs';

const [ipa, build] = process.argv.slice(2);
if (!ipa || !/^\d+$/.test(build ?? '')) throw new Error('usage: node sidestore-source.mjs Ultron.ipa <build number>');
const conf = JSON.parse(readFileSync(new URL('./src-tauri/tauri.conf.json', import.meta.url), 'utf8'));
const repo = 'https://github.com/codeWithNitish01/OpenUltron';
const release = `${repo}/releases/download/ios-early`;

console.log(JSON.stringify({
  name: 'Ultron (early access)',
  identifier: 'com.ultron.phone.source',
  sourceURL: `${release}/sidestore.json`,
  website: repo,
  apps: [{
    name: conf.productName,
    bundleIdentifier: conf.identifier,
    developerName: 'OpenUltron',
    localizedDescription: 'Your voice assistant, linked to Ultron on your PC or on its own. Opens with a supporter key until the public release.',
    iconURL: `https://raw.githubusercontent.com/codeWithNitish01/OpenUltron/feat/ios/android/src-tauri/icons/icon.png`,
    versions: [{
      version: conf.version,
      buildVersion: build,
      date: new Date().toISOString(),
      downloadURL: `${release}/Ultron.ipa`,
      size: statSync(ipa).size,
      minOSVersion: conf.bundle?.iOS?.minimumSystemVersion ?? '17.0',
    }],
  }],
}, null, 2));
