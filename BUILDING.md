# Building from Source

This document explains how the mod is built and how to modify it.

---

## Overview

The Buckshot Roulette accessibility mod works by:
1. Extracting the embedded PCK file from the game executable
2. Modifying GDScript files to add TTS calls
3. Repacking the PCK into the executable
4. Creating a delta patch for distribution

---

## Tools Required

- **GodotPCKExplorer** - For extracting/repacking PCK files
- **xdelta3** - For creating delta patches
- Original **Buckshot Roulette** v2.2.0 hotfix 6 executable

Tools are located in:
- `tools/pckexplorer/GodotPCKExplorer.Console.exe`
- `delta_patcher/xdelta3-3.1.0-x86_64.exe`

---

## Project Structure

```
C:\BR-Accessibility-Mod\
├── full_extract/              # Extracted PCK contents with modifications
│   ├── scripts/               # Modified single-player scripts
│   └── multiplayer/scripts/   # Modified multiplayer scripts (incomplete)
├── split/                     # Original exe without embedded PCK
├── output/                    # Build outputs
│   ├── fresh.exe              # Newly built modded executable
│   └── WORKING_VERSION.exe    # Backup of last known working build
├── delta_patcher/             # Files for distribution
│   ├── accessibility.patch    # xdelta3 patch file
│   ├── Install-Accessibility.bat
│   ├── override.cfg
│   ├── README.txt
│   └── xdelta3-3.1.0-x86_64.exe
├── src/                       # Source-only versions (for repo)
└── tools/                     # Build tools
```

---

## Modified Scripts (22 files)

### Core Accessibility
- `scripts/AccessibilityManager.gd` - **NEW FILE** - Core TTS controller

### Single Player Scripts
- `scripts/GlobalVariables.gd` - Loads AccessibilityManager singleton
- `scripts/ShellSpawner.gd` - Announces shell counts
- `scripts/RoundManager.gd` - Announces turns and game over
- `scripts/ShotgunShooting.gd` - Announces shot results
- `scripts/ItemInteraction.gd` - Announces item usage
- `scripts/DealerIntelligence.gd` - Announces dealer actions
- `scripts/HandManager.gd` - Announces dealer item usage
- `scripts/DialogueManager.gd` - Reads dealer dialogue
- `scripts/InteractionManager.gd` - Announces hover and positions
- `scripts/ItemManager.gd` - Announces briefcase and placement
- `scripts/CrtManager.gd` - Terminal screen reading (F4)
- `scripts/SignatureManager.gd` - Keyboard accessible signature
- `scripts/IntroManager.gd` - Announces game locations
- `scripts/ButtonClass.gd` - Menu button TTS
- `scripts/ButtonClass_Main.gd` - Main menu button TTS
- `scripts/OptionsManager.gd` - Settings menu navigation
- `scripts/MenuManager.gd` - Menu screen transitions
- `scripts/BurnerPhone.gd` - Burner phone item specifics
- `scripts/MedicineManager.gd` - Medicine item specifics

### Multiplayer Scripts (partial)
- `multiplayer/global scripts/MP_RoundManager.gd` - Turn announcements
- `multiplayer/global scripts/MP_ButtonClassMain.gd` - Main menu & lobby button navigation
- `multiplayer/global scripts/MP_ButtonClass.gd` - In-round UI button navigation
- `multiplayer/global scripts/MP_ShellLoader.gd` - Shell count announcements
- `multiplayer/global scripts/MP_WinManager.gd` - Round winner announcements
- `multiplayer/user scripts/MP_ShotgunInteraction.gd` - Shooting & shot results
- `multiplayer/user scripts/MP_ItemInteraction.gd` - Item use announcements
- `multiplayer/user scripts/MP_ItemManager.gd` - Item grabbing phase announcement
- `multiplayer/user scripts/MP_DeathManager.gd` - Death announcements

Still not covered: match customization screens, detailed lobby/connection state changes (player joined/left, ready state).

---

## Build Process

### Step 1: Rebuild Executable from Modified Scripts

