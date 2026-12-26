#!/usr/bin/env bash
set -euo pipefail

# Creative 3D & AI Dev Kit — One-command installer (macOS / Linux)
# Usage:
#   ./install.sh [options]
#   curl -fsSL https://raw.githubusercontent.com/syubbb/creative-3d-ai-kit/main/install.sh | bash
#
# Options:
#   --profile <minimal|default|full>   Install profile (default: default)
#   --dir <path>                       Target directory when bootstrapping via curl (default: ./creative-3d-ai-kit)
#   --update                           Pull latest commits for already-cloned repos
#   --skip-deps                        Only clone repos; skip npm/uv/pip installation
#   --with-threejs-source              Force shallow clone of mrdoob/three.js (~1.7GB)
#   --with-gnm-all                     Install google/GNM with heavy ML extras (.[all])
#   --dry-run                          Print actions without executing them
#   -h, --help                         Show this help message

PROFILE="default"
TARGET_DIR=""
DO_UPDATE=false
SKIP_DEPS=false
WITH_THREEJS_SOURCE=false
WITH_GNM_ALL=false
DRY_RUN=false

KIT_REPO="https://github.com/syubbb/creative-3d-ai-kit.git"

log()  { printf '\033[1;36m[kit]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ ok]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31m[err]\033[0m %s\n' "$*" >&2; }

run() {
  if $DRY_RUN; then
    printf '  [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

usage() {
  sed -n '4,16p' "$0" | sed 's/^# \?//'
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile)
      PROFILE="${2:-}"
      shift 2
      ;;
    --dir)
      TARGET_DIR="${2:-}"
      shift 2
      ;;
    --update)
      DO_UPDATE=true
      shift
      ;;
    --skip-deps)
      SKIP_DEPS=true
      shift
      ;;
    --with-threejs-source)
      WITH_THREEJS_SOURCE=true
      shift
      ;;
    --with-gnm-all)
      WITH_GNM_ALL=true
      shift
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      err "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

case "$PROFILE" in
  minimal|default|full) ;;
  *)
    err "Invalid profile '$PROFILE'. Use minimal, default, or full."
    exit 1
    ;;
esac

if [[ "$PROFILE" == "full" ]]; then
  WITH_THREEJS_SOURCE=true
fi

if ! command -v git >/dev/null 2>&1; then
  err "git is required. Please install git first."
  exit 1
fi

# Detect whether we are running inside a checkout or via curl | bash
SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/manifest.json" ]]; then
  KIT_DIR="$SCRIPT_DIR"
else
  KIT_DIR="${TARGET_DIR:-$(pwd)/creative-3d-ai-kit}"
  if [[ -d "$KIT_DIR/.git" ]]; then
    log "Using existing kit repo at $KIT_DIR"
    if $DO_UPDATE; then
      run git -C "$KIT_DIR" pull --ff-only
    fi
  else
    log "Bootstrapping kit repository into $KIT_DIR ..."
    run git clone --depth 1 "$KIT_REPO" "$KIT_DIR"
  fi
fi

VENDOR_DIR="$KIT_DIR/vendor"
run mkdir -p "$VENDOR_DIR"

log "Installing profile: $PROFILE (dry-run=$DRY_RUN)"
log "Kit directory: $KIT_DIR"

clone_or_update() {
  local name="$1"
  local url="$2"
  local branch="$3"
  local dest="$VENDOR_DIR/$name"

  if [[ -d "$dest/.git" ]]; then
    if $DO_UPDATE; then
      log "Updating $name ($branch)..."
      run git -C "$dest" fetch --depth 1 origin "$branch"
      run git -C "$dest" checkout "$branch"
      run git -C "$dest" merge --ff-only "origin/$branch" || warn "Could not fast-forward $name"
    else
      ok "$name already cloned at vendor/$name (pass --update to refresh)"
    fi
  else
    log "Cloning $name ($branch, --depth 1)..."
    run git clone --depth 1 --branch "$branch" "$url" "$dest"
  fi
}

# 1. Always included in minimal / default / full
clone_or_update "mcp-for-blender"         "https://github.com/ahujasid/mcp-for-blender.git"         "main"
clone_or_update "awesome-opus-5-6-videos" "https://github.com/BeatAPI/awesome-opus-5-6-videos.git"  "main"
clone_or_update "00GameDevs-VFX-Library"  "https://github.com/00vchannel/00GameDevs-VFX-Library.git" "main"
clone_or_update "motion-primitives"       "https://github.com/ibelick/motion-primitives.git"        "main"

# 2. Included in default / full
if [[ "$PROFILE" == "default" || "$PROFILE" == "full" ]]; then
  clone_or_update "gods-eye-view" "https://github.com/bilawalsidhu/gods-eye-view.git" "main"
  clone_or_update "react-bits"    "https://github.com/DavidHDev/react-bits.git"       "main"
  clone_or_update "GNM"           "https://github.com/google/GNM.git"                 "main"
fi

