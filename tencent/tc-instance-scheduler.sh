#!/bin/bash

# PATH 설정 (launchd 환경에서 tccli 찾기 위함)
export PATH="/Users/elon/.pyenv/shims:/usr/local/bin:/usr/bin:/bin:$PATH"

# Tencent Cloud Instance Scheduler
# 평일(월~금)에만 인스턴스를 시작/중지합니다.
# 맥북이 꺼져있다가 켜지면 밀린 작업을 실행합니다.

INSTANCE_ID="ins-1rqliwb5"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STATE_FILE="$SCRIPT_DIR/.last-run"
LOG_FILE="/tmp/tc-scheduler.log"

ACTION="$1"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# 주말 체크 (0=일요일, 6=토요일)
DAY_OF_WEEK=$(date +%u)
if [ "$DAY_OF_WEEK" -gt 5 ]; then
    log "주말이므로 스킵합니다. (요일: $DAY_OF_WEEK)"
    exit 0
fi

TODAY=$(date +%Y-%m-%d)

# 상태 파일에서 오늘 실행 여부 확인
if [ -f "$STATE_FILE" ]; then
    LAST_START=$(grep "^start:" "$STATE_FILE" | cut -d: -f2)
    LAST_STOP=$(grep "^stop:" "$STATE_FILE" | cut -d: -f2)
fi

case "$ACTION" in
    start)
        if [ "$LAST_START" = "$TODAY" ]; then
            log "오늘 이미 시작했습니다. 스킵."
            exit 0
        fi

        log "인스턴스 시작 중... ($INSTANCE_ID)"
        RESULT=$(tccli cvm StartInstances --InstanceIds "[\"$INSTANCE_ID\"]" 2>&1)

        if echo "$RESULT" | grep -q "RequestId"; then
            log "시작 요청 성공"
        elif echo "$RESULT" | grep -q "InstanceStateRunning"; then
            log "이미 실행 중입니다. 스킵."
        else
            log "시작 실패: $RESULT"
            exit 1
        fi
        # 상태 파일 업데이트
        grep -v "^start:" "$STATE_FILE" 2>/dev/null > "$STATE_FILE.tmp" || true
        echo "start:$TODAY" >> "$STATE_FILE.tmp"
        mv "$STATE_FILE.tmp" "$STATE_FILE"
        ;;

    stop)
        if [ "$LAST_STOP" = "$TODAY" ]; then
            log "오늘 이미 중지했습니다. 스킵."
            exit 0
        fi

        log "인스턴스 중지 중... ($INSTANCE_ID)"
        RESULT=$(tccli cvm StopInstances --InstanceIds "[\"$INSTANCE_ID\"]" --StopType SOFT_FIRST --StoppedMode STOP_CHARGING 2>&1)

        if echo "$RESULT" | grep -q "RequestId"; then
            log "중지 요청 성공"
        elif echo "$RESULT" | grep -q "InstanceStateStopped"; then
            log "이미 중지 상태입니다. 스킵."
        else
            log "중지 실패: $RESULT"
            exit 1
        fi
        # 상태 파일 업데이트
        grep -v "^stop:" "$STATE_FILE" 2>/dev/null > "$STATE_FILE.tmp" || true
        echo "stop:$TODAY" >> "$STATE_FILE.tmp"
        mv "$STATE_FILE.tmp" "$STATE_FILE"
        ;;

    *)
        echo "사용법: $0 {start|stop}"
        exit 1
        ;;
esac
