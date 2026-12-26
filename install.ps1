# Creative 3D & AI Dev Kit — One-command installer (Windows PowerShell)
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1 [-Profile default] [-Update] [-SkipDeps] [-WithThreeJsSource] [-WithGnmAll] [-DryRun]

[CmdletBinding()]
param(
    [ValidateSet("minimal", "default", "full")]
    [string]$Profile = "default",
    [string]$Dir = "",
    [switch]$Update,
    [switch]$SkipDeps,
    [switch]$WithThreeJsSource,
    [switch]$WithGnmAll,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$KitRepo = "https://github.com/syubbb/creative-3d-ai-kit.git"

if ($Profile -eq "full") {
    $WithThreeJsSource = $true
}

function Write-KitLog([string]$Msg)  { Write-Host "[kit] $Msg" -ForegroundColor Cyan }
function Write-KitOk([string]$Msg)   { Write-Host "[ ok] $Msg" -ForegroundColor Green }
function Write-KitWarn([string]$Msg) { Write-Host "[warn] $Msg" -ForegroundColor Yellow }

function Invoke-Step([scriptblock]$Action, [string]$Desc) {
    if ($DryRun) {
        Write-Host "  [dry-run] $Desc"
    } else {
        & $Action
    }
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git is required. Please install Git for Windows first."
}

$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { "" }
if ($ScriptDir -and (Test-Path (Join-Path $ScriptDir "manifest.json"))) {
    $KitDir = $ScriptDir
} else {
    $KitDir = if ($Dir) { $Dir } else { Join-Path (Get-Location) "creative-3d-ai-kit" }
    if (Test-Path (Join-Path $KitDir ".git")) {
        Write-KitLog "Using existing kit repo at $KitDir"
        if ($Update) {
            Invoke-Step { git -C $KitDir pull --ff-only } "git -C $KitDir pull --ff-only"
        }
    } else {
        Write-KitLog "Bootstrapping kit repository into $KitDir ..."
        Invoke-Step { git clone --depth 1 $KitRepo $KitDir } "git clone --depth 1 $KitRepo $KitDir"
    }
}

$VendorDir = Join-Path $KitDir "vendor"
Invoke-Step { New-Item -ItemType Directory -Force -Path $VendorDir | Out-Null } "mkdir $VendorDir"

function Clone-OrUpdate([string]$Name, [string]$Url, [string]$Branch) {
    $Dest = Join-Path $VendorDir $Name
    if (Test-Path (Join-Path $Dest ".git")) {
        if ($Update) {
            Write-KitLog "Updating $Name ($Branch)..."
            Invoke-Step {
                git -C $Dest fetch --depth 1 origin $Branch
                git -C $Dest checkout $Branch
                git -C $Dest merge --ff-only "origin/$Branch"
            } "git update $Name"
        } else {
            Write-KitOk "$Name already cloned at vendor\$Name (pass -Update to refresh)"
        }
    } else {
        Write-KitLog "Cloning $Name ($Branch, --depth 1)..."
        Invoke-Step { git clone --depth 1 --branch $Branch $Url $Dest } "git clone --depth 1 --branch $Branch $Url $Dest"
    }
}

Clone-OrUpdate "mcp-for-blender"         "https://github.com/ahujasid/mcp-for-blender.git"          "main"
Clone-OrUpdate "awesome-opus-5-6-videos" "https://github.com/BeatAPI/awesome-opus-5-6-videos.git"   "main"
Clone-OrUpdate "00GameDevs-VFX-Library"  "https://github.com/00vchannel/00GameDevs-VFX-Library.git" "main"
Clone-OrUpdate "motion-primitives"       "https://github.com/ibelick/motion-primitives.git"         "main"

if ($Profile -eq "default" -or $Profile -eq "full") {
    Clone-OrUpdate "gods-eye-view" "https://github.com/bilawalsidhu/gods-eye-view.git" "main"
    Clone-OrUpdate "react-bits"    "https://github.com/DavidHDev/react-bits.git"       "main"
    Clone-OrUpdate "GNM"           "https://github.com/google/GNM.git"                 "main"
}

if ($WithThreeJsSource) {
    Clone-OrUpdate "three.js" "https://github.com/mrdoob/three.js.git" "dev"
} else {
    Write-KitLog "Skipping ~1.7GB mrdoob/three.js source clone (installed via npm; pass -WithThreeJsSource to clone)."
}

if (-not $SkipDeps) {
    if (Get-Command npm -ErrorAction SilentlyContinue) {
        Write-KitLog "Installing unified npm packages..."
        Invoke-Step { npm --prefix $KitDir install --no-audit --no-fund } "npm --prefix $KitDir install"
    } else {
        Write-KitWarn "npm not found; skipping npm dependencies."
    }

    if (Get-Command uv -ErrorAction SilentlyContinue) {
        Write-KitLog "Installing mcp-for-blender CLI via uv..."
        Invoke-Step { uv tool install --force mcp-for-blender } "uv tool install --force mcp-for-blender"
    } else {
        Write-KitWarn "uv not found; install uv or run: irm https://www.mcp-for-blender.com/install.ps1 | iex"
    }

    $GevDir = Join-Path $VendorDir "gods-eye-view"
    if ((Test-Path $GevDir) -and (Get-Command npm -ErrorAction SilentlyContinue)) {
        $NodeMajor = (node -v).TrimStart("v").Split(".")[0]
        if ($NodeMajor -ne "24") {
            Write-KitWarn "gods-eye-view expects Node >=24.14.0 <25 (detected $(node -v)). Skipping auto npm install."
        } else {
            Write-KitLog "Installing gods-eye-view npm dependencies..."
            Invoke-Step { npm --prefix $GevDir install --no-audit --no-fund } "npm --prefix $GevDir install"
        }
    }

    $GnmDir = Join-Path $VendorDir "GNM"
    if ((Test-Path $GnmDir) -and (($Profile -eq "full") -or $WithGnmAll)) {
        $GnmVenv = Join-Path $KitDir ".venv\gnm"
        if (Get-Command uv -ErrorAction SilentlyContinue) {
            Invoke-Step {
                New-Item -ItemType Directory -Force -Path (Join-Path $KitDir ".venv") | Out-Null
                uv venv --python 3.12 $GnmVenv
                $Spec = if ($WithGnmAll) { "$GnmDir[all]" } else { $GnmDir }
                uv pip install --python (Join-Path $GnmVenv "Scripts\python.exe") -e $Spec
            } "setup GNM venv via uv"
        } else {
            Write-KitWarn "uv not found; skipping GNM venv setup."
        }
    }
}

Write-Host ""
Write-KitOk "Creative 3D & AI Dev Kit setup finished!"
Write-KitLog "Manual / optional items:"
Write-Host "  - Blender addon (mcp-for-blender): run 'uvx mcp-for-blender setup' when Blender is installed"
Write-Host "  - React Bits (shadcn MCP): components.json includes @react-bits -> npx shadcn@latest add @react-bits/SplitText-TS-TW"
Write-Host "  - Motion Primitives CLI: npx motion-primitives list"
Write-Host "  - AI SDK Agents (aisdkagents.com): see docs\ai-sdk-agents.md"
