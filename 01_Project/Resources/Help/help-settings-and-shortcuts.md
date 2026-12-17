# Settings and Shortcuts

Open Settings from the right-click menu (**Settings…**), or press **Command-Comma** while the panel is showing. Command-Comma means Command plus the key that types a comma on your keyboard layout, for example on French AZERTY too. It only works while the panel is visible, so other apps keep their own Command-Comma. Press Escape or Command-W to close the window. Changes apply immediately.

## Providers

The first section has one checkbox per provider: **Codex**, **Claude Code** and **Mistral Vibe**. All three are on by default, and your choice is remembered across restarts.

- Turning a provider off hides its section and stops the HUD from reading that provider's data.
- Turning Claude Code off also cancels a refresh in progress and clears the saved display. Usage history and independent capture scripts are unaffected. See Claude Code for instructions on removing optional capture.
- Its right-click items are hidden too: **Show 5-hour limit** while Codex is off, and **Set Vibe Monthly Budget…** while Mistral Vibe is off.
- With all three off, the panel shows "All providers are off. Turn them on in Settings."
- Turning a provider back on while the panel is showing brings its section back and refreshes it.

## Startup

**Launch at login** opens the app when you log in. The text below it shows the real state, including changes you make in System Settings, General, Login Items.

- The option works only when the app is in an Applications folder (`/Applications` or `$HOME/Applications`). Elsewhere, such as Downloads or a disk image, it is disabled with an explanation.
- If macOS needs your approval, the window shows **Open Login Items…**. Use it to approve the app in System Settings.

## Shortcut

The field under **Show or hide the panel** sets the global shortcut. Click the field and press the new combination.

- It must include Command or Control.
- Command-Comma is reserved for Settings.
- Common macOS shortcuts such as Command-C or Command-Space are refused ("That shortcut is used by macOS and other apps."). The check follows your keyboard layout: on German QWERTZ, Command plus the key labelled Z is refused and Command plus the key labelled Y is accepted.
- The extra key next to Left Shift on ISO keyboards (`<` on many European layouts) can be used, for example with Control-Command.
- A combination another app already uses is refused ("Already in use by another app."). Your previous shortcut keeps working.
- **Reset to Default** restores Control-Option-Command-L.

Shortcut names follow your keyboard layout, so the key is named by the letter printed on your keycap. Your shortcut is remembered across restarts.

## Updates

- **Check for updates automatically** is on by default. The app then checks for a new version once a day. Untick it to stop the daily check; your choice is remembered.
- **Check for Updates…** checks right away. The same item is in the right-click menu, after **Settings…**.
- The line below says when the last check ran, for example "Last checked 12 Nov 2026 at 14:02", or "Never checked".

When a new version is available, an alert shows its release notes. Nothing is installed until you choose **Install Update**. The app then downloads the update from GitHub, checks its signature, replaces itself and relaunches. If no newer version exists, the alert says you are up to date.

## About

Shows the app name, version and build number.
