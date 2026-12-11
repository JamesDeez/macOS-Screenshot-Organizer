# macOS Screenshot Organizer

A lightweight, zero-dependency macOS utility that automatically routes every macOS screenshot (`⌘⇧3`, `⌘⇧4`, `⌘⇧5`) into a dedicated **`Desktop/Screenshots`** folder (or any folder you choose) so your Desktop stays clean.

## Quick Start

```bash
git clone https://github.com/JamesDeez/macOS-Screenshot-Organizer.git
cd macOS-Screenshot-Organizer
chmod +x setup-screenshots.sh
./setup-screenshots.sh
```

From now on, every screenshot you take on macOS automatically lands in `~/Desktop/Screenshots` instead of cluttering your Desktop.

## Options

| Flag | Description |
|---|---|
| *(no flags)* | Creates `~/Desktop/Screenshots`, updates macOS `com.apple.screencapture`, and restarts `SystemUIServer` |
| `--move-existing` | Moves any existing `Screenshot *` files currently on `~/Desktop` into the Screenshots folder |
| `--dir <path>` | Use a custom folder (e.g. `~/Pictures/Screenshots`) |
| `--format <type>` | Change screenshot format (`png`, `jpg`, `webp`, `pdf`, `tiff`, `heic`) |
| `--no-shadow` / `--with-shadow` | Disable or re-enable macOS window drop shadows in screenshots |
| `--dry-run` | Preview what would change without modifying anything |
| `--status` | Print your current macOS screenshot settings |
| `--reset` | Restore default macOS screenshot behavior (`~/Desktop`) |

## Examples

**Route new screenshots & clean up existing Desktop screenshots:**
```bash
./setup-screenshots.sh --move-existing
```

**Preview changes first without touching anything:**
```bash
./setup-screenshots.sh --move-existing --dry-run
```

**Save PNG screenshots without window shadows to a custom folder:**
```bash
./setup-screenshots.sh --dir "$HOME/Pictures/Screenshots" --format png --no-shadow
```

**Check current settings or revert back to macOS defaults:**
```bash
./setup-screenshots.sh --status
./setup-screenshots.sh --reset
```

## How It Works

Uses macOS's built-in `defaults` system (`com.apple.screencapture location`) and reloads `SystemUIServer` — no background daemons, no third-party dependencies, and zero battery or memory overhead.

## License

Released under the [MIT License](LICENSE).
