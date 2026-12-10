# nbt-aad 6WB HUD 프로필(`6wb-hud`) 실차 시험 절차

작성: 2026-12-10 · 대상 차량: F36 420d GC LCI 2018, NBT Evo ID6 (NBTevo_N18032I), 6WB 계기판 + HUD

이 문서는 [patches/nbt-aad/](../patches/nbt-aad/)의 패치를 차에서 확인하는 순서를 적는다. 패치는 호스트 테스트만 통과했고 차에서 돌려 본 적은 없다. 모든 단계는 **주차 상태**에서 한다.

---

## 0. 패치 요약

| 항목 | 내용 |
|---|---|
| 기준 소스 | upstream `Sq00ky/Supra-iDrive6-Android-Auto` 커밋 `83f2057` (v1.9.132 pre-release 노트 포함). 차에 설치된 v1.9.131보다 새 버전이다 |
| 새 설정 | `NBT_CLUSTER=6wb-hud` |
| 쓰는 단말 | HUDTerminal **82/02** (6WB의 HUD). 기존 6WA 경로는 82/00 고정이었다 |
| 쓰는 칸 | 판 0x17, 글자 0x1A(길 이름) / 0x1B(거리) / 0x1C(단위), 그림 0x1F/0x20 (120×72, 두 장 번갈아 표시) |
| 보내지 않는 것 | CreateInstance(0x200), ImageGetSize(0xC04), 선 굵기(0x219), 0x21/0x22, 차선 칸 0x23/0x24, 거리 막대 0x35 |
| 기본 동작 | **로그만 남김 (shadow)**. `NBT_HUDTERM=on`일 때만 MOST로 보낸다 |
| 교차로 그림 | 기본 꺼짐. `NBT_HUD_JUNCTION=1`이면 켜짐 |
| 호스트 테스트 | `make check` 133개 통과 (2026-12-10, Linux g++ 13.3). 실차 결과는 아직 없다 |

칸 번호와 크기의 출처는 PirouetteFlip/bmw-evo-id6-carplay-advanced-6wb `findings/`(F33 LCI 6WB+HUD 실측)와 st1ng/nbtevo-carplay-advanced `src/hud.h`다. **이 차(F36)에서 같은 번호인지는 확인 필요**하다.

---

## 1. 선행 조건 (막히는 지점)

1. **빌드가 필요하다.** 공식 릴리스에는 이 패치가 없다. `nbt-aad`(필수)와 `hudprobe`(2단계용, 선택)를 QNX SDP 6.5.0으로 직접 빌드해야 한다(`build.sh`, Docker 이미지 `qnx650-sdk`, QNX 라이선스 파일 필요). 라이선스를 구할 수 있는지는 **확인 필요**다. 다른 길은 upstream에 PR을 내고 테스트 빌드를 요청하는 것이다.
2. **SSH 접속.** ENET 케이블, `ssh root@169.254.199.99` (upstream `updating.md`). 설치 때 쓴 방법과 같다.
3. FAT32 USB 메모리.
4. 폰: 무선 AA 연결 상태, TMAP / 카카오맵 / 네이버지도 설치.

빌드 명령 (QNX 환경이 있는 PC에서):

```sh
git clone https://github.com/Sq00ky/Supra-iDrive6-Android-Auto.git
cd Supra-iDrive6-Android-Auto
git checkout 83f2057
git am /path/to/patches/nbt-aad/0001-HUD-opt-in-6WB-windscreen-HUD-profile-on-HUDTerminal.patch
QNX_LICENSE_DIR=... ./build.sh milestone-7            # nbt-aad
QNX_LICENSE_DIR=... ./build.sh milestone-7 hudprobe   # 선택
```

---

## 2. 공통 준비

- 주차, P단, 시동 ON(배터리 보호), HUD 켜짐(iDrive에서 HUD 표시 활성).
- iDrive 순정 내비 경로 **없음**.
- 다른 HUD 애드온 없음 (이 차에는 없음).
- 로그를 USB에 바로 쓰려면 `/opt/aa/nbt-aad.env`에 `NBT_LOG_FILE=/mnt/umassXXXXX/nbt-aad.log`를 넣는다(upstream `updating.md`).
- 설치 교체는 upstream `updating.md` 3단계와 같다. 기존 파일은 `.old`로 옮겨 두고, 실행 중인 파일 위에 덮어쓰지 않는다.

`/opt/aa/nbt-aad.env`에 넣을 기본값:

```
NBT_CLUSTER=6wb-hud
NBT_KOMBI_NAV=1
NBT_KOMBI_NAV_APPROACH=off
```

- `NBT_KOMBI_NAV_APPROACH=off`: 정차 중에도 다음 회전을 바로 표시한다. 기존 로그에 "Show directions at any distance"가 켜져 있어 같은 효과지만, 명시해 둔다.
- `NBT_HUDTERM`은 **넣지 않는다**. 이 상태가 shadow 모드다.

---

