#!/usr/bin/env bash
set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENDOR_DIR="$KIT_DIR/vendor"

ok()   { printf '  \033[1;32m✓\033[0m %s\n' "$*"; }
warn() { printf '  \033[1;33m!\033[0m %s\n' "$*"; }
miss() { printf '  \033[1;31m✗\033[0m %s\n' "$*"; }

echo "=== Creative 3D & AI Dev Kit Doctor ==="
echo ""
echo "Runtimes:"
for tool in git node npm python3 uv uvx blender ffmpeg; do
  if command -v "$tool" >/dev/null 2>&1; then
    case "$tool" in
      git)     ok "$tool ($(git --version))" ;;
      node)
        NV="$(node -v)"
        NM="$(echo "$NV" | sed 's/^v//' | cut -d. -f1)"
        if [[ "$NM" == "24" ]]; then
          ok "$tool ($NV)"
        else
          warn "$tool ($NV — note: gods-eye-view specifies Node >=24.14.0 <25)"
        fi
        ;;
      npm)     ok "$tool ($(npm -v))" ;;
      python3) ok "$tool ($(python3 --version 2>&1))" ;;
      uv)      ok "$tool ($(uv --version))" ;;
      *)       ok "$tool ($(command -v "$tool"))" ;;
    esac
  else
    if [[ "$tool" == "blender" || "$tool" == "ffmpeg" ]]; then
      warn "$tool (optional — needed for mcp-for-blender addon / GNM rendering)"
    else
      miss "$tool (not found)"
    fi
  fi
done

echo ""
echo "CLI Tools:"
if command -v mcp-for-blender >/dev/null 2>&1; then
  ok "mcp-for-blender ($(command -v mcp-for-blender))"
elif [[ -x "$HOME/.local/bin/mcp-for-blender" ]]; then
  ok "mcp-for-blender ($HOME/.local/bin/mcp-for-blender — add ~/.local/bin to PATH)"
else
  warn "mcp-for-blender CLI not found (run: uv tool install mcp-for-blender)"
fi

echo ""
echo "Unified npm packages ($KIT_DIR/node_modules):"
for pkg in three 00gamedevs-vfx motion lucide-react; do
  if [[ -d "$KIT_DIR/node_modules/$pkg" ]]; then
    ok "$pkg"
  else
    miss "$pkg (run: npm install)"
  fi
done

echo ""
echo "Cloned upstream repositories ($VENDOR_DIR):"
for repo in mcp-for-blender awesome-opus-5-6-videos 00GameDevs-VFX-Library motion-primitives gods-eye-view react-bits GNM three.js; do
  if [[ -d "$VENDOR_DIR/$repo/.git" ]]; then
    COMMIT="$(git -C "$VENDOR_DIR/$repo" rev-parse --short HEAD 2>/dev/null || echo 'unknown')"
    ok "$repo ($COMMIT)"
  else
    warn "$repo (not cloned)"
  fi
done

echo ""
echo "External registry note:"
ok "AI SDK Agents (aisdkagents.com) — see docs/ai-sdk-agents.md for free vs Pro/Premium install flow"
