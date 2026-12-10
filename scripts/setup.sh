#!/bin/bash
# Side Todo setup: no Homebrew needed.
# 사용법 | Usage: ./scripts/setup.sh
set -euo pipefail
cd "$(dirname "$0")/.."

say() { printf '\n==> %s\n' "$1"; }

# 1. Xcode
if ! ls -d /Applications/Xcode*.app >/dev/null 2>&1; then
  say "Xcode가 없어요. App Store에서 Xcode 26을 설치한 뒤 다시 실행해주세요."
  say "Xcode is not installed. Install Xcode 26 from the App Store, then run this again."
  exit 1
fi

# 2. XcodeGen (Homebrew 없으면 .tools/ 에 받기)
if command -v xcodegen >/dev/null 2>&1; then
  XCODEGEN="xcodegen"
else
  XCODEGEN=".tools/xcodegen/bin/xcodegen"
  if [ ! -x "$XCODEGEN" ]; then
    say "XcodeGen 다운로드 중 | Downloading XcodeGen"
    mkdir -p .tools
    curl -fL --progress-bar -o .tools/xcodegen.zip \
      https://github.com/yonaskolb/XcodeGen/releases/latest/download/xcodegen.zip
    unzip -qo .tools/xcodegen.zip -d .tools
    rm -f .tools/xcodegen.zip
  fi
fi

# 3. Configs/Local.xcconfig (Team ID 자동 감지)
if [ ! -f Configs/Local.xcconfig ]; then
  TEAM=$(security find-certificate -a -c "Apple Development" -p 2>/dev/null \
    | openssl x509 -noout -subject 2>/dev/null \
    | sed -n 's/.*OU *= *\([A-Z0-9]\{10\}\).*/\1/p' | head -1 || true)
  if [ -z "${TEAM:-}" ]; then
    say "Apple Development 인증서를 찾지 못했어요."
    echo "    Xcode > Settings > Accounts 에서 Apple ID로 로그인하고,"
    echo "    Manage Certificates > + > Apple Development 를 만든 뒤 다시 실행해주세요."
    echo "    No Apple Development certificate found. Sign in under Xcode > Settings > Accounts,"
    echo "    create one in Manage Certificates, then run this again."
    exit 1
  fi
  USER_PART=$(whoami | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9')
  TEAM_PART=$(echo "$TEAM" | tr '[:upper:]' '[:lower:]')
  cat > Configs/Local.xcconfig <<CFG
DEVELOPMENT_TEAM = $TEAM
BUNDLE_ID_PREFIX = com.${USER_PART:-me}.$TEAM_PART
CFG
  say "Configs/Local.xcconfig 생성 | created (Team $TEAM)"
fi

# 4. Generate and open
say "Xcode 프로젝트 생성 | Generating Xcode project"
"$XCODEGEN" generate --quiet
open SideTodo.xcodeproj
say "완료. Xcode에서 ⌘R 로 실행하세요 | Done. Press ⌘R in Xcode."
