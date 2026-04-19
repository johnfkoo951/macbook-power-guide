# MacBook Power Management Guide

> macOS `pmset`을 활용한 전원 관리 가이드. AI 에이전트, SSH, NAS 동기화 등 **작업이 끊기지 않는 Mac** 세팅.

## 왜 필요한가?

MacBook은 기본 설정이 배터리 절약에 최적화되어 있어, 아래 상황에서 작업이 끊길 수 있습니다:

- 덮개 닫고 **SSH 세션** 유지하고 싶을 때
- **Claude Code / AI 에이전트**가 밤새 돌아가야 할 때
- **Synology Drive** 등 NAS 동기화가 중간에 멈출 때
- 발표 대기 중 **시스템이 잠들어** 자료가 사라질 때
- macOS 업데이트 후 **설정이 초기화**(Drift)될 때

이 가이드는 AC/Battery 상황별 최적 설정과 **Raycast 원클릭 전환** 시스템을 제공합니다.

---

## 목차

- [핵심 개념](#핵심-개념)
- [AC 기본 설정](#ac-기본-설정-baseline)
- [Battery 프리셋 시스템 (A/B/C)](#battery-프리셋-시스템-abc)
- [시나리오별 가이드](#시나리오별-가이드)
- [Raycast 원클릭 전환](#raycast-원클릭-전환)
- [진단 명령어](#진단-명령어)
- [주의사항](#주의사항)

---

## 핵심 개념

### pmset 옵션 사전

macOS의 전원 관리는 `pmset` 명령으로 제어합니다. `-c`는 AC(charger), `-b`는 Battery 설정.

#### 타이머 (분 단위, 0 = 무한)

| 옵션 | 역할 | 영향 |
|---|---|---|
| `sleep` | 시스템 수면까지의 분. **가장 중요한 값.** | 0이면 절대 안 잠 |
| `displaysleep` | 화면 꺼지기까지의 분 | 화면 = 최대 전력 소비원 (전체의 30~50%) |
| `disksleep` | HDD/SSD 스핀다운까지의 분 | SSD MacBook은 체감 낮음 |

#### 플래그 (0 = OFF, 1 = ON)

| 옵션 | 역할 |
|---|---|
| `ttyskeepawake` | SSH/TTY 세션이 살아있으면 sleep 차단 |
| `tcpkeepalive` | 수면 중에도 TCP 연결 유지 (SSH 끊김 방지) |
| `womp` | Wake on Magic Packet — 네트워크로 원격 기상 |
| `powernap` | sleep 중 주기적 DarkWake (아래 참조) |
| `standby` | 장시간 sleep 후 RAM→디스크 전환 (완전 저전력) |
| `lessbright` | 배터리 시 화면 자동 감광 |
| `hibernatemode` | 수면 모드. 3 = safe sleep (기본값, 건드릴 필요 없음) |

### DarkWake vs FullWake

이 차이를 모르면 "Power Nap 켜놨는데 왜 Synology가 안 돌아?" 같은 실수를 합니다.

| 상태 | 설명 | 실행되는 것 |
|---|---|---|
| **FullWake** | 완전히 깨어난 상태 | 모든 앱 실행 ✅ |
| **DarkWake** | Power Nap에 의한 일시 기상 (화면 OFF, ~45초) | Apple 시스템 서비스만 (iCloud, Mail, mDNS) |

> **⚠️ Synology Drive, Claude Code, 브라우저 등 서드파티 앱은 DarkWake에서 절대 실행 안 됩니다.** `powernap=1`이어도 서드파티 동기화는 FullWake 상태에서만 작동합니다.

---

## AC 기본 설정 (Baseline)

AC 연결 시에는 항상 이 값을 유지합니다. 덮개를 닫아도 시스템이 깨어있어야 하는 모든 시나리오의 전제조건입니다.

| 옵션 | 값 | 이유 |
|---|---|---|
| `sleep` | **0** | 시스템 수면 안 함 |
| `displaysleep` | **30** | 30분 후 화면 꺼짐 (번인 방지) |
| `disksleep` | **0** | 디스크 수면 안 함 |
| `ttyskeepawake` | **1** | SSH 세션 보호 |
| `tcpkeepalive` | **1** | TCP 연결 유지 |
| `womp` | **1** | 같은 LAN에서 원격 기상 가능 |

```bash
# 적용 (1회)
sudo pmset -c sleep 0 disksleep 0 displaysleep 30 ttyskeepawake 1 tcpkeepalive 1 womp 1
```

### 동작 흐름 (AC + 덮개 닫기)

```
덮개 닫힘 (AC 연결)
  → displaysleep 발동 (화면만 꺼짐)
  → sleep=0 → 시스템은 계속 깨어있음
  → ttyskeepawake=1 → SSH 세션이 추가 보호
  → 결과: SSH ✅  AI 에이전트 ✅  NAS 동기화 ✅
```

---

## Battery 프리셋 시스템 (A/B/C)

배터리 상태에서는 상황에 따라 3단계 프리셋을 전환합니다.

### 프리셋 비교

| 프리셋 | displaysleep | sleep | disksleep | powernap | 용도 |
|---|---|---|---|---|---|
| **A — Balanced ⚖️** | 5분 | 30분 | 30분 | ON | 카페 작업, 일반 외출 |
| **B — Generous 🔋** | 10분 | 60분 | 30분 | ON | 발표 대기, 긴 회의 |
| **C — Endurance 🚀** | 15분 | ∞ (0) | ∞ (0) | OFF | 현장 시연. ⚠️ 배터리 소모 큼 |

### 공통 유지값 (모든 프리셋)

| 옵션 | 값 | 이유 |
|---|---|---|
| `ttyskeepawake` | 1 | SSH 활성 시 자동 sleep 차단 |
| `tcpkeepalive` | 1 | sleep 중 TCP 연결 유지 |
| `womp` | 0 | 배터리에선 WoL 끔 (전력 절약) |
| `lessbright` | 1 | 자동 감광 |

### 적용 명령

```bash
# A — Balanced (카페, 일반 외출)
sudo pmset -b sleep 30 disksleep 30 displaysleep 5 ttyskeepawake 1 tcpkeepalive 1 womp 0 powernap 1 lessbright 1

# B — Generous (발표 대기, 회의)
sudo pmset -b sleep 60 disksleep 30 displaysleep 10 ttyskeepawake 1 tcpkeepalive 1 womp 0 powernap 1 lessbright 1

# C — Endurance (현장 시연)
sudo pmset -b sleep 0 disksleep 0 displaysleep 15 ttyskeepawake 1 tcpkeepalive 1 womp 0 powernap 0 lessbright 1
```

---

## 시나리오별 가이드

### 🏠 밤새 동기화 / AI 에이전트 유지

> 덮개 닫고 퇴근. Synology Drive, Claude Code, SSH가 밤새 살아있어야 함.

- **전제조건**: AC 연결 필수
- **설정**: AC baseline 그대로 (`sleep=0`)
- **체크**: `pmset -g batt` → "Now drawing from 'AC Power'" 확인
- **추가 보험**: `caffeinate -dimsu &`

> ⚠️ 배터리로는 불가능. DarkWake(Power Nap)는 Apple 서비스만 실행하므로 서드파티 앱에 효과 없음.

### ☕ 카페에서 배터리 작업

> 전원 없이 2~3시간 작업. 중간에 자리 비움.

- **추천**: **A — Balanced** (또는 Raycast `Power A`)
- `displaysleep=5분` → 화면 빨리 꺼서 배터리 보호
- `sleep=30분` → 자리 비워도 30분간 유지
- 30분 이상 비울 거면 수동 잠자기 (`⌘⌥⏏`)

### 📊 발표 대기 / 긴 회의

> 발표 차례까지 30분~1시간 대기. 자료가 바로 열려있어야 함.

- **추천**: **B — Generous** (또는 Raycast `Power B`)
- `sleep=60분` → 1시간 대기해도 깨어있음
- 발표 중 화면 꺼짐 방지: `caffeinate -dimsu -t 3600 &`

### 🚶 짧은 이동 (5~15분)

- **추천**: B 상태면 그대로 OK
- 덮개 닫음 → 60분간 유지 → 도착 후 열면 즉시 재개

### 🎤 현장 시연 / 장시간 배터리 필수

> 외부에서 전원 없이 3시간+ 시연. 절대 꺼지면 안 됨.

- **추천**: **C — Endurance** (또는 Raycast `Power C`)
- `sleep=0` → 절대 안 잠
- **⚠️ 끝난 후 반드시 A나 B로 복귀!** 안 바꾸면 가방 속에서 완전 방전

### 📡 NAS 대량 동기화

> Synology Drive 100,000+ 파일 동기화. 밤새 돌려야 함.

- **필수**: AC 연결 (`sleep=0`)
- **추가 보험**: `caffeinate -dimsu &`
- **동기화 제외 추천** (Sync Rules):
  ```
  node_modules, .next, .turbo, dist, build, .cache, .DS_Store, *.log
  ```

### 🔌 SSH 원격 접속 유지

- **필수**: AC 연결 + `sleep=0` + `ttyskeepawake=1` + `tcpkeepalive=1`
- `womp=1` → 혹시 잠들어도 같은 LAN에서 WoL로 깨울 수 있음

### 빠른 선택 차트

```
밤새 동기화/에이전트?  → AC 연결 필수. 기본 설정 그대로.
카페 작업?            → Power A
발표 대기 / 회의?     → Power B
현장 시연?            → Power C → 끝나면 반드시 A/B 복귀
이동 중 (15분)?       → B면 그대로 OK
SSH 원격?             → AC 연결 필수. 기본 설정 그대로.
설정 확인?            → Power Status 또는 pmset -g custom
```

---

## Raycast 원클릭 전환

[Raycast](https://raycast.com) Script Command로 프리셋을 원클릭 전환합니다.

### 스크립트 목록

| 명령 | 파일 | 동작 |
|---|---|---|
| `Power: A (Balanced)` ⚖️ | [`power-a-balanced.sh`](scripts/power-a-balanced.sh) | 배터리 A 프리셋 적용 |
| `Power: B (Generous)` 🔋 | [`power-b-generous.sh`](scripts/power-b-generous.sh) | 배터리 B 프리셋 적용 |
| `Power: C (Endurance)` 🚀 | [`power-c-endurance.sh`](scripts/power-c-endurance.sh) | 배터리 C 프리셋 적용 |
| `Power: Status` 📊 | [`power-status.sh`](scripts/power-status.sh) | 현재 설정 + 배터리 상태 |

### 설치 방법

1. **스크립트 다운로드**: `scripts/` 폴더의 `.sh` 파일을 원하는 위치에 저장

2. **실행 권한 부여**:
   ```bash
   chmod +x power-*.sh
   ```

3. **Raycast에 등록**: Raycast → Settings (`⌘,`) → Extensions → Script Commands → "Add Directories" → 스크립트 폴더 선택

4. **NOPASSWD sudoers 설정** (비밀번호 없이 실행하려면):
   ```bash
   echo "$USER ALL=(ALL) NOPASSWD: /usr/bin/pmset" | sudo tee /tmp/pmset-nopass.check > /dev/null \
     && sudo visudo -cf /tmp/pmset-nopass.check \
     && sudo install -m 440 -o root -g wheel /tmp/pmset-nopass.check /etc/sudoers.d/pmset-nopass \
     && rm /tmp/pmset-nopass.check \
     && echo "✅ NOPASSWD for pmset installed"
   ```
   > `/usr/bin/pmset`만 NOPASSWD 허용. 다른 sudo 명령은 영향 없음.

5. **사용**: Raycast 열고 → `Power A` / `Power B` / `Power C` / `Power Status` 입력 → 엔터

### NOPASSWD 롤백

```bash
sudo rm /etc/sudoers.d/pmset-nopass
```

---

## 진단 명령어

```bash
# 전체 설정 (AC + Battery)
pmset -g custom

# 현재 전원 소스 + 배터리 잔량
pmset -g batt

# sleep 막고 있는 프로세스 목록
pmset -g assertions

# 최근 sleep/wake 이력
pmset -g log | grep -E "Sleep|Wake" | tail -20

# AC/Battery 전환 이력
pmset -g log | grep "Using" | tail -10
```

---

## 새 머신 / 초기화 후 전체 재현

```bash
# AC
sudo pmset -c sleep 0 disksleep 0 displaysleep 30 ttyskeepawake 1 tcpkeepalive 1 womp 1

# Battery (B 프리셋 = 기본)
sudo pmset -b sleep 60 disksleep 30 displaysleep 10 ttyskeepawake 1 tcpkeepalive 1 womp 0 powernap 1 lessbright 1

# 확인
pmset -g custom
```

---

## 주의사항

- **AC 필수**: `sleep=0`은 AC 설정. 배터리에서 밤새 동기화/SSH 유지는 불가능
- **macOS 업데이트 후 Drift**: `sleep`/`disksleep`/`displaysleep`이 기본값으로 초기화되는 경우 있음. 주기적으로 `pmset -g custom` 확인
- **Power Nap의 함정**: `powernap=1`이어도 서드파티 앱은 DarkWake에서 안 돌아감
- **C 프리셋 복귀**: battery `sleep=0`인 채로 가방에 넣으면 완전 방전
- **`womp=1` (WoL)**: 같은 LAN에서만 작동. 외부에서 깨우려면 라우터 포트포워딩 필요
- **caffeinate 팁**: Claude Code 자체 caffeinate는 300초(5분)만 유지. 장시간은 수동 `caffeinate -dimsu &` 필요

---

## 참고

- `man pmset` — macOS 공식 매뉴얼
- [Apple Support: Mac notebooks sleep/wake](https://support.apple.com/en-us/102606)
- [Raycast Script Commands](https://github.com/raycast/script-commands)

---

*by [CMDSPACE](https://cmdspace.work)*