# 3. Full Three.js source (~1.7GB) only in full profile or when explicitly requested
if $WITH_THREEJS_SOURCE; then
  clone_or_update "three.js" "https://github.com/mrdoob/three.js.git" "dev"
else
  log "Skipping ~1.7GB mrdoob/three.js source clone (installed via npm instead; pass --with-threejs-source to clone)."
fi

# 4. Install dependencies
if $SKIP_DEPS; then
  log "Skipping dependency installation (--skip-deps)."
else
  # Unified JS deps (three, 00gamedevs-vfx, motion, lucide-react)
  if command -v npm >/dev/null 2>&1; then
    log "Installing unified npm packages (three, 00gamedevs-vfx, motion, lucide-react)..."
    run npm --prefix "$KIT_DIR" install --no-audit --no-fund
  else
    warn "npm not found; skipping npm dependencies."
  fi

  # mcp-for-blender CLI via uv
  if command -v uv >/dev/null 2>&1; then
    log "Installing mcp-for-blender CLI via uv..."
    if $DO_UPDATE; then
      run uv tool upgrade mcp-for-blender || run uv tool install mcp-for-blender
    else
      run uv tool install --force mcp-for-blender || warn "uv tool install mcp-for-blender failed"
    fi
  else
    warn "uv not found; install uv (https://docs.astral.sh/uv/) or run: curl -LsSf https://www.mcp-for-blender.com/install.sh | sh"
  fi

  # gods-eye-view deps (warn if Node version != 24)
  if [[ -d "$VENDOR_DIR/gods-eye-view" ]] && command -v npm >/dev/null 2>&1; then
    NODE_MAJOR="$(node -v | sed 's/^v//' | cut -d. -f1)"
    if [[ "$NODE_MAJOR" != "24" ]]; then
      warn "gods-eye-view expects Node >=24.14.0 <25 (detected $(node -v)). Skipping auto npm install inside vendor/gods-eye-view."
      warn "Switch to Node 24 (e.g. nvm install 24 && nvm use 24) and run: npm --prefix \"$VENDOR_DIR/gods-eye-view\" install"
    else
      log "Installing gods-eye-view npm dependencies..."
      run npm --prefix "$VENDOR_DIR/gods-eye-view" install --no-audit --no-fund
    fi
  fi

  # google/GNM venv (only when requested or in full profile)
  if [[ -d "$VENDOR_DIR/GNM" ]] && { [[ "$PROFILE" == "full" ]] || $WITH_GNM_ALL; }; then
    if command -v uv >/dev/null 2>&1; then
      GNM_VENV="$KIT_DIR/.venv/gnm"
      log "Setting up Python venv for google/GNM at $GNM_VENV ..."
      run mkdir -p "$KIT_DIR/.venv"
      run uv venv --python 3.12 "$GNM_VENV"
      if $WITH_GNM_ALL; then
        log "Installing google/GNM with .[all] extras (JAX, PyTorch, TensorFlow, Mitsuba)..."
        run uv pip install --python "$GNM_VENV/bin/python" -e "$VENDOR_DIR/GNM[all]"
      else
        log "Installing google/GNM base editable package (pass --with-gnm-all for JAX/PyTorch/Mitsuba)..."
        run uv pip install --python "$GNM_VENV/bin/python" -e "$VENDOR_DIR/GNM"
      fi
    elif command -v python3 >/dev/null 2>&1; then
      GNM_VENV="$KIT_DIR/.venv/gnm"
      log "Setting up Python venv for google/GNM via python3 -m venv ..."
      run python3 -m venv "$GNM_VENV"
      if $WITH_GNM_ALL; then
        run "$GNM_VENV/bin/pip" install -e "$VENDOR_DIR/GNM[all]"
      else
        run "$GNM_VENV/bin/pip" install -e "$VENDOR_DIR/GNM"
      fi
    else
      warn "Python >=3.12 / uv not found; skipping google/GNM venv setup."
    fi
  elif [[ -d "$VENDOR_DIR/GNM" ]]; then
    log "google/GNM cloned at vendor/GNM. To install its Python packages, run with --profile full or --with-gnm-all."
  fi
fi

# 5. Summary & external notes
echo ""
ok "Creative 3D & AI Dev Kit setup finished!"
log "Manual / optional items:"
echo "  - Blender addon (mcp-for-blender): run 'uvx mcp-for-blender setup' when Blender is installed"
echo "  - React Bits (shadcn MCP): components.json already includes @react-bits -> npx shadcn@latest add @react-bits/SplitText-TS-TW"
echo "  - Motion Primitives CLI: npx motion-primitives list | npx motion-primitives add <name>"
echo "  - AI SDK Agents (aisdkagents.com): see docs/ai-sdk-agents.md (free Blocks/Skills vs paid Pro/Premium)"
echo ""
if [[ -f "$KIT_DIR/scripts/doctor.sh" ]] && ! $DRY_RUN; then
  bash "$KIT_DIR/scripts/doctor.sh"
fi