```powershell
# Remove old build
Remove-Item 'C:\BR-Accessibility-Mod\output\fresh.exe' -Force

# Copy split exe as base
Copy-Item 'C:\BR-Accessibility-Mod\split' 'C:\BR-Accessibility-Mod\output\fresh.exe'

# Pack modified scripts into exe
& 'C:\BR-Accessibility-Mod\tools\pckexplorer\GodotPCKExplorer.Console.exe' `
  -pe 'C:\BR-Accessibility-Mod\full_extract' `
      'C:\BR-Accessibility-Mod\output\fresh.exe' `
      '2.4.1.1'
```

**Parameters:**
- `-pe` = Pack and embed
- `2.4.1.1` = Godot PCK version for Godot 4.1.1

### Step 2: Test Installation

```powershell
# Install to game folder
Copy-Item 'C:\BR-Accessibility-Mod\output\fresh.exe' `
  'C:\Program Files (x86)\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows\Buckshot Roulette.exe' -Force

# Copy override.cfg
Copy-Item 'C:\BR-Accessibility-Mod\delta_patcher\override.cfg' `
  'C:\Program Files (x86)\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows\override.cfg' -Force
```

### Step 3: Create Delta Patch

```powershell
# Create patch from original to modded
& 'C:\BR-Accessibility-Mod\delta_patcher\xdelta3-3.1.0-x86_64.exe' `
  -e -s "path\to\original\Buckshot Roulette.exe" `
       "C:\BR-Accessibility-Mod\output\fresh.exe" `
       "C:\BR-Accessibility-Mod\delta_patcher\accessibility.patch"
```

### Step 4: Package Release

Zip contents of `delta_patcher/`:
- accessibility.patch
- Install-Accessibility.bat
- override.cfg
- README.txt
- xdelta3-3.1.0-x86_64.exe

---

## Key Files Explained

### override.cfg
```ini
[audio/general]
text_to_speech=true
```
Enables Godot's built-in TTS system.

### AccessibilityManager.gd
Core singleton that handles:
- `speak(text)` - Queue TTS messages
- `speak_instant(text)` - Interrupt and speak immediately
- Hotkey handlers (F1-F4)
- Announcement queue management

### Install-Accessibility.bat
Automated installer that:
1. Finds Steam game folder
2. Backs up original exe
3. Applies xdelta3 patch
4. Copies override.cfg
5. Validates installation

---

## Modifying the Mod

### Adding New Announcements

1. Find the relevant script in `full_extract/scripts/`
2. Add TTS call where needed:
   ```gdscript
   if AccessibilityManager:
       AccessibilityManager.speak("Your announcement here")
   ```
3. Rebuild exe using Step 1 commands
4. Test in game

### Creating New Features

See `AccessibilityManager.gd` for:
- Adding new hotkeys
- Modifying queue behavior
- Changing TTS settings

---

## Troubleshooting Builds

### "PCK version mismatch"
- Ensure you're using `2.4.1.1` for Godot 4.1.1
- Check game version is v2.2.0 hotfix 6

### "File not found" errors
- Verify paths in PowerShell commands
- Check that `full_extract/` has all original game files

### Restore Working Version
```powershell
Copy-Item 'C:\BR-Accessibility-Mod\output\WORKING_VERSION.exe' `
  'C:\Program Files (x86)\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows\Buckshot Roulette.exe' -Force
```

---

## Technical Notes

### Why Delta Patching?
- Game exe is ~796 MB (57 MB exe + 738 MB embedded PCK)
- Cannot distribute full modified exe (copyright)
- Delta patch is only ~262 MB and contains only differences
- Legally safer than distributing modified game files

### Why Not Loose PCK?
- Godot prefers embedded PCK for single-file distribution
- Game expects embedded PCK structure
- Cleaner for users (single exe)

### Multiplayer Issues
- Multiplayer scripts use different structure
- Network sync makes TTS timing complex
- Not implemented in early access version

---

## Game Information

- **Game:** Buckshot Roulette v2.2.0 hotfix 6
- **Engine:** Godot 4.1.1
- **PCK Version:** 2.4.1.1
- **Developer:** Mike Klubnika
- **Platform:** Windows (Steam)

---

## License & Legal

This documentation is for educational purposes. The mod does not redistribute any copyrighted game code or assets. Users must own a legitimate copy of Buckshot Roulette.

Building this mod requires access to the original game executable, which is only provided with purchase of the game.

---

**Questions?** Open an issue on GitHub.
