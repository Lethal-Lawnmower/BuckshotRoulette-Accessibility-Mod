# Modified Source Scripts

This folder contains the 22 modified GDScript files that add TTS accessibility to Buckshot Roulette.

## Structure

- `scripts/` - Single-player mode scripts (20 files)
- `multiplayer/scripts/` - Multiplayer mode scripts (9 files, partial coverage - see BUILDING.md)

## Usage

These are the modified versions of the original game scripts. To use them:

1. Extract the PCK from the original game executable
2. Replace the corresponding scripts in the extracted PCK
3. Repack the PCK into the executable
4. Add `override.cfg` to enable TTS

See **[BUILDING.md](../BUILDING.md)** for full build instructions.

## Core File

**AccessibilityManager.gd** - The main accessibility controller (new file, not in original game)

This singleton handles:
- TTS queue management
- Hotkey handlers (F1-F4)
- Announcement formatting
- Interrupt/instant speech

## Integration

All other scripts are modified versions of original game files with TTS calls added:

```gdscript
if AccessibilityManager:
    AccessibilityManager.speak("Announcement text")
```

## License

These modifications are provided for accessibility purposes. The original game scripts are proprietary to Mike Klubnika. Only the modifications/additions are documented here.
