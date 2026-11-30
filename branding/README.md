# Smart-Phoenix visual refresh

This archive contains a visual-only redesign of the settings web panel and a unified brand icon.

## Changed
- `agent/SmartPhoenix.Agent/settings.html`: added the Aurora UI visual layer at the end of the existing stylesheet.
  Existing HTML structure, IDs, JavaScript, API calls, localization hooks and event handlers were not rewritten.
- `agent/SmartPhoenix.Agent/smart-phoenix.ico`: new multi-resolution icon used by the website favicon, Windows executable and tray.
- `android/app/src/main/res/drawable-nodpi/ic_launcher_fg.png`: new Android adaptive-icon foreground.
- `branding/smart-phoenix-logo.png`: high-resolution master logo.
- `branding/backup-before-redesign/`: original Android foreground vector and original Windows/site icon backup.

## Design
Dark navy glass-like panels, cyan/turquoise and violet accents, improved focus states, animated hover/press feedback, and responsive styling while retaining the existing layout.

## Rollback
Restore `settings.html` from the original project archive, restore `smart-phoenix.ico` from your original archive, and move `branding/backup-before-redesign/ic_launcher_fg.original.xml` back to `android/app/src/main/res/drawable/ic_launcher_fg.xml` (then remove `drawable-nodpi/ic_launcher_fg.png`).
