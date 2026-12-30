# iPhone setup guide

Ultron as an app on your iPhone, installed with your own free Apple ID. No paid Apple account, no App Store.

**Set up:** [What you need](#what-you-need) · [1. Get the app file](#1-get-the-app-file) · [2. Install Sideloadly](#2-install-sideloadly-on-your-computer) · [3. Install Ultron](#3-install-ultron-on-the-iphone) · [4. Trust it](#4-trust-the-app-and-turn-on-developer-mode) · [5. Supporter key](#5-enter-your-supporter-key) · [6. Choose an AI](#6-choose-how-ultron-thinks)

**Keep it working:** [Every 7 days](#every-7-days-reinstall) · [Updates with one tap (SideStore)](#updates-with-one-tap-sidestore) · [AltStore instead](#altstore-instead-of-sideloadly)

**Know it:** [What works on iPhone](#what-works-on-iphone) · [Privacy](#what-leaves-your-iphone) · [Fix a problem](#fix-a-problem)

Only want to talk to your PC from the iPhone? The [phone web app](../user-guide/phone.md) needs no install at all.

## For AI helpers

This page is written so Claude Code, Codex, Antigravity or another AI agent can walk a person through it.

- Go one numbered step at a time. After each step, ask what the screen shows before moving on.
- Each step says what the person should see when it worked (**Check:**). If they see something else, go to [Fix a problem](#fix-a-problem).
- Never ask for their Apple ID password, two-factor codes or supporter key in the chat. They type those themselves, into Sideloadly or the app.
- Don't download or run anything on their computer for them except Sideloadly from its own site, and only with their OK.
- Lines marked `[screenshot: …]` show where a picture belongs. If none is there yet, describe the screen in words.

## What you need

- An iPhone with **iOS 17 or newer** (Settings > General > About > iOS Version).
- A Windows PC or a Mac, and the iPhone's cable.
- An Apple ID. Your normal one works. Many people make a second, free Apple ID just for sideloading, so their main account never goes into another app.
- A **supporter key**, until the iPhone app's public release. See [Early access for supporters](https://github.com/codeWithNitish01/OpenUltron#early-access-for-supporters). After the release, everyone gets it free.
- About 20 minutes the first time.

**How it works:** Apple lets anyone put an app they trust on their own iPhone, signed with their own free Apple ID. The catch: that signature lasts 7 days, so you reinstall once a week (2 minutes, nothing is lost).

## 1. Get the app file

1. Before the public release: open the download link that came with your supporter key.
   After the release: open the [releases page](https://github.com/codeWithNitish01/OpenUltron/releases) and find the newest **iPhone** release.
2. Download the file that ends in `.ipa` to your computer (not to the iPhone).

Download Ultron only from those two places.

**Check:** the `.ipa` file is in your computer's Downloads folder.

`[screenshot: the .ipa file in the Downloads folder]`

## 2. Install Sideloadly on your computer

Sideloadly signs the app with your Apple ID and puts it on the iPhone.

1. Open [sideloadly.io](https://sideloadly.io) and download it for Windows or macOS.
2. **Windows only:** Sideloadly needs Apple's iTunes and iCloud from Apple's own website, *not* the Microsoft Store versions. The Sideloadly page links to both. If you have the Microsoft Store versions, remove them first.
3. Install and open Sideloadly.

**Check:** Sideloadly's window shows an empty box for the app file, a box for your Apple ID, and a **Start** button.

`[screenshot: Sideloadly's main window]`

## 3. Install Ultron on the iPhone

1. Connect the iPhone to the computer with the cable. Unlock it. If it asks **Trust This Computer?**, tap **Trust** and enter your iPhone passcode.
2. In Sideloadly, the iPhone appears in the device list.
3. Drag the `.ipa` file onto Sideloadly's app box (the IPA icon).
4. Type your Apple ID email into the Apple account box.
5. Press **Start**. Type your Apple ID password when Sideloadly asks, and the code Apple sends to your devices.
6. Wait for **Done.** at the bottom of Sideloadly.

**Check:** an **Ultron** icon is on the iPhone's home screen.

`[screenshot: Sideloadly showing Done, and the Ultron icon on the home screen]`

## 4. Trust the app and turn on Developer Mode

The first time, iOS won't open an app signed by you until you say so.

1. On the iPhone: **Settings > General > VPN & Device Management**. Under **Developer App**, tap your Apple ID, then **Trust**, then **Trust** again.
2. **Settings > Privacy & Security > Developer Mode** (near the bottom). Switch it on. The iPhone restarts; after the restart, tap **Turn On** and enter your passcode.
   (No Developer Mode row? Try opening Ultron once: the row appears after that.)
3. Open **Ultron**.

**Check:** Ultron opens and shows its red core, or the **Early access** screen.

`[screenshot: Trust button in VPN & Device Management]`
`[screenshot: the Developer Mode switch]`

## 5. Enter your supporter key

Until the public release, Ultron for iPhone opens with an **Early access** screen.

1. Copy your supporter key (it starts with `PRO1.`) from the email you got.
2. In Ultron, tap the box, paste the key, and tap **Unlock**.

The key is checked on the iPhone itself: no account, no server. After the public release this screen goes away by itself.

**Check:** the screen closes and Ultron's setup starts.

`[screenshot: the Early access screen with a key pasted]`

## 6. Choose how Ultron thinks

The setup is the same as on Android, without the "On this phone" choice (iPhone can't run Gemma yet):

- **Link my PC:** on the PC, in the Ultron HUD, Settings > Phone > **Pair my phone**. On the iPhone, scan the code (or type the address and pairing key shown under it). Both need [Tailscale](https://tailscale.com/download) with the same account. Pairing only ever starts on the PC.
- **AI key:** tap a free service (OpenRouter, NVIDIA or Google), make a key in Safari, copy it, come back and tap **Paste my key**. iOS asks whether Ultron may paste: tap **Allow Paste**.

Paid AI (Claude, OpenAI) stays off until you switch it on and accept the cost warning.

**Check:** tap the core and say "what time is it?". Ultron answers out loud. The first time, iOS asks for the microphone and speech recognition: tap **Allow** for both.

`[screenshot: the setup screen with Link my PC and AI key]`

## Every 7 days: reinstall

Apps signed with a free Apple ID stop opening after 7 days. Ultron then shows nothing or closes at once. Nothing is lost:

1. Connect the iPhone, open Sideloadly, drag in the `.ipa` (the same one or a newer one), use **the same Apple ID**, press **Start**.

Your chats, settings, supporter key and AI keys stay. With a *different* Apple ID, iOS sees a different app: keys and chats start fresh.

A free Apple ID can have 3 sideloaded apps at a time.

## Updates with one tap (SideStore)

[SideStore](https://sidestore.io) signs apps on the iPhone itself. Once it is set up, new versions of Ultron come from our GitHub with one tap, and it renews the 7 days by itself. No computer after the setup.

1. Set up SideStore once, with your computer, by its official guide: [docs.sidestore.io](https://docs.sidestore.io). Sign in with the same Apple ID.
   **Check:** SideStore opens on the iPhone and shows **My Apps**.
2. In SideStore, open **Sources** > **+** and paste:
   `https://github.com/codeWithNitish01/OpenUltron/releases/download/ios-early/sidestore.json`
   **Check:** "Ultron (early access)" is in the list.
3. Open it and tap **Get** (or **Free**) next to Ultron. Delete the Ultron you put on with Sideloadly first, or the free Apple ID may run out of app slots.
   **Check:** Ultron is in **My Apps** with a date 7 days ahead.
4. Paste your supporter key again, as in [step 5](#5-enter-your-supporter-key).

When a new version is out, **My Apps** shows **Update** next to Ultron: tap it. Your chats and settings stay.

## AltStore instead of Sideloadly

[AltStore](https://altstore.io) can renew the app by itself over Wi-Fi, while your computer is on and running AltServer.

1. Install AltServer on your computer from altstore.io (on Windows it also needs iTunes and iCloud from Apple's website).
2. Use AltServer's menu to install AltStore on the iPhone, with your Apple ID.
3. Trust it as in [step 4](#4-trust-the-app-and-turn-on-developer-mode).
4. Copy the Ultron `.ipa` to the iPhone (AirDrop, Files, iCloud Drive), open AltStore > **My Apps** > **+**, and pick it.

AltStore adds your team's letters to the app's ID by itself, so "bundle ID not available" never comes up.

## What works on iPhone

Ultron on iPhone is the same HUD and brain as on Android. iOS is stricter about what one app may do to the phone, so some Android features don't exist here.

| | iPhone |
|---|---|
| Talk and type, linked to your PC or standalone | Yes |
| Free AI keys, Claude and OpenAI (off until you switch them on) | Yes |
| AI keys in the iOS Keychain, on this iPhone only, never in a backup | Yes |
| Camera: show Ultron something | Yes |
| Look things up without your PC: weather, news, search | Yes |
| Remember things, routines, morning brief | Yes |
| "Turn on the flashlight", "what's my battery", "call 98765 43210" (you press call) | Yes |
| "Open WhatsApp" | For common apps (WhatsApp, YouTube, Instagram, Spotify, Telegram, Gmail, Maps, Music and a few more). iOS keeps the list of installed apps private |
| "Set a timer for 10 minutes", "remind me to call Mom at 5 pm" | As a notification from Ultron, not in the Clock app |
| "Set an alarm for 7:30" | As a notification only. iOS lets no app set a Clock alarm; a Shortcuts automation can |
| Volume, pause, next song | No. iOS lets no app change the volume or press another app's play button. Use the side buttons or Control Center |
| Open Wi-Fi, Bluetooth or other Settings pages | No. iOS opens only Ultron's own settings page |
| Pilot (Ultron taps other apps for you) and Teach a task | No. iOS lets no app read or tap other apps' screens |
| Gemma on the phone (offline AI) | Not yet |
| Updates by itself | Not by itself: one tap in [SideStore](#updates-with-one-tap-sidestore), or reinstall the newer `.ipa` with Sideloadly |
| Save the UPI QR to Photos | Take a screenshot instead |

Some of the "No" rows can be done with Apple's own **Shortcuts** app (alarms, volume, Focus), outside Ultron. Ultron doesn't start Shortcuts for you yet.

## What leaves your iPhone

The same as on Android:

- Linked to your PC: what you say goes to your PC, over Tailscale, with the pairing key.
- Standalone: what you say goes only to the AI you chose. Searches go to DuckDuckGo, news to Google News, the weather city to Open-Meteo.
- What you say to the microphone is turned into text by Apple's speech recognizer, which may use Apple's servers.
- AI keys stay in the iPhone's Keychain, on this device only.
- The supporter key is checked on the iPhone. Nothing is sent anywhere.

## Fix a problem

- **"Bundle identifier is not available" in Sideloadly:** someone else's free account already uses Ultron's app ID. In Sideloadly, open **Advanced options**, tick **Change bundle ID** and leave the suggested one. Use the same choice every week, or iOS sees a new app.
- **"Your maximum App ID limit has been reached":** a free Apple ID may make 10 app IDs a week. Wait a few days, or remove another sideloaded app.
- **Sideloadly doesn't see the iPhone:** unlock it, tap **Trust** on it, try another cable or USB port. On Windows, reinstall iTunes from Apple's website.
- **"Untrusted Developer" when opening Ultron:** do [step 4](#4-trust-the-app-and-turn-on-developer-mode).
- **Ultron opened before, now closes at once:** the 7 days are over. [Reinstall](#every-7-days-reinstall).
- **"This iPhone is too old to check keys":** update to iOS 17 or newer.
- **"That key is not valid, or it has run out":** paste the whole key, starting with `PRO1.`. Still failing? Write to ultron.supporters@gmail.com.
- **Ultron doesn't hear you:** Settings > Ultron: switch on **Microphone** and **Speech Recognition**.
- **Timers and reminders never show up:** Settings > Ultron > **Notifications**: switch on **Allow Notifications**.

Anything else: [open an issue](https://github.com/codeWithNitish01/OpenUltron/issues/new) and say it's the iPhone app.
