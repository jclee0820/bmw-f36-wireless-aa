# BMW F36 Android Auto 무선 연결 및 HUD 연동 — 작업 기록

> 기간: 2026-12-08 ~ 2026-12-15 · Claude Code 세션 기록을 정리한 문서
> 공개 저장소이므로 VIN, Wi-Fi Direct 비밀번호, MAC, 개인 이름은 가렸습니다.

## 1. 차량과 환경

| 항목 | 값 |
|---|---|
| 차량 | BMW 420d Gran Coupé F36 LCI (2018), VIN `WBA4K31…XXXXX` |
| 헤드유닛 | NBT Evo ID6, 펌웨어 `NBTevo_N18032I` (전화 `TB-006.016.002` / 미디어 `MB-006.016.002`) |
| 계기판 / HUD | 6WB + HUD. 운행 중 6WB LCD만 가끔 꺼졌다 복구된 이력 있음(HUD는 정상) |
| 기존 패치 | 순정 내비 지도 FSC 패치 적용 → BimmerCode로 헤드유닛 진입 불가. CarPlay 미활성 |
| 휴대폰 | Samsung Galaxy S25+, My BMW 앱 설치 |
| 장비 | OBD-ENET 케이블, Windows 노트북. E-Sys 없음 |
| 소프트웨어 | Sq00ky/Supra-iDrive6-Android-Auto (nbt-aad). 처음 v1.9.131(TurboCode 인스톨러 v1.0.3), 현재 **v1.9.132-6wbhud** 테스트 빌드 |

## 2. 현재 상태 (2026-12-15)

- 무선 AA: **동작**. (해결 방법은 4장)
- HUD 미디어: iDrive AA 설정에서 **Native Audio 해제(블루투스 오디오)** → HUD에 곡 제목·모드 표시됨.
- HUD 턴바이턴 화살표: **미표시**.
- `NBT_HUDTERM=on` 상태에서 HUD의 거리(m, 과속카메라 등) 표시 위치가 어긋남. OFF 비교는 미실시.
- `/opt/aa/nbt-aad.env` 현재 내용:
  ```
  NBT_KEEP_PF=1
  NBT_CLUSTER=6wb-hud
  NBT_LOG_FILE=/mnt/umass01200t12/nbt-aad.log
  NBT_HUDTERM=on
  ```
- 백업: `/opt/aa/nbt-aad.old`, `kombi-player.old`, `NbtAad.old`(= v1.9.131), `nbt-aad.env.bak-6wbhud`(원래 env). 키트의 `rollback.sh`로 복구 가능(1회).
- 사용자 의사: 추가 시험은 보류하고 새 버전을 기다림. 정기 확인은 12/15 PR·이슈 1회 확인 후 정규 릴리스(Pre-release 제외)만 알림.

## 3. upstream 진행 상황

