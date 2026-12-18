\
#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/AngelAuraMC/Amethyst-Android.git"
BRANCH="v3_openjdk"
WORKDIR="${1:-BlockLauncher-runtime}"
APP_DIR="$WORKDIR"

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: Git is required." >&2; exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  echo "ERROR: Python 3 is required for the app-label patch." >&2; exit 1
fi
if [[ -z "${JAVA_HOME:-}" ]]; then
  echo "ERROR: Set JAVA_HOME to a JDK installation (use the JDK version required by the upstream project)." >&2
  exit 1
fi

if [[ ! -d "$APP_DIR/.git" ]]; then
  git clone --branch "$BRANCH" --recurse-submodules "$REPO_URL" "$APP_DIR"
else
  git -C "$APP_DIR" fetch origin "$BRANCH"
  git -C "$APP_DIR" checkout "$BRANCH"
  git -C "$APP_DIR" submodule update --init --recursive
fi

python3 - "$APP_DIR" <<'PY'
from pathlib import Path
import re, sys
root = Path(sys.argv[1])
candidates = list(root.glob("app_pojavlauncher/src/main/res/values*/strings.xml"))
changed = []
for path in candidates:
    text = path.read_text(encoding="utf-8")
    new = re.sub(
        r'(<string\s+name="app_name"[^>]*>).*?(</string>)',
        r'\1BlockLauncher\2',
        text,
        count=1,
        flags=re.S
    )
    if new != text:
        path.write_text(new, encoding="utf-8")
        changed.append(str(path))
if not changed:
    raise SystemExit("Could not find app_name string in upstream app resources; refusing to build with an unbranded app.")
print("Branded app label in:", *changed, sep="\n  ")
PY

chmod +x "$APP_DIR/gradlew"
(
  cd "$APP_DIR"
  ./gradlew :app_pojavlauncher:assembleDebug
)

APK="$APP_DIR/app_pojavlauncher/build/outputs/apk/debug/app-debug.apk"
if [[ ! -f "$APK" ]]; then
  echo "ERROR: Gradle completed but expected APK was not found at $APK" >&2
  exit 1
fi
mkdir -p "$PWD/output"
cp "$APK" "$PWD/output/BlockLauncher-debug.apk"
echo
echo "SUCCESS: output/BlockLauncher-debug.apk"
echo "This APK is built from the Amethyst Android runtime project with the app label changed to BlockLauncher."
