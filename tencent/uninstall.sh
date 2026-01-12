#!/bin/bash

# Tencent Cloud Instance Scheduler 제거 스크립트

LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"

# 색상 정의
GREEN='\033[0;32m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }

# 스케줄 언로드
launchctl unload "$LAUNCH_AGENTS_DIR/com.elon.tc-start.plist" 2>/dev/null && \
    log_info "언로드: com.elon.tc-start" || true
launchctl unload "$LAUNCH_AGENTS_DIR/com.elon.tc-stop.plist" 2>/dev/null && \
    log_info "언로드: com.elon.tc-stop" || true

# plist 파일 삭제
rm -f "$LAUNCH_AGENTS_DIR/com.elon.tc-start.plist"
rm -f "$LAUNCH_AGENTS_DIR/com.elon.tc-stop.plist"
log_info "plist 파일 삭제 완료"

echo ""
log_info "제거 완료!"
