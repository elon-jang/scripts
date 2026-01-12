#!/bin/bash

# Tencent Cloud Instance Scheduler 설치 스크립트
# LaunchAgent plist 파일을 현재 스크립트 경로 기준으로 자동 생성합니다.

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SCHEDULER_SCRIPT="$SCRIPT_DIR/tc-instance-scheduler.sh"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 스케줄러 스크립트 존재 확인
if [ ! -f "$SCHEDULER_SCRIPT" ]; then
    log_error "tc-instance-scheduler.sh를 찾을 수 없습니다: $SCHEDULER_SCRIPT"
    exit 1
fi

# 실행 권한 부여
chmod +x "$SCHEDULER_SCRIPT"
log_info "실행 권한 부여: $SCHEDULER_SCRIPT"

# LaunchAgents 디렉토리 생성
mkdir -p "$LAUNCH_AGENTS_DIR"

# 기존 스케줄 언로드 (존재하는 경우)
launchctl unload "$LAUNCH_AGENTS_DIR/com.elon.tc-start.plist" 2>/dev/null || true
launchctl unload "$LAUNCH_AGENTS_DIR/com.elon.tc-stop.plist" 2>/dev/null || true

# Start plist 생성
cat > "$LAUNCH_AGENTS_DIR/com.elon.tc-start.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.elon.tc-start</string>

    <key>ProgramArguments</key>
    <array>
        <string>$SCHEDULER_SCRIPT</string>
        <string>start</string>
    </array>

    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>11</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>

    <key>StandardOutPath</key>
    <string>/tmp/tc-start.log</string>

    <key>StandardErrorPath</key>
    <string>/tmp/tc-start.err</string>
</dict>
</plist>
EOF
log_info "생성됨: $LAUNCH_AGENTS_DIR/com.elon.tc-start.plist"

# Stop plist 생성
cat > "$LAUNCH_AGENTS_DIR/com.elon.tc-stop.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.elon.tc-stop</string>

    <key>ProgramArguments</key>
    <array>
        <string>$SCHEDULER_SCRIPT</string>
        <string>stop</string>
    </array>

    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>11</integer>
        <key>Minute</key>
        <integer>10</integer>
    </dict>

    <key>StandardOutPath</key>
    <string>/tmp/tc-stop.log</string>

    <key>StandardErrorPath</key>
    <string>/tmp/tc-stop.err</string>
</dict>
</plist>
EOF
log_info "생성됨: $LAUNCH_AGENTS_DIR/com.elon.tc-stop.plist"

# 스케줄 로드
launchctl load "$LAUNCH_AGENTS_DIR/com.elon.tc-start.plist"
launchctl load "$LAUNCH_AGENTS_DIR/com.elon.tc-stop.plist"
log_info "스케줄 등록 완료"

echo ""
log_info "설치 완료!"
echo "  - 스크립트 경로: $SCHEDULER_SCRIPT"
echo "  - 시작 스케줄: 평일 11:00"
echo "  - 중지 스케줄: 평일 11:10"
echo ""
echo "확인: launchctl list | grep tc-"
