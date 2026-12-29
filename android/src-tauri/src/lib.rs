//! Open Ultron for Android and iPhone. The HUD (frontend/) does the work; this shell adds
//! the phone's own speech recognizer and voice (VoicePlugin.kt), since Android's
//! WebView has no Web Speech API. On iOS, voice, brain and commands are Swift
//! (ios/Sources/UltronPlugins.swift); Pilot and updates are Android only.

use tauri::plugin::{Builder, TauriPlugin};
use tauri::Runtime;

#[cfg(target_os = "ios")]
tauri::ios_plugin_binding!(init_plugin_ultronvoice);
#[cfg(target_os = "ios")]
tauri::ios_plugin_binding!(init_plugin_ultronbrain);
#[cfg(target_os = "ios")]
tauri::ios_plugin_binding!(init_plugin_ultroncommand);

fn voice<R: Runtime>() -> TauriPlugin<R> {
    Builder::new("ultronvoice")
        .setup(|_app, _api| {
            #[cfg(target_os = "android")]
            _api.register_android_plugin("com.ultron.phone", "VoicePlugin")?;
            #[cfg(target_os = "ios")]
            _api.register_ios_plugin(init_plugin_ultronvoice)?;
            Ok(())
        })
        .build()
}

/// The phone's own brain: Gemma on the phone, and AI services a web page can't call.
fn brain<R: Runtime>() -> TauriPlugin<R> {
    Builder::new("ultronbrain")
        .setup(|_app, _api| {
            #[cfg(target_os = "android")]
            _api.register_android_plugin("com.ultron.phone", "BrainPlugin")?;
            #[cfg(target_os = "ios")]
            _api.register_ios_plugin(init_plugin_ultronbrain)?;
            Ok(())
        })
        .build()
}

/// Pilot: does things in other apps for you, once Android's Accessibility switch is on.
fn pilot<R: Runtime>() -> TauriPlugin<R> {
    Builder::new("ultronpilot")
        .setup(|_app, _api| {
            #[cfg(target_os = "android")]
            _api.register_android_plugin("com.ultron.phone", "PilotPlugin")?;
            Ok(())
        })
        .build()
}

/// Instant commands that need no AI: open an app, alarms, timers, music, volume, flashlight.
fn command<R: Runtime>() -> TauriPlugin<R> {
    Builder::new("ultroncommand")
        .setup(|_app, _api| {
            #[cfg(target_os = "android")]
            _api.register_android_plugin("com.ultron.phone", "CommandPlugin")?;
            #[cfg(target_os = "ios")]
            _api.register_ios_plugin(init_plugin_ultroncommand)?;
            Ok(())
        })
        .build()
}

/// Ultron's own updates: download a new version from this project's releases, open Android's installer.
fn update<R: Runtime>() -> TauriPlugin<R> {
    Builder::new("ultronupdate")
        .setup(|_app, _api| {
            #[cfg(target_os = "android")]
            _api.register_android_plugin("com.ultron.phone", "UpdatePlugin")?;
            Ok(())
        })
        .build()
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(voice())
        .plugin(brain())
        .plugin(pilot())
        .plugin(command())
        .plugin(update())
        .run(tauri::generate_context!())
        .expect("error while running Ultron");
}