| 항목 | 상태 |
|---|---|
| 이슈 #463 (BCL이 SPP 점유 → 무선 실패, "Apps" 해제로 해결) | 2026-12-09 등록, 열림. 내용에 대한 개발자 답변 없음 |
| PR #468 (`NBT_CLUSTER=6wb-hud`, HUDTerminal 82/02 opt-in) | 2026-12-10 등록, 열림. 12/12 개발자가 테스트 빌드 `v1.9.132-6wbhud` 배포. 12/15 사용자가 실차 결과 보고 댓글 게시(부록 내용). 같은 날 aarossig가 i8 Roadster(I15, 82/02 HUD)에서 같은 빌드로 화살표·거리·도로명 HUD 표시 성공 보고(음악 갱신이 가끔 HUD 포커스를 뺏음, Cluster Map Profile 켜면 HUD와 간섭). 메인테이너의 추가 반응 없음 |
| 릴리스 | 정규(Latest) **v1.9.133(12/15)**, NBTApps 제공. 클러스터 온도 페이지, 클러스터 화면 우선순위(미디어 카드 우선 옵션), DPI·컨트롤러 버튼 설정, 마이크 AGC, 즐겨찾기 키 수정. **6wb-hud(#468) 미포함** → 이 차에서 NBTApps로 업데이트하면 테스트 빌드가 덮어써져 6WB HUD 지원이 빠질 수 있음(확인 필요). 노트: "Cluster map profile이 켜져 있으면 HUD에 회전 방향이 표시되지 않음" → Off 권장. pre-release: v1.9.132(12/07), v1.9.132-6wbhud(12/12) |
| 관련 | PR #445 (F시리즈 썸휠 팝업에 AA 곡 표시, 실험적, F30 6WB 성공 보고 1건) |

## 4. 무선 AA 해결 과정

1. 처음 가설: USB AA 켜짐(#239), SSID 계산 오류, 코딩 누락(`A4A_WIRELESS_ANDROID`, #243). 모두 직접 원인 아님.
2. 로그 판독(Gemini 분석 + 원문 확인):
   - Wi-Fi Direct(`wfd0`, 172.16.222.1:5277) 정상, `SppUuidRegister(name='AndroidAuto') → GapErrorCode=0` 정상.
   - 휴대폰이 연 SPP 링크가 My BMW 앱(BCL)의 `-----BEGIN PKCS7-----` 패킷 → `[Wireless] this Bluetooth serial link is the BMW/Toyota companion app (BCL), not Android Auto`.
3. 해결: 양쪽 페어링 삭제 → USB AA 끔, Wi-Fi Direct 켬 → 재페어링 시 **"Apps" 체크 해제**(전화·오디오 유지) → 즉시 무선 연결.
4. 로그: `docs/`·`logs/before-fix-nbt-aad.log`(마스킹본). upstream 이슈 #463으로 공유.

## 5. HUD 관련 조사 요약

- v1.9.131 로그: `[KombiNav] NBT_CLUSTER=6wb unknown (j29, g30, 6wa, 6wa-f15, 6wa-f30)` → 6wb 값은 미지원. 이전 문서의 `NBT_ALT_WIFI`, `NBT_KOMBI_NAV`는 존재하지 않는 값.
- 계기판/HUD 미디어: 개발자(#163) "The display you see on HUD/KOMBI is being fed by Bluetooth, not by Browser". F30 6WA(#51)에서도 블루투스 모드에서만 HUD 위젯 표시. 이 차(6WB)에서도 확인됨.
- 차종별: J29 수프라만 정식 지원(곡 목록·HUD). G31은 `NBT_KOMBI_LIST=1`로 동작 보고. F시리즈는 미지원(PR #445 실험 중).
- 한국: 구글 지도 자동차 길찾기 미출시(2026-02 고정밀지도 반출 조건부 허가, 출시일 미정). TMAP·카카오내비가 AA 클러스터용 턴바이턴을 보내는지는 미확인.

## 6. 설치·운용 방법

- 키트: `nbt-6wbhud-kit/` (`README-ko.md` 참고)
  - PC: `prepare-usb.bat` → USB 준비(릴리스 3개 파일 다운로드, SHA-256 검증)
  - 차: Bavarian SSH로 SSH 활성화 → `connect-hu.bat`(메뉴: 셸·로그 요약·로그 다운로드·로그 USB 저장·HUD ON·롤백)
- 접속 정보: 헤드유닛 `root@169.254.199.99`, 옵션 `-o HostKeyAlgorithms=+ssh-rsa -m hmac-sha1`, 비밀번호는 upstream `updating.md` Step 1. (`169.254.59.49`는 진단 게이트웨이라 SSH 불가)
- 헤드유닛에는 `touch`가 없음(키트는 사용하지 않도록 수정). 쓰기 전 `mount -o remount rw /net/hu-omap/fs/sda0` → `on -f /net/hu-omap/ /bin/sh` 필요.
- 로그는 USB(`/mnt/umass…/nbt-aad.log`)에 저장되므로 휴대폰 OTG로도 회수 가능.

## 7. 미검증 / 다음 할 일

- [ ] `NBT_HUDTERM` OFF 상태와 거리 표시 위치 비교
- [ ] 순정 iDrive 내비 경로 시 HUD가 어느 쪽 화면을 보여주는지 (개발자 요청)
- [ ] 콜드 스타트마다 무선 재연결 여부
- [ ] SSH가 재부팅 후에도 열려 있는지 (휴대폰 Termux 접속 가능성 판단)
- [ ] "Apps" 해제로 잃는 My BMW 기능 범위
- [x] PR #468 결과 보고 댓글 게시 (2026-12-15)

## 부록: PR #468 결과 보고 초안

```
Car test of v1.9.132-6wbhud: F36 420d LCI, NBTevo_N18032I, 6WB cluster + HUD, wireless AA (Samsung S25+), TMAP navigation.

env: NBT_CLUSTER=6wb-hud, NBT_HUDTERM=on (NBT_KEEP_PF=1 was already set)

- Install / startup: OK, AA runs normally.
- Turn-by-turn arrows on the HUD: nothing shown.
- With NBT_HUDTERM=on a distance value (metres, e.g. speed-camera distance) does appear on the HUD, but in the wrong position. I haven't yet compared it with NBT_HUDTERM off, so I can't say for sure that it comes from the new HUD path.
- Media on the HUD: with Native Audio OFF (Bluetooth), track title and source show on the 6WB HUD as stock. This matches the earlier note that HUD/KOMBI media is fed by Bluetooth.
- Did not test whether the factory iDrive navigation takes the HUD back.

I can grab nbt-aad.log if it helps. Happy to wait for the next build.
```

## 참고 링크

- upstream: https://github.com/Sq00ky/Supra-iDrive6-Android-Auto (이슈 [#463](https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/issues/463), PR [#468](https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/pull/468), [#445](https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/pull/445), [#51](https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/issues/51), [#163](https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/issues/163), [#239](https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/issues/239), [#243](https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/issues/243))
- 테스트 빌드: https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/releases/tag/v1.9.132-6wbhud
- 업데이트 절차: https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/blob/main/updating.md
