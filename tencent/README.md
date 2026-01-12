# Tencent Cloud Instance Scheduler

평일(월~금)에 Tencent Cloud 인스턴스를 자동으로 시작/중지하는 macOS 스케줄러입니다.

## 구조

```
<설치 경로>/
├── tc-instance-scheduler.sh    # 메인 스크립트
├── install.sh                  # 설치 스크립트 (plist 자동 생성)
├── uninstall.sh                # 제거 스크립트
├── .last-run                   # 상태 파일 (자동 생성)
└── README.md

~/Library/LaunchAgents/
├── com.elon.tc-start.plist     # 11:00 시작 스케줄 (install.sh로 생성)
└── com.elon.tc-stop.plist      # 11:10 중지 스케줄 (install.sh로 생성)
```

> **참고**: 어느 경로에 설치하든 `install.sh`가 현재 위치를 자동 감지하여 plist 파일을 생성합니다.

## 동작 방식

| 항목 | 설명 |
|------|------|
| 시작 시간 | 평일 11:00 |
| 중지 시간 | 평일 11:10 |
| 중지 모드 | STOP_CHARGING (과금 중지) |
| 대상 인스턴스 | ins-1rqliwb5 |

### 주요 기능

- **평일만 실행**: 토/일요일은 자동 스킵
- **중복 실행 방지**: `.last-run` 파일로 오늘 실행 여부 추적
- **맥북 꺼짐 대응**: 맥북이 꺼져있다가 켜지면 밀린 작업 자동 실행
- **과금 중지 모드**: 중지 시 CPU/메모리 과금 중단 (디스크만 과금)
- **상태 체크**: 이미 실행 중/중지 상태면 중복 요청 없이 스킵

## 설치

### 1. 사전 요구사항

```bash
# tccli 설치 확인
tccli --version

# tccli 설정 확인
tccli configure list
```

### 2. 설치 스크립트 실행

```bash
# 스크립트가 있는 디렉토리에서 실행
./install.sh
```

설치 스크립트가 자동으로:
- 실행 권한 부여
- LaunchAgent plist 파일 생성 (현재 경로 기준)
- 스케줄 등록

### 3. 등록 확인

```bash
launchctl list | grep tc-
```

### 제거

```bash
./uninstall.sh
```

## 사용 방법

### 수동 실행

```bash
# 인스턴스 시작
./tc-instance-scheduler.sh start

# 인스턴스 중지
./tc-instance-scheduler.sh stop
```

### 로그 확인

```bash
# 메인 로그
cat /tmp/tc-scheduler.log

# launchd 출력 로그
cat /tmp/tc-start.log
cat /tmp/tc-stop.log
```

### 스케줄 관리

```bash
# 비활성화 (제거)
./uninstall.sh

# 활성화 (재설치)
./install.sh
```

### 상태 파일 초기화

오늘 다시 실행하고 싶으면 상태 파일을 삭제합니다.

```bash
rm .last-run
```

## 설정 변경

### 시간 변경

`install.sh`의 시간 값을 수정한 후 재설치합니다:

```bash
# install.sh 에서 Hour/Minute 값 수정 후
./install.sh
```

또는 직접 `~/Library/LaunchAgents/com.elon.tc-start.plist` 수정:

```xml
<key>StartCalendarInterval</key>
<dict>
    <key>Hour</key>
    <integer>9</integer>    <!-- 시간 변경 -->
    <key>Minute</key>
    <integer>0</integer>    <!-- 분 변경 -->
</dict>
```

수정 후 재등록:

```bash
./uninstall.sh && ./install.sh
```

### 인스턴스 ID 변경

`tc-instance-scheduler.sh` 수정:

```bash
INSTANCE_ID="ins-xxxxxxxx"  # 새 인스턴스 ID
```

## 문제 해결

### tccli: command not found

launchd는 사용자 shell 환경(PATH)을 상속하지 않습니다. 스크립트 상단에 PATH가 설정되어 있는지 확인하세요.

```bash
# 스크립트 상단에 있어야 함
export PATH="/Users/elon/.pyenv/shims:/usr/local/bin:/usr/bin:/bin:$PATH"
```

pyenv나 다른 버전 관리자를 사용하는 경우 해당 경로를 추가해야 합니다.

### 스크립트가 실행되지 않음

1. 실행 권한 확인 (install.sh가 자동으로 처리):
   ```bash
   chmod +x tc-instance-scheduler.sh
   ```

2. tccli 경로 확인:
   ```bash
   which tccli
   ```

3. launchd 상태 확인:
   ```bash
   launchctl list | grep tc-
   ```

### 인스턴스가 시작/중지되지 않음

1. tccli 자격증명 확인:
   ```bash
   tccli cvm DescribeInstances --InstanceIds '["ins-1rqliwb5"]'
   ```

2. 에러 로그 확인:
   ```bash
   cat /tmp/tc-start.err
   cat /tmp/tc-stop.err
   ```