## 3. 1단계: shadow 모드 (MOST에 쓰지 않음)

목적: 앱별로 ch10 길안내가 들어오는지, 82/02 단말이 레지스트리에 있는지, 순정 내비 사용을 82/02에서 감지하는지 확인한다. 차에 아무것도 쓰지 않는다.

1. 새 `nbt-aad`를 설치하고 iDrive를 재시작한다.
2. AA가 연결되면 TMAP에서 목적지를 정하고 안내를 시작한다. 30초 둔다.
3. 카카오맵, 네이버지도도 같은 방법으로 한다.
4. iDrive 순정 내비로 짧은 경로를 시작했다가 30초 뒤 종료한다.
5. 로그를 USB로 복사한다.

로그에서 볼 줄:

| 줄 | 뜻 | 판정 |
|---|---|---|
| `[KombiNav] NBT_CLUSTER=6wb-hud: shadow mode by default, nothing is sent` | 프로필 선택됨, 전송 안 함 | 반드시 있어야 함 |
| `[KombiNav] ... cluster 6wb-hud: HUDTerminal 82/02 (6WB HUD) on MOST, SHADOW MODE` | 82/02 대상 | 반드시 있어야 함 |
| `[HudTerm] offline -> ready (82/02 host 0101)` | 레지스트리에 82/02가 있음. 0101은 계기판 장치 | 없으면 이 차에 82/02가 없는 것이다. 중단하고 로그 공유 |
| `[AASession] nav status ch10: msg 0x...` | 앱이 AA 길안내 상태를 보냄 | 앱별로 기록 |
| `[KombiNav] SHOW type N -> arrow ... \| '300' 'm' \| road '...' -> '...' \| 14 calls (shadow: not sent)` | 화살표와 글자를 만들었음 | 앱별로 기록 |
| `[KombiNav]   [shadow] 21D ImageAddPolygon h31 ...` | 보낼 호출 목록. h 번호는 10진수(h31=0x1F, h23=0x17, h26=0x1A) | 참고 |
| `[HudTerm] ready -> factory-nav (...)` | 4번에서 순정 내비를 82/02에서 감지함 | 없으면 기록. 5단계 전송 때 순정 내비와 겹칠 수 있다 |

앱별 기록표:

| 앱 | ch10 수신 | SHOW 줄 | type 값 | road 글자(한글 유지 여부) | 거리/단위 |
|---|---|---|---|---|---|
| TMAP | | | | | |
| 카카오맵 | | | | | |
| 네이버지도 | | | | | |

ch10이 없는 앱은 AA에 길안내 상태를 보내지 않는 것이다. 이 경우 nbt-aad로는 해결할 수 없다.

---

## 4. 2단계 (선택): hudprobe로 82/02에 사각형 그리기

nbt-aad를 쓰기 전에 82/02가 외부 호출을 받는지 따로 확인한다. `hudprobe`를 빌드한 경우에만 한다. 방법은 upstream readme의 "Visual HUD layout test"다.

1. AA 강제 종료(iDrive Media → Android Auto → Force Stop). 순정 내비 경로 없음.
2. `hudprobe`와 `tools/hudprobe-layouts.txt`를 `/tmp`에 복사한다.
3. TTY가 있는 SSH(`ssh -t`)에서 실행한다:
   ```sh
   chmod +x /tmp/hudprobe
   /tmp/hudprobe                       # 82/00, 82/02 목록과 칸 크기 (크기 질의만 보냄)
   /tmp/hudprobe --visual /tmp/hudprobe-layouts.txt --answer-seconds 90
   ```
4. 패치에서 추가한 `6wb-hud-pic`, `6wb-hud-glyph`, `6wb-hud-swap` 세 줄에서 HUD에 사각형이 보이는지 답한다(`full`, `none`, 잘린 변 `l/r/t/b`). 다른 줄은 `q`로 건너뛰어도 된다.

판정:

- `6wb-hud-pic`이 `full`이면 82/02의 0x1F에 쓸 수 있고, 120×72 크기가 맞다.
- 모든 줄이 `none`이고 draw가 거부되면 #176과 같은 상황이다. 출력 전체를 저장해서 공유한다.

---

## 5. 3단계: 전송 모드 (HUD에 실제로 그림)

`/opt/aa/nbt-aad.env`에 한 줄을 추가한다:

```
NBT_HUDTERM=on
```

1. iDrive에서 Android Auto → Restart (또는 재부팅).
2. 로그에 `[HudTerm] offline -> ready (82/02 host 0101)`가 있는지 확인한다.
3. TMAP에서 안내를 시작한다. HUD를 본다.
4. 카카오맵, 네이버지도도 같은 방법으로 한다.
5. 안내를 끝내고 HUD에서 화살표가 사라지는지 확인한다.
6. 로그를 복사한다.

HUD에서 볼 것:

