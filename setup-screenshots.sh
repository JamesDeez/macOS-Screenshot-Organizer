#!/usr/bin/env bash
set -euo pipefail

# macOS Screenshot Organizer
# Configures macOS to automatically save all screenshots into ~/Desktop/Screenshots
# (or any custom folder), with optional migration of existing Desktop screenshots and easy reset.

TARGET_DIR="$HOME/Desktop/Screenshots"
MOVE_EXISTING=false
DRY_RUN=false
SHOW_STATUS=false
RESET_DEFAULT=false
IMAGE_FORMAT=""
SHADOW_MODE=""

print_help() {
    cat << 'EOF'
macOS Screenshot Organizer

Usage:
  ./setup-screenshots.sh [options]

Options:
  --dir <path>         Save screenshots to a custom directory (default: ~/Desktop/Screenshots)
  --move-existing      Move existing "Screenshot *" files from ~/Desktop into the target folder
  --dry-run            Preview changes without modifying settings or moving files
  --format <type>      Set screenshot format: png, jpg, webp, pdf, tiff, or heic
  --no-shadow          Disable window drop shadows on window screenshots
  --with-shadow        Re-enable window drop shadows on window screenshots
  --status             Show current macOS screenshot configuration
  --reset              Restore default macOS screenshot location (~/Desktop)
  -h, --help           Show this help message

Examples:
  ./setup-screenshots.sh
  ./setup-screenshots.sh --move-existing
  ./setup-screenshots.sh --dir "$HOME/Pictures/Screenshots" --format png --no-shadow
  ./setup-screenshots.sh --reset
EOF
}

show_status() {
    local current_loc current_fmt current_shadow
    current_loc="$(defaults read com.apple.screencapture location 2>/dev/null || echo "$HOME/Desktop (macOS default)")"
    current_fmt="$(defaults read com.apple.screencapture type 2>/dev/null || echo "png (default)")"
    current_shadow="$(defaults read com.apple.screencapture disable-shadow 2>/dev/null || echo "false (default)")"

    echo "Current macOS Screenshot Settings:"
    echo "  Location:       $current_loc"
    echo "  Format:         $current_fmt"
    echo "  Disable Shadow: $current_shadow"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dir)
            [[ $# -lt 2 ]] && { echo "Error: --dir requires a folder path." >&2; exit 1; }
            TARGET_DIR="$2"
            shift 2
            ;;
        --move-existing)
            MOVE_EXISTING=true
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --format)
            [[ $# -lt 2 ]] && { echo "Error: --format requires a type (png, jpg, webp, pdf, tiff, heic)." >&2; exit 1; }
            IMAGE_FORMAT="$(echo "$2" | tr '[:upper:]' '[:lower:]')"
            case "$IMAGE_FORMAT" in
                png|jpg|jpeg|webp|pdf|tiff|heic) ;;
                *) echo "Error: unsupported format '$IMAGE_FORMAT'." >&2; exit 1 ;;
            esac
            shift 2
            ;;
        --no-shadow)
            SHADOW_MODE="disable"
            shift
            ;;
        --with-shadow)
            SHADOW_MODE="enable"
            shift
            ;;
        --status)
            SHOW_STATUS=true
            shift
            ;;
        --reset)
            RESET_DEFAULT=true
            shift
            ;;
        -h|--help)
            print_help
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Run './setup-screenshots.sh --help' for usage." >&2
            exit 1
            ;;
    esac
done

if [[ "$SHOW_STATUS" == true ]]; then
    show_status
    exit 0
fi

if [[ "$RESET_DEFAULT" == true ]]; then
    if [[ "$DRY_RUN" == true ]]; then
        echo "[dry-run] Would reset com.apple.screencapture location to default (~/Desktop) and restart SystemUIServer."
        exit 0
    fi
    defaults delete com.apple.screencapture location 2>/dev/null || true
    defaults delete com.apple.screencapture disable-shadow 2>/dev/null || true
    defaults delete com.apple.screencapture type 2>/dev/null || true
    killall SystemUIServer 2>/dev/null || true
    echo "Reset macOS screenshot settings back to defaults (~/Desktop)."
    exit 0
fi

# Expand leading ~ if passed manually
TARGET_DIR="${TARGET_DIR/#\~/$HOME}"

if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] Would create directory: $TARGET_DIR"
    echo "[dry-run] Would set com.apple.screencapture location -> $TARGET_DIR"
    [[ -n "$IMAGE_FORMAT" ]] && echo "[dry-run] Would set screenshot format -> $IMAGE_FORMAT"
    [[ "$SHADOW_MODE" == "disable" ]] && echo "[dry-run] Would disable window drop shadows"
    [[ "$SHADOW_MODE" == "enable" ]] && echo "[dry-run] Would enable window drop shadows"
else
    mkdir -p "$TARGET_DIR"
    defaults write com.apple.screencapture location "$TARGET_DIR"

    if [[ -n "$IMAGE_FORMAT" ]]; then
        defaults write com.apple.screencapture type "$IMAGE_FORMAT"
    fi
    if [[ "$SHADOW_MODE" == "disable" ]]; then
        defaults write com.apple.screencapture disable-shadow -bool true
    elif [[ "$SHADOW_MODE" == "enable" ]]; then
        defaults write com.apple.screencapture disable-shadow -bool false
    fi

    killall SystemUIServer 2>/dev/null || true
    echo "macOS screenshots will now automatically save to:"
    echo "  $TARGET_DIR"
fi

if [[ "$MOVE_EXISTING" == true ]]; then
    shopt -s nullglob
    moved=0
    for f in "$HOME/Desktop/Screenshot "*.png "$HOME/Desktop/Screenshot "*.jpg "$HOME/Desktop/Screenshot "*.jpeg "$HOME/Desktop/Screen Shot "*.png; do
        [[ -f "$f" ]] || continue
        base="$(basename "$f")"
        dest="$TARGET_DIR/$base"
        if [[ "$DRY_RUN" == true ]]; then
            echo "[dry-run] Would move: $f -> $dest"
        else
            mv -n "$f" "$dest"
        fi
        moved=$((moved + 1))
    done
    shopt -u nullglob
    echo "Matched $moved existing Desktop screenshot(s)."
fi
