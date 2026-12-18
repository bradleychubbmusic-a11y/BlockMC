\
param(
    [string]$WorkDir = "BlockLauncher-runtime"
)
$ErrorActionPreference = "Stop"
$RepoUrl = "https://github.com/AngelAuraMC/Amethyst-Android.git"
$Branch = "v3_openjdk"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw "Git is required." }
if (-not $env:JAVA_HOME) { throw "Set JAVA_HOME to a JDK installation required by the upstream project." }

if (-not (Test-Path (Join-Path $WorkDir ".git"))) {
    git clone --branch $Branch --recurse-submodules $RepoUrl $WorkDir
    if ($LASTEXITCODE -ne 0) { throw "Git clone failed." }
} else {
    git -C $WorkDir fetch origin $Branch
    if ($LASTEXITCODE -ne 0) { throw "Git fetch failed." }
    git -C $WorkDir checkout $Branch
    if ($LASTEXITCODE -ne 0) { throw "Git checkout failed." }
    git -C $WorkDir submodule update --init --recursive
    if ($LASTEXITCODE -ne 0) { throw "Submodule update failed." }
}

$python = @'
from pathlib import Path
import re, sys
root = Path(sys.argv[1])
files = list(root.glob("app_pojavlauncher/src/main/res/values*/strings.xml"))
changed = []
for p in files:
    s = p.read_text(encoding="utf-8")
    n = re.sub(r'(<string\s+name="app_name"[^>]*>).*?(</string>)',
               r'\1BlockLauncher\2', s, count=1, flags=re.S)
    if n != s:
        p.write_text(n, encoding="utf-8")
        changed.append(str(p))
if not changed:
    raise SystemExit("Could not find app_name string; refusing unbranded build.")
print("Branded app label in:", *changed, sep="\n  ")
'@
$script = Join-Path $env:TEMP "blocklauncher_brand.py"
Set-Content -Path $script -Value $python -Encoding UTF8
python $script (Resolve-Path $WorkDir).Path
if ($LASTEXITCODE -ne 0) { throw "Branding step failed." }

Push-Location $WorkDir
try {
    .\gradlew.bat :app_pojavlauncher:assembleDebug
    if ($LASTEXITCODE -ne 0) { throw "Gradle build failed." }
    $apk = "app_pojavlauncher/build/outputs/apk/debug/app-debug.apk"
    if (-not (Test-Path $apk)) { throw "Expected APK not found: $apk" }
    Pop-Location
    New-Item -ItemType Directory -Force -Path "output" | Out-Null
    Copy-Item (Join-Path $WorkDir $apk) "output/BlockLauncher-debug.apk" -Force
    Write-Host "SUCCESS: output/BlockLauncher-debug.apk"
} finally {
    if ((Get-Location).Path -ne (Get-Location).Drive.Root) { }
}