| 항목 | 기대 | 기록 |
|---|---|---|
| 화살표 | 그림 칸 가운데, 흰색(주간) 또는 주황색(야간) | 위치, 잘림, 색 |
| 길 이름 | 한글로 표시. 약 12자를 넘으면 오른쪽이 잘림 | |
| 거리, 단위 | `300` `m` 형태 | 오른쪽으로 밀려 있는지 (아래 알려진 문제 2) |
| 안내 종료 | 화살표와 글자가 사라짐 | |
| 계기판 | 바뀌지 않아야 함 (82/00에는 쓰지 않음) | |

로그에서 볼 줄:

| 줄 | 뜻 |
|---|---|
| `[HudTerm] batch '...': N calls answered in M ms` | 정상 응답 (label은 maneuver, distance, clear 등) |
| `[HudTerm] FAILED: ErrorAck(9) to 21D ImageAddPolygon, payload ...` | 거부됨. 어떤 함수와 칸이 거부됐는지 기록 |
| `[HudTerm] ... text refused, guidance kept` | 글자 하나가 거부됨(글꼴에 없는 문자). 안내는 계속된다 |
| `[HudTerm] ready -> factory-nav` | 순정 내비가 82/02를 쓰고 있어 양보함 |

---

## 6. 중단과 원상 복구

- **즉시 중단**: iDrive Media → Android Auto → Force Stop. 종료할 때 nbt-aad가 지우기 호출을 보낸다.
- **전송 끄기**: `/opt/aa/nbt-aad.env`에서 `NBT_HUDTERM=on` 줄을 지우고 Restart. shadow로 돌아간다.
- **프로필 끄기**: `NBT_CLUSTER=6wb-hud` 줄을 지운다. 기존 동작(화살표 없음)으로 돌아간다.
- **HUD에 잔상이 남을 때**: 시동을 껐다 켠다. 순정 내비가 시동 후 38~45초 사이에 HUD 칸을 다시 쓴다(PirouetteFlip `findings/hud-texts.md`, F33 로그). 이 차에서 같은지는 **확인 필요**.
- **바이너리 되돌리기**: upstream `updating.md` "undo" 절차대로 `.old` 파일을 되돌린다.

이 패치는 순정 내비가 만든 칸에 그림만 그린다. 코딩 값이나 계기판 설정은 바꾸지 않는다.

---

## 7. 조정 값 (차에서 맞출 때)

| 설정 | 기본 | 쓰임 |
|---|---|---|
| `NBT_HUD_GLYPH="x0 y0 x1 y1"` | `36 12 83 59` | 화살표 상자. **추정값**이라 차에서 맞춰야 한다 |
| `NBT_HUD_CANVAS="x0 y0 x1 y1"` | `0 0 119 71` | 그림 칸 크기 |
| `NBT_HUD_FILL=n` | `4` | 화살표 색 번호. 4는 주간 흰색, 야간 주황색(F33 실측). 6은 항상 흰색 |
| `NBT_HUD_STREET_MAX=n` | `16` | 길 이름 최대 글자 수 |
| `NBT_HUD_JUNCTION=1` | 꺼짐 | 교차로 그림. 6WB에서 확인된 적 없음 |
| `NBT_HUD_INST=0` | 82/02 | 같은 그림을 계기판(82/00)에 그림. 시험용 |

---

## 8. 알려진 문제 (확인 필요)

1. **82/02가 nbt-aad의 호출을 받는지 모른다.** #176(MINI 6WB)의 ErrorAck 0x41 원인 후보 세 가지(CreateInstance, 2바이트 ImageGetSize, 6WA 칸 번호)는 이 패치에서 모두 빠졌다. 다른 원인이 있으면 여전히 거부될 수 있다.
2. **거리 글자가 오른쪽으로 밀림.** F33에서는 시동 후 HUD 거리·단위가 오른쪽으로 밀려 있었고, `C07 00 26 00 17 02`를 보내고 글자를 다시 쓰면 고쳐졌다(PirouetteFlip `findings/hud-texts.md`). 이 호출은 패치에 없다.
3. **회전교차로 그림**은 원 그리기(0x21E)를 쓴다. 6WB에서 확인된 적 없다. 회전교차로에서 거부되면 기록한다.
4. **과속 카메라 경고 중**에는 순정 내비가 같은 글자 칸에 쓴다. 이 패치는 82/02에서 순정 내비 트래픽을 보면 양보한다(`factory-nav`). 경고가 끝난 뒤 다시 그리는지는 확인 필요다.
5. **차선 칸(0x23/0x24)**과 **거리 막대(0x35)**는 아직 구현하지 않았다.
6. 계기판(82/00)과 HUD(82/02)에 동시에 그리는 기능은 없다. 이 패치는 HUD 하나만 쓴다.

---

## 9. 결과를 보낼 때

- 1단계·3단계 로그 (`nbt-aad.log`). VIN, Wi-Fi 비밀번호, MAC, 블루투스 이름은 가린다.
- HUD 사진: 앱별 1장. 운전석 시점에서 찍는다.
- 위 기록표 두 개.
