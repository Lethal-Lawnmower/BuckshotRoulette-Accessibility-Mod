# Buckshot Roulette Accessibility Mod

Screen reader/TTS accessibility mod for **Buckshot Roulette** by Mike Klubnika.

This mod adds Text-to-Speech support using Godot 4's built-in `DisplayServer.tts_speak()` to make the game accessible for visually impaired players.

---

## ⚠️ Early Access

**This is an early access release.** The mod is functional but not complete.

If you're unsure, **wait for a stable release** before purchasing the game.

---

## 📦 Download

**[Latest Release](https://github.com/Lethal-Lawnmower/BuckshotRoulette-Accessibility-Mod/releases)**

Download `BuckshotRoulette-Accessibility-Mod.zip` from the releases page.

---

## ✨ Features

### Working
- ✅ Shell loading announcements ("5 shells. 2 live, 3 blank")
- ✅ Turn changes ("Your turn" / "Dealer's turn")
- ✅ Shot results with health ("Bang! You took damage. 2 health remaining")
- ✅ All 9 items announced when used
- ✅ Dealer dialogue read aloud
- ✅ Item positions on table (Left/Right slot 1-4)
- ✅ Slot availability during item placement ("Left slot 1 empty" / "Right slot 2 occupied by Beer")
- ✅ Dealer healing announced (cigarettes & medicine)
- ✅ Menu navigation
- ✅ Signature keyboard accessible
- ✅ F1-F4 hotkeys (status, repeat, toggle, terminal stats)

### Known Issues
- ⚠️ Multiplayer accessibility is partial: menu/lobby navigation, turn announcements, shooting, item use, shell loading, item grabbing, death, and round wins are announced. Some multiplayer-only screens (match customization, in-depth lobby state changes) are still silent.
- ❌ Options menu requires manual navigation (press Enter twice to access settings)

---

## 📋 Requirements

- **Buckshot Roulette** v2.2.0 hotfix 6 (Steam version)
- Windows 10 or later
- Game must be unmodified (verify files through Steam if needed)

---

## 🔧 Installation

1. **Download** `BuckshotRoulette-Accessibility-Mod.zip` from releases
2. **Extract** all files to a folder
3. **Double-click** `Install-Accessibility.bat`
4. **Wait** for patching to complete
5. **Launch** the game normally through Steam

You should hear "Accessibility enabled" after the game starts.

### Keyboard Shortcuts
- **F1** - Announce current status (health, shells)
- **F2** - Repeat last announcement
- **F3** - Toggle accessibility on/off
- **F4** - Read terminal stats (in CRT screen)

---

## 🗑️ Uninstalling

**Option 1: Manual**
1. Go to your Buckshot Roulette game folder
2. Delete `Buckshot Roulette.exe`
3. Rename `Buckshot Roulette_BACKUP.exe` to `Buckshot Roulette.exe`
4. Delete `override.cfg`

**Option 2: Steam**
- Right-click game in Steam → Properties → Installed Files → Verify integrity

---

## 🔍 How It Works

This mod uses **delta patching** to distribute only the differences between the original and modded game executable.

1. Original game has an embedded PCK file (Godot package)
2. PCK is extracted, GDScript files are modified to add TTS calls
3. Modified PCK is repacked into the executable
4. Delta patch distributes only the changes (not the full game)

**What's distributed:**
- `accessibility.patch` - xdelta3 patch file (~262 MB)
- `Install-Accessibility.bat` - Automatic installer script
- `override.cfg` - Enables TTS in Godot engine
- `xdelta3-3.1.0-x86_64.exe` - Patching tool
- `README.txt` - User instructions

**What's in this repo:**
- Modified GDScript source files (`/src/`)
- Build instructions (`BUILDING.md`)
- Release files (`/delta_patcher/`)

---

## 🛠️ Building from Source

See **[BUILDING.md](BUILDING.md)** for developer instructions.

**Modified Scripts:** 22 files (see BUILDING.md for full list)

---

## 🐛 Troubleshooting

### "Patch failed" error
- Verify game files through Steam
- Make sure game version is v2.2.0 hotfix 6
- Run as administrator if needed

### No speech heard
- Check Windows TTS settings (Settings → Accessibility → Narrator)
- Make sure `override.cfg` is in game folder
- Try pressing F3 to toggle accessibility

---

## 📜 Credits

- **Mod Author:** lethal_lawnmower
- **AI Assistance:** Claude (Anthropic)
- **Original Game:** Buckshot Roulette by Mike Klubnika
- **Tools Used:**
  - GodotPCKExplorer
  - xdelta3
  - Godot 4.1.1

---

## ⚖️ Legal

This mod is provided as-is for accessibility purposes. It does not contain any original game assets or executable code from Buckshot Roulette. Users must own a legitimate copy of the game.

**Not affiliated with or endorsed by Mike Klubnika.**

---

## 📞 Support

- **Issues:** [GitHub Issues](https://github.com/Lethal-Lawnmower/BuckshotRoulette-Accessibility-Mod/issues)
- **Discussions:** Use GitHub Discussions for questions

---

**Last Updated:** February 10, 2026
